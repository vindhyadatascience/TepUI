using System.Collections.Concurrent;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using Microsoft.UI.Dispatching;
using Microsoft.Win32;
using Microsoft.Windows.AppLifecycle;
using Microsoft.Windows.AppNotifications;
using TepWinUI.Core;
using Windows.Data.Xml.Dom;
using Windows.UI.Notifications;

namespace TepWinUI.Host;

/// <summary>
/// The app's notifications (UserNotifications in Swift). Windows keeps the planned ones and shows them also while the
/// app isn't running. The app is registered for them when it first asks the person, and from then on at each start.
/// </summary>
internal static class TepNotifications
{
    private enum Access { NotAsked, Denied, Allowed }

    /// <summary>What the person did: opened the notification (no action), or chose an action.</summary>
    internal sealed record Answer(string Id, string? Action, string? Text, bool OpensApp);

    // The calls go to another process and can take a while, so they have a thread of their own, in their order.
    private static readonly BlockingCollection<Action> Work = [];
    private static readonly Dictionary<string, Queue<DateTimeOffset>> Plans = [];
    private static readonly Lock AnswersLock = new();
    private static List<Answer>? _early = [];
    private static DispatcherQueue? _ui;
    private static Timer? _clock;
    private static ToastNotifier? _planner;
    private static bool _isRegistered;
    private static Access _access;
    private static Func<bool> _isActive = () => true;
    private static Action _bringForward = () => { };

    /// <summary>Whether Windows started the program for an action that doesn't open the app.</summary>
    public static bool StartedInBackground { get; private set; }

    // MARK: Starting

    /// <summary>Before anything asks why the program was started: Windows tells that only once it is registered.</summary>
    public static void TakeStart()
    {
        if (!Environment.GetCommandLineArgs().Any(a => a.StartsWith("----AppNotificationActivated", StringComparison.Ordinal)) || !Register()) return;
        if (AppInstance.GetCurrent().GetActivatedEventArgs()?.Data is not AppNotificationActivatedEventArgs args) return;
        StartedInBackground = Read(args) is { OpensApp: false };
        Receive(args);
    }

    /// <summary>On the UI thread, once Swift is loaded and before its first session.</summary>
    public static void Connect(Func<bool> isActive, Action bringForward)
    {
        (_ui, _isActive, _bringForward) = (DispatcherQueue.GetForCurrentThread(), isActive, bringForward);
        try
        {
            if (!AppNotificationManager.IsSupported()) return;
            if (!_isRegistered && (IsPackaged || RegisteredId() is not null) && !Register() && IsPackaged) return; // its manifest has no activator
        }
        catch (Exception error) when (error is COMException or TypeLoadException or DllNotFoundException)
        {
            return;
        }
        _access = ReadAccess();
        TepWinUINativeBridge.SetNotificationAccess((int)_access, isActive());
        new Thread(() =>
        {
            foreach (var work in Work.GetConsumingEnumerable())
            {
                try { work(); }
                catch (Exception error) { Console.Error.WriteLine($"Notifications: {error.Message}"); }
            }
        }) { IsBackground = true, Name = "Notifications" }.Start();
        List<Answer> early;
        lock (AnswersLock) (early, _early) = (_early ?? [], null);
        foreach (var answer in early) Deliver(answer);
    }

    /// <summary>The app came to the front or left it. The person may have changed the settings meanwhile.</summary>
    public static void Refresh()
    {
        if (_ui is null) return;
        Work.Add(() => Tell(ReadAccess()));
    }

    private static void Tell(Access access)
    {
        _access = access;
        _ui?.Enqueue(() => TepWinUINativeBridge.SetNotificationAccess((int)access, _isActive()));
    }

    private static bool Register()
    {
        if (_isRegistered) return true;
        try
        {
            var manager = AppNotificationManager.Default;
            manager.NotificationInvoked += (_, args) => Receive(args);
            manager.Register();
            AppDomain.CurrentDomain.ProcessExit += (_, _) => { try { manager.Unregister(); } catch (Exception) { } };
            return _isRegistered = true;
        }
        catch (Exception error)
        {
            Console.Error.WriteLine($"Notifications: {error.Message}");
            return false;
        }
    }

    private static Access ReadAccess() =>
        !_isRegistered ? Access.NotAsked : AppNotificationManager.Default.Setting == AppNotificationSetting.Enabled ? Access.Allowed : Access.Denied;

    private static readonly bool IsPackaged = HasPackage();

    private static bool HasPackage()
    {
        uint length = 0;
        return GetCurrentPackageFullName(ref length, null) != AppModelErrorNoPackage;
    }

    private const int AppModelErrorNoPackage = 15700;

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    private static extern int GetCurrentPackageFullName(ref uint length, char[]? name);

    /// <summary>The id under which Windows knows a program without a package: the one whose activator is this program.</summary>
    internal static string? RegisteredId()
    {
        using var classes = Registry.CurrentUser.OpenSubKey(@"Software\Classes");
        using var ids = classes?.OpenSubKey("AppUserModelId");
        foreach (var id in ids?.GetSubKeyNames() ?? [])
        {
            using var app = ids!.OpenSubKey(id);
            if (app?.GetValue("CustomActivator") is not string activator) continue;
            using var server = classes!.OpenSubKey($@"CLSID\{activator}\LocalServer32");
            if ((server?.GetValue(null) as string)?.Contains($"\"{Environment.ProcessPath}\"", StringComparison.OrdinalIgnoreCase) == true) return id;
        }
        return null;
    }

    // MARK: Showing and planning

    /// <summary>Call it on the UI thread.</summary>
    public static void Perform(TepWinUINotificationCommand command) => Work.Add(() =>
    {
        if (!_isRegistered && command.Action != "ask") return;
        switch (command.Action)
        {
            case "ask":
                Tell(Register() ? ReadAccess() : Access.Denied);
                break;
            case "show" when command.Notification is { } shown:
                AppNotificationManager.Default.Show(new AppNotification(Payload(shown)) { Tag = Tag(shown.Id), SuppressDisplay = shown.IsQuiet });
                break;
            case "schedule" when command.Notification is { } planned:
                Cancel(new[] { planned.Id });
                Plan(planned);
                break;
            case "cancel":
                Cancel(command.Ids ?? []);
                break;
            case "withdraw":
                foreach (var id in command.Ids ?? []) Withdraw(id);
                break;
        }
    });

    private static ToastNotifier Planner => _planner ??=
        IsPackaged ? ToastNotificationManager.CreateToastNotifier() : ToastNotificationManager.CreateToastNotifier(RegisteredId() ?? throw new InvalidOperationException("not registered"));

    private static void Withdraw(string id)
    {
        var manager = AppNotificationManager.Default;
        foreach (var shown in manager.GetAllAsync().AsTask().GetAwaiter().GetResult().Where(n => n.Tag == Tag(id)))
            manager.RemoveByIdAsync(shown.Id).AsTask().GetAwaiter().GetResult();
    }

    private static void Plan(TepWinUINotification planned)
    {
        var payload = new XmlDocument();
        payload.LoadXml(Payload(planned));
        var dates = new Queue<DateTimeOffset>();
        foreach (var date in planned.Dates.Select(DateTimeOffset.FromUnixTimeMilliseconds))
        {
            dates.Enqueue(date);
            // Windows refuses one for a time that is over; the clock below has it then.
            if (date <= DateTimeOffset.Now.AddSeconds(1)) continue;
            Planner.AddToSchedule(new ScheduledToastNotification(payload, date) { Tag = Tag(planned.Id), SuppressPopup = planned.IsQuiet });
        }
        Plans[planned.Id] = dates;
        SetClock();
    }

    private static void Cancel(IReadOnlyList<string> ids)
    {
        if (!_isRegistered || ids.Count == 0) return;
        foreach (var id in ids) Plans.Remove(id);
        var tags = ids.Select(Tag).ToHashSet();
        foreach (var toast in Planner.GetScheduledToastNotifications().Where(t => tags.Contains(t.Tag))) Planner.RemoveFromSchedule(toast);
        SetClock();
    }

    /// <summary>
    /// While the app runs, it says itself what happens when a time has come. Just before, this takes the notification
    /// out of Windows' plan; if the app ends or the PC sleeps until then, Windows shows it.
    /// </summary>
    private static void SetClock()
    {
        _clock ??= new Timer(_ => Work.Add(TakeDue));
        var next = Plans.Values.Where(d => d.Count > 0).Select(d => d.Peek()).DefaultIfEmpty(DateTimeOffset.MaxValue).Min();
        if (next == DateTimeOffset.MaxValue) { _clock.Change(Timeout.Infinite, Timeout.Infinite); return; }
        var wait = next - DateTimeOffset.Now - Lead;
        // At least once an hour: the clock of the PC may be set.
        _clock.Change(wait < TimeSpan.Zero ? TimeSpan.Zero : wait > TimeSpan.FromHours(1) ? TimeSpan.FromHours(1) : wait, Timeout.InfiniteTimeSpan);
    }

    private static readonly TimeSpan Lead = TimeSpan.FromSeconds(0.7);

    private static void TakeDue()
    {
        var scheduled = Planner.GetScheduledToastNotifications();
        foreach (var (id, dates) in Plans.ToList())
        {
            if (dates.Count == 0 || dates.Peek() - DateTimeOffset.Now > Lead) continue;
            var date = dates.Dequeue();
            if (dates.Count == 0) Plans.Remove(id);
            var planned = scheduled.FirstOrDefault(t => t.Tag == Tag(id) && (t.DeliveryTime - date).Duration() < TimeSpan.FromSeconds(1));
            // Windows has shown it already, such as when the PC woke up. One that came too late for its plan is still to be shown.
            if (planned is null && DateTimeOffset.Now - date > TimeSpan.FromSeconds(5)) continue;
            if (planned is not null) Planner.RemoveFromSchedule(planned);
            var wait = date - DateTimeOffset.Now;
            if (wait > TimeSpan.Zero) Thread.Sleep(wait);
            _ui?.Enqueue(() => TepWinUINativeBridge.SendNotificationEvent(id, isDue: true));
        }
        SetClock();
    }

    /// <summary>A name that Windows takes, whatever its length.</summary>
    internal static string Tag(string id) => id.Length <= 64 ? id : Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(id)));

    /// <summary>The notification as Windows wants it. It takes five buttons and five fields.</summary>
    internal static string Payload(TepWinUINotification it)
    {
        var xml = new XmlDocument();
        XmlElement Add(IXmlNode parent, string name, params (string Name, string Value)[] attributes)
        {
            var element = xml.CreateElement(name);
            foreach (var (key, value) in attributes) element.SetAttribute(key, Clean(value));
            parent.AppendChild(element);
            return element;
        }
        var toast = Add(xml, "toast", ("launch", Arguments(it.Id, null, true)), ("useButtonStyle", "true"));
        var binding = Add(Add(toast, "visual"), "binding", ("template", "ToastGeneric"));
        foreach (var text in new[] { it.Title, it.Subtitle, it.Body }.Where(t => t.Length > 0)) Add(binding, "text").InnerText = Clean(text);
        var shown = it.Actions.Take(5).ToList();
        if (shown.Count > 0)
        {
            var actions = Add(toast, "actions");
            // The fields come before all buttons.
            foreach (var (action, n) in shown.Select((a, n) => (a, n)).Where(a => a.a.Placeholder is not null))
                Add(actions, "input", ("id", $"text{n}"), ("type", "text"), ("placeHolderContent", action.Placeholder!));
            foreach (var (action, n) in shown.Select((a, n) => (a, n)))
            {
                var button = Add(actions, "action", ("content", action.Title), ("arguments", Arguments(it.Id, action.Id, action.OpensApp, action.Placeholder is null ? null : n)));
                if (action.Placeholder is not null) button.SetAttribute("hint-inputId", $"text{n}");
                if (action.IsDestructive) button.SetAttribute("hint-buttonStyle", "Critical");
            }
        }
        if (!it.HasSound) Add(toast, "audio", ("silent", "true"));
        return xml.GetXml();
    }

    /// <summary>XML has no place for most control characters, and Windows refuses the whole notification.</summary>
    private static string Clean(string text) => string.Concat(text.Where(c => c is '\t' or '\n' or '\r' || c >= ' ' && c is not ('\uFFFE' or '\uFFFF')));

    // MARK: Answers

    private static string Arguments(string id, string? action, bool opensApp, int? field = null) =>
        $"id={Uri.EscapeDataString(id)}" + (action is null ? "" : $"&action={Uri.EscapeDataString(action)}") + (opensApp ? "" : "&stays=1") +
        (field is { } n ? "&field=" + n.ToString(CultureInfo.InvariantCulture) : "");

    internal static Answer? Read(string arguments, Func<string, string?> input)
    {
        var parts = arguments.Split('&').Select(p => p.Split('=', 2)).Where(p => p.Length == 2).ToLookup(p => p[0], p => Uri.UnescapeDataString(p[1]));
        if (parts["id"].FirstOrDefault() is not { } id) return null;
        return new Answer(id, parts["action"].FirstOrDefault(), parts["field"].FirstOrDefault() is { } n ? input($"text{n}") ?? "" : null, !parts["stays"].Any());
    }

    private static Answer? Read(AppNotificationActivatedEventArgs args) => Read(args.Argument, name => args.UserInput.TryGetValue(name, out var text) ? text : null);

    /// <summary>On any thread.</summary>
    public static void Receive(AppNotificationActivatedEventArgs args)
    {
        if (Read(args) is not { } answer) return;
        lock (AnswersLock)
        {
            if (_early is not null) { _early.Add(answer); return; }
        }
        Deliver(answer);
    }

    private static void Deliver(Answer answer) => _ui?.Enqueue(() =>
    {
        if (answer.OpensApp) _bringForward();
        TepWinUINativeBridge.SendNotificationEvent(answer.Id, isDue: false, answer.Action, answer.Text);
    });
}
