using System.Collections.Concurrent;
using System.Runtime.InteropServices;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Windowing;
using Microsoft.UI.Xaml;
using Microsoft.Windows.AppLifecycle;
using Microsoft.Windows.AppNotifications;
using TepWinUI.Core;
using Windows.ApplicationModel.Activation;

namespace TepWinUI.Host;

/// <summary>
/// One running copy, and links (<c>scheme://…</c>) and files from other programs delivered to SwiftUI's
/// <c>.onOpenURL</c>, files also to a <c>DocumentGroup</c>.
/// </summary>
public abstract partial class TepWinUIApplication
{
    private static IncomingLinks? _links;
    private static DispatcherQueue? _uiQueue;
    private static TepWinUIWindow? _mainWindow;
    private static Registration? _registration;
    private static Mutex? _running;

    [DllImport("user32.dll")]
    private static extern bool AllowSetForegroundWindow(uint processId);

    [DllImport("user32.dll")]
    private static extern bool SetForegroundWindow(nint window);

    /// <summary>
    /// Runs the app as <see cref="Run"/> does, but once: starting it again brings the window that
    /// was in front last forward instead, as macOS does. A link with one of <paramref name="linkSchemes"/>
    /// reaches <c>.onOpenURL</c>, whether it started the app or found it running.
    /// <para>Windows has to know that the app opens the scheme. A packaged app declares
    /// <c>windows.protocol</c> in its manifest; an installer writes
    /// <c>Software\Classes\&lt;scheme&gt;</c>, with the command <c>"app.exe" "%1"</c>.</para>
    /// <para>Files work alike with <paramref name="opensFiles"/>: <c>windows.fileTypeAssociation</c> in a manifest,
    /// or a program id under <c>Software\Classes</c> with the same command.</para>
    /// <para>A copy whose last window has closed is not running any more: starting the app then opens
    /// it anew, once that copy has ended, so that two never use the app's files at once.</para>
    /// </summary>
    /// <param name="instanceKey">Names the app among running programs; the same in every version.</param>
    /// <param name="opensFiles">Whether the app takes files that a person opens with it.</param>
    public static void RunSingleInstance(
        string instanceKey, IEnumerable<string> linkSchemes, Func<Application> createApp, int stackSize = DefaultUIThreadStackSize,
        bool opensFiles = false)
    {
        WinRT.ComWrappersSupport.InitializeComWrappers();
        TepNotifications.TakeStart();
        var links = _links = new IncomingLinks(linkSchemes, opensFiles);
        var registration = _registration = new Registration(instanceKey);
        var instance = registration.Find();
        var activation = AppInstance.GetCurrent().GetActivatedEventArgs();
        for (uint? told = null; !instance.IsCurrent; instance = registration.Find())
        {
            // Asked again because the copy that was told may have closed its last window meanwhile.
            if (instance.ProcessId == told) return;
            told = instance.ProcessId;
            // Only the program the person just started may bring another one's window forward.
            AllowSetForegroundWindow(instance.ProcessId);
            // Off this thread: it is single-threaded, and waiting on it would block the hand-over.
            var other = instance;
            if (!Task.Run(() => other.RedirectActivationToAsync(activation).AsTask()).Wait(TimeSpan.FromSeconds(10)))
            {
                Console.Error.WriteLine("The running app did not answer.");
            }
        }
        // Before the wait below: a third start may hand over its link by then.
        instance.Activated += (_, args) =>
        {
            ReceiveLink(links, args);
            if (args.Data is AppNotificationActivatedEventArgs answer) TepNotifications.Receive(answer);
            else _uiQueue?.Enqueue(BringForward);
        };
        ReceiveLink(links, activation);
        // Held until the process ends, since the app's threads can outlast its last window.
        _running = new Mutex(false, $@"Local\TepUI.{instanceKey.Replace('\\', '_')}");
        try
        {
            if (!_running.WaitOne(TimeSpan.FromSeconds(30)))
            {
                Console.Error.WriteLine("The copy that was closing has not ended.");
                return;
            }
        }
        catch (AbandonedMutexException)
        {
            // It has ended, and the mutex is this thread's.
        }
        Run(createApp, stackSize);
    }

    /// <summary>The last window has closed, and the app ends with it: a start from now on opens it anew.</summary>
    private static void StopTakingStarts()
    {
        if (Current.DispatcherShutdownMode != DispatcherShutdownMode.OnLastWindowClose) return;
        _registration?.GiveUp();
    }

    /// <summary>
    /// The app's key among running programs, on a thread of its own: only the thread that registered a
    /// key can give it up, and the call never returns on another.
    /// </summary>
    private sealed class Registration
    {
        private readonly string _key;
        private readonly BlockingCollection<Action> _work = [];

        public Registration(string key)
        {
            _key = key;
            new Thread(() =>
            {
                foreach (var work in _work.GetConsumingEnumerable()) work();
            })
            {
                IsBackground = true,
                Name = "App registration",
            }.Start();
        }

        /// <summary>The copy that has the key: this one, if no other had it.</summary>
        public AppInstance Find()
        {
            AppInstance? found = null;
            Do(() => found = AppInstance.FindOrRegisterForKey(_key));
            return found!;
        }

        public void GiveUp() => Do(() => AppInstance.GetCurrent().UnregisterKey());

        private void Do(Action work)
        {
            var task = new Task(work);
            _work.Add(task.RunSynchronously);
            task.GetAwaiter().GetResult();
        }
    }

    private static void ReceiveLink(IncomingLinks links, AppActivationArguments? activation)
    {
        switch (activation?.Data)
        {
            case IProtocolActivatedEventArgs protocol:
                links.Receive(protocol.Uri?.OriginalString);
                break;
            case IFileActivatedEventArgs files:
                foreach (var file in files.Files) links.ReceiveFile(file.Path);
                break;
            case ILaunchActivatedEventArgs launch:
                links.ReceiveCommandLine(launch.Arguments);
                break;
        }
    }

    /// <summary>Swift is loaded: it takes links from here on, and keeps one until a view can.</summary>
    private static void ConnectLinks()
    {
        var queue = _uiQueue = DispatcherQueue.GetForCurrentThread();
        _links?.Connect(link => queue.Enqueue(() => TepWinUINativeBridge.DeliverOpenUrl(link)));
    }

    private static void BringForward()
    {
        // After a start in the background no window is shown yet.
        if ((WindowInFront() ?? (StartsInBackground ? SessionWindows.Values.FirstOrDefault() : null)) is not { } window) return;
        if (window.AppWindow.Presenter is OverlappedPresenter { State: OverlappedPresenterState.Minimized } presenter) presenter.Restore();
        window.Activate();
        SetForegroundWindow(WinRT.Interop.WindowNative.GetWindowHandle(window));
    }
}
