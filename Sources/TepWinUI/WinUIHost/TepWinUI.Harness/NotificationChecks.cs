using System.Runtime.InteropServices;
using Microsoft.Win32;
using Microsoft.Windows.AppNotifications;
using TepWinUI.Host;
using Windows.UI.Notifications;

namespace TepWinUI.Harness;

/// <summary>TepNotificationsDemoView, with Windows' own list and plan. It registers this program, and takes that back at the end.</summary>
internal static class NotificationChecks
{
    [ComImport, Guid("53E31837-6600-4A81-9395-75CFFE746F94"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    private interface IActivationCallback
    {
        void Activate([MarshalAs(UnmanagedType.LPWStr)] string id, [MarshalAs(UnmanagedType.LPWStr)] string arguments, [In, MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 3)] Input[]? data, uint count);
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Input
    {
        [MarshalAs(UnmanagedType.LPWStr)] public string Key;
        [MarshalAs(UnmanagedType.LPWStr)] public string Value;
    }

    [DllImport("ole32.dll")]
    private static extern int CoCreateInstance(in Guid type, nint outer, uint context, in Guid face, [MarshalAs(UnmanagedType.Interface)] out IActivationCallback made);

    public static async Task RunAsync(HarnessContext ctx)
    {
        if (!AppNotificationManager.IsSupported()) { HarnessApp.Log("notifications: not supported here"); return; }
        try
        {
            ctx.ExpectText("access open");
            await ctx.InvokeButtonAsync("Ask");
            await Task.Delay(1500);
            if (ctx.HasText("access no")) { HarnessApp.Log("notifications: turned off on this PC"); return; }
            ctx.ExpectText("access yes");
            var id = TepNotifications.RegisteredId();
            ctx.Expect(id is not null, "notifications.id: the program should be registered");
            if (id is null) return;
            var planner = ToastNotificationManager.CreateToastNotifier(id);
            string Planned() => string.Join(",", planner.GetScheduledToastNotifications().Select(t => t.Tag));
            async Task<string> Shown() => string.Join(",", (await AppNotificationManager.Default.GetAllAsync()).Select(n => n.Tag));

            // notifications.plan: Windows has the plan, and a request taken back is out of it.
            await ctx.InvokeButtonAsync("Much later");
            await Task.Delay(700);
            ctx.Expect(Planned() == "much", $"notifications.plan: Windows should have it in its plan, which is '{Planned()}'");
            await ctx.InvokeButtonAsync("Forget");
            await Task.Delay(700);
            ctx.Expect(Planned() == "", $"notifications.plan: it should be out of the plan again, which is '{Planned()}'");
            ctx.ExpectText("planned 0");

            // notifications.due: its time comes while the app runs, so the app hears it, or else it is shown.
            await ctx.InvokeButtonAsync("Soon");
            await Task.Delay(700);
            ctx.Expect(Planned() == "soon & <later>", $"notifications.due: it should be planned first, the plan is '{Planned()}'");
            await Task.Delay(4000);
            ctx.Expect(Planned() == "", "notifications.due: nothing should be planned any more");
            ctx.Expect(await Shown() == "soon & <later>", $"notifications.due: it should be in Windows' list, which is '{await Shown()}'");
            HarnessApp.Log($"notifications.due: the app {(ctx.HasText("presented soon & <later>") ? "was asked" : "was not in front")}");

            // notifications.answer: what Windows calls for a button. A typed answer comes with its text.
            var payload = (await AppNotificationManager.Default.GetAllAsync()).FirstOrDefault()?.Payload ?? "";
            var xml = new Windows.Data.Xml.Dom.XmlDocument();
            xml.LoadXml(payload);
            var buttons = xml.GetElementsByTagName("action").Select(a => a.Attributes.GetNamedItem("arguments").InnerText).ToList();
            ctx.Expect(buttons.Count == 2 && xml.GetElementsByTagName("input").Count == 1, $"notifications.answer: two buttons and a field, in {payload}");
            if (buttons.Count != 2) return;
            await PressAsync(id, buttons[1], new Input { Key = "text1", Value = "More & more" });
            ctx.ExpectText("answered note 'More & more'");
        }
        finally
        {
            await AppNotificationManager.Default.RemoveAllAsync();
            AppNotificationManager.Default.UnregisterAll();
        }
    }

    private static async Task PressAsync(string id, string arguments, params Input[] inputs)
    {
        using var app = Registry.CurrentUser.OpenSubKey($@"Software\Classes\AppUserModelId\{id}");
        var type = Guid.Parse((string)app!.GetValue("CustomActivator")!);
        await Task.Run(() =>
        {
            Marshal.ThrowExceptionForHR(CoCreateInstance(type, 0, 4, typeof(IActivationCallback).GUID, out var callback));
            callback.Activate(id, arguments, inputs, (uint)inputs.Length);
        });
        await Task.Delay(600);
    }
}
