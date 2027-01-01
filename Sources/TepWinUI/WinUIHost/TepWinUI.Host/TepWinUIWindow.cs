using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation.Peers;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using TepWinUI.Core;

namespace TepWinUI.Host;

/// <summary>
/// Native Windows 11 WinUI 3 Window hosting a Swift-driven [TepWinUIStore] and [TepWinUIRenderer]
/// with Fluent Mica backdrop and automatic DispatcherQueue thread marshaling.
/// </summary>
public sealed partial class TepWinUIWindow : Window
{
    public TepWinUIStore Store { get; }
    public TepWinUIRenderer Renderer { get; }

    /// <summary>
    /// Fixed window content that hosts the Swift root view. Keeping it stable means the root
    /// view's alignment and <c>.padding</c> (its Margin) lay out against the window, as a SwiftUI
    /// window centers its content, and swapping the Swift root doesn't replace Window.Content.
    /// </summary>
    // Transparent (not null) background: Mica still shows through, and the host is hit-testable
    // and renders at full window size (e.g. for RenderTargetBitmap captures).
    public Grid RootHost { get; } = new() { Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent) };

    /// <summary>Hidden elements that resolve theme brushes for the window's theme (strata-637.18).</summary>
    private readonly Grid _themeProbes = new() { Visibility = Visibility.Collapsed };

    private readonly TepWinUINativeBridge? _nativeBridge;

    /// <summary>
    /// The window's own title bar (content extends into it, as Windows 11 apps do): Mica runs to
    /// the top edge behind the title, and the system draws its caption buttons over the row's end.
    /// </summary>
    public const double TitleBarHeight = 40;
    private readonly Grid _titleBar = new() { Height = TitleBarHeight, Padding = new Thickness(16, 0, 0, 0) };
    private readonly StackPanel _titleRow = new() { Orientation = Orientation.Horizontal, Spacing = 12, VerticalAlignment = VerticalAlignment.Center };
    private readonly TextBlock _titleText = new() { VerticalAlignment = VerticalAlignment.Center };

    public TepWinUIWindow(string title, TepWinUIStore store, ITepWinUIEventSink eventSink)
    {
        TepLostFocus.Watch();
        _sceneTitle = Title = title;
        SystemBackdrop = new MicaBackdrop();
        CoverUntilDrawn();
        _titleText.Text = title;
        _titleText.Style = (Style)Application.Current.Resources["CaptionTextBlockStyle"];
        _titleRow.Children.Add(TitleIcon);
        _titleRow.Children.Add(_titleText);
        _titleBar.Children.Add(_titleRow);
        ShowProgramIcon();
        ExtendsContentIntoTitleBar = true;
        SetTitleBar(_titleBar);

        Store = store;
        Renderer = new TepWinUIRenderer(store, eventSink) { IsWindowCovered = true };
        Renderer.RootElementChanged += OnRootElementChanged;
        Renderer.WindowToolbarHiddenChanged += SetTitleBarHidden;
        Renderer.PageTitleChanged += page =>
        {
            _pageTitle = page;
            NameWindow();
        };
        Renderer.WindowTabsChanged += ShowTabs;
        Renderer.AttachThemeProbeHost(_themeProbes);
        Renderer.CoverThemeChanged += SyncTitleBarTheme;
        TepWinUIApplication.TextScaleChanged += OnTextScaleChanged;
        Closed += (_, _) =>
        {
            TepWinUIApplication.TextScaleChanged -= OnTextScaleChanged;
            CloseTabs();
            Renderer.CloseNativeViews();
            Renderer.RemoveTray();
            LetGoOfText();
        };

        if (eventSink is TepWinUINativeBridge nativeBridge)
        {
            _nativeBridge = nativeBridge;
            nativeBridge.RegisterWakeupCallback(() =>
            {
                DispatcherQueue.Enqueue(() => nativeBridge.DrainPending());
            });
            FollowFrames(nativeBridge);
        }

        // RootHost lives as long as the window, so one subscription follows the system theme
        // across root swaps and reports it to Swift (@Environment(\.colorScheme)).
        RootHost.ActualThemeChanged += (sender, _) => SyncTheme(sender.ActualTheme);
        RootHost.KeyboardAcceleratorPlacementMode = KeyboardAcceleratorPlacementMode.Hidden; // else all of the window has a tip with them
        RootHost.KeyboardAccelerators.Add(Renderer.Find);
        RootHost.Loaded += (_, _) => SyncTheme(RootHost.ActualTheme);
        // The host re-resolves theme brushes it has applied (dividers, secondary text, fills).
        RootHost.ActualThemeChanged += (sender, _) => Renderer.ApplyTheme(sender.ActualTheme);
        RootHost.Loaded += (_, _) => Renderer.ApplyTheme(RootHost.ActualTheme);
        // Report live window dimensions into Swift (@Environment(\.viewportSize) & size classes).
        // The first one waits for the end of the layout pass as well: within it XAML draws no picture of a view
        // (TepViewPictures), and each one that the app asks for then would hold everything up for seconds.
        void QueueSize(double width, double height) => Renderer.QueueWindowSize(
            DispatcherQueue, new Windows.Foundation.Size(width, height), size => _nativeBridge?.SetViewportSize(size.Width, size.Height));
        RootHost.SizeChanged += (_, e) => QueueSize(e.NewSize.Width, e.NewSize.Height);
        RootHost.Loaded += (_, _) =>
        {
            if (RootHost.ActualWidth > 0 && RootHost.ActualHeight > 0) QueueSize(RootHost.ActualWidth, RootHost.ActualHeight);
        };

        var frame = new Grid();
        frame.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });
        frame.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) });
        Grid.SetRow(RootHost, 1);
        frame.Children.Add(_titleBar);
        frame.Children.Add(RootHost);
        frame.Children.Add(_noDragRegion);
        Content = frame;
        Store.PreferredColorSchemeChanged += PreferColorScheme;
        if (Store.PreferredColorScheme is { } scheme) PreferColorScheme(scheme);
        Renderer.HideFocusFrameUntilUsed(frame);
        FollowModifierKeys(eventSink);
        AttachRootElement(Renderer.CurrentRootElement);
        WatchResizing();
    }

    /// <summary>Has a screen reader say <paramref name="text"/>. A newer one takes the place of one that is still being read.</summary>
    internal void Announce(string text) =>
        new FrameworkElementAutomationPeer(RootHost).RaiseNotificationEvent(
            AutomationNotificationKind.Other, AutomationNotificationProcessing.MostRecent, text, "TepUI.Announcement");

    /// <summary>
    /// Keeps the window off the screen until its content has been drawn. Windows shows a new
    /// window at once, so it would open blank (white, or black in the dark theme) for the tenth
    /// of a second or so that the first frame takes.
    /// </summary>
    private void CoverUntilDrawn()
    {
        SetCloaked(true);
        var frames = 0;
        var timer = DispatcherQueue.CreateTimer();
        void Uncover()
        {
            timer.Stop();
            CompositionTarget.Rendering -= OnRendering;
            SetCloaked(false);
            Renderer.IsWindowCovered = false;
        }
        // Rendering (not Rendered) is raised for every frame while it has a handler, also when
        // nothing changes. The first draws the content and the second has it on the window's surface; waiting longer can wait for a later, slow layout.
        void OnRendering(object? sender, object e)
        {
            // A view that waits for its size is not in the frames so far.
            if (Renderer.HasUnsizedViews)
            {
                frames = 0;
                return;
            }
            if (!RootHost.IsLoaded || ++frames < FramesBeforeShown) return;
            _ = DwmFlush();
            Uncover();
        }
        // Never leave a window hidden, should no frame be reported.
        timer.Interval = TimeSpan.FromSeconds(2);
        timer.IsRepeating = false;
        timer.OnTick(() =>
        {
            WasShownUndrawn = true;
            Uncover();
        });
        void OnActivated(object sender, WindowActivatedEventArgs e)
        {
            Activated -= OnActivated;
            CompositionTarget.Rendering += OnRendering;
            timer.Start();
        }
        Activated += OnActivated;
        Closed += (_, _) =>
        {
            timer.Stop();
            CompositionTarget.Rendering -= OnRendering;
        };
    }

    /// <summary>
    /// WinUI crashes (0xC0000005, also with a bare TextBox) after an app's last window has closed while text was
    /// selected in the field with the focus. Not if nothing is selected any more, or the field is gone from the window.
    /// That it only lost the focus isn't enough.
    /// </summary>
    private void LetGoOfText()
    {
        // A field in a sheet isn't in RootHost.
        var focused = RootHost.XamlRoot is { } root ? FocusManager.GetFocusedElement(root) : null;
        if (focused is TextBox box) box.Select(box.SelectionStart, 0);
        else if (focused is RichEditBox rich) rich.Document.Selection.Collapse(true);
        RootHost.Children.Clear();
    }

    internal void ReportScenePhase(TepScenePhase phase) => _nativeBridge?.SetScenePhase(phase);
    internal void ReportActive(bool isActive) => _nativeBridge?.SetWindowActive(isActive);

    private string _sceneTitle;
    private string? _pageTitle;
    private bool _isNamedByApp;

    /// <summary>Gives the window a title of its own, such as the name of its document.</summary>
    internal void ShowTitle(string title)
    {
        (_sceneTitle, _isNamedByApp) = (title, true);
        _titleText.Text = title;
        NameWindow();
    }

    /// <summary>
    /// The taskbar and Alt+Tab tell the windows of a scene apart by their pages. The title bar doesn't repeat the page's
    /// title, which heads the page.
    /// </summary>
    private void NameWindow()
    {
        var name = _isNamedByApp || string.IsNullOrEmpty(_pageTitle) || _pageTitle == _sceneTitle ? _sceneTitle : $"{_pageTitle} - {_sceneTitle}";
        if (Title != name) Title = name;
    }

    private const int FramesBeforeShown = 3;

    /// <summary>Whether the window was shown because its content took too long, for tests.</summary>
    internal bool WasShownUndrawn { get; private set; }

    private void SetCloaked(bool cloaked)
    {
        var value = cloaked ? 1 : 0;
        const int DWMWA_CLOAK = 13;
        _ = DwmSetWindowAttribute(WinRT.Interop.WindowNative.GetWindowHandle(this), DWMWA_CLOAK, ref value, sizeof(int));
    }

    /// <summary>
    /// <c>.toolbar(.hidden, for: .windowToolbar)</c>: no title and no caption buttons. The row
    /// keeps its height and still drags the window; it fades back in when it returns.
    /// </summary>
    private void SetTitleBarHidden(bool hidden)
    {
        _isToolbarHidden = hidden;
        SyncTitleBar();
    }

    private bool _isToolbarHidden;
    // Not of no size: Windows would take the whole top edge for the title bar then.
    private readonly Border _noDragRegion = new() { Width = 1, Height = 1, HorizontalAlignment = HorizontalAlignment.Left, VerticalAlignment = VerticalAlignment.Top };

    /// <summary><c>.windowStyle(.hiddenTitleBar)</c> or <c>.plain</c>: the content has the title bar's room. Tabs need the bar.</summary>
    private bool IsContentUnderTitleBar => _state.TitleBar is not null && _tabs is null;

    /// <summary>What the window has above its content.</summary>
    private double RoomForTitleBar => IsContentUnderTitleBar ? 0 : TitleBarHeight;

    private void SyncTitleBar()
    {
        var isUnder = IsContentUnderTitleBar;
        Renderer.IsUnderTitleBar = isUnder;
        Grid.SetRow(RootHost, isUnder ? 0 : 1);
        Grid.SetRowSpan(RootHost, isUnder ? 2 : 1);
        // Windows would keep every press on a region that drags, and the content's controls would get none.
        if (isUnder) SetTitleBar(_noDragRegion);
        else if (_tabs is null) SetTitleBar(_titleBar);
        ShowTitleBar(!_isToolbarHidden && !isUnder, hasButtons: !_isToolbarHidden && !(isUnder && _state.TitleBar == "absent"));
    }

    private void ShowTitleBar(bool shows, bool hasButtons)
    {
        var hidden = !shows;
        _titleBar.OpacityTransition = hidden ? null : new ScalarTransition { Duration = TimeSpan.FromMilliseconds(350) };
        _titleBar.Opacity = hidden ? 0 : 1;
        _titleBar.IsHitTestVisible = !hidden; // no tabs to click unseen
        AppWindow.TitleBar.PreferredHeightOption = !hasButtons
            ? Microsoft.UI.Windowing.TitleBarHeightOption.Collapsed : Microsoft.UI.Windowing.TitleBarHeightOption.Standard;
    }

    private void OnRootElementChanged(UIElement? element)
    {
        if (DispatcherQueue.HasThreadAccess)
        {
            AttachRootElement(element);
        }
        else
        {
            DispatcherQueue.Enqueue(() => AttachRootElement(element));
        }
    }

    private void AttachRootElement(UIElement? element)
    {
        RootHost.Children.Clear();
        if (element is not null)
        {
            RootHost.Children.Add(element);
        }
        FollowDirection(element as FrameworkElement);
        RootHost.Children.Add(_themeProbes); // after the content: RootHost.Children[0] stays the root view
    }

    private bool _hasOwnTheme;

    /// <summary>
    /// <c>.preferredColorScheme</c>, for all of the window: its content, its title bar and Mica, which follows the
    /// window's content. Swift knows its own wish and is told only the system's theme, once that holds again.
    /// </summary>
    private void PreferColorScheme(string? scheme)
    {
        _hasOwnTheme = true;
        ((FrameworkElement)Content).RequestedTheme = TepWinUIRenderer.ThemeNamed(scheme);
        // Not in the middle of a batch, which could bring another one.
        DispatcherQueue.Enqueue(() =>
        {
            if (Store.PreferredColorScheme is not null) return;
            _hasOwnTheme = false;
            SyncTheme(RootHost.ActualTheme);
        });
    }

    private void SyncTheme(ElementTheme theme)
    {
        if (!_hasOwnTheme) _nativeBridge?.SetColorScheme(theme == ElementTheme.Dark);
        SyncTitleBarTheme();
    }

    /// <summary>The caption buttons follow the system theme, not the content they are drawn over.</summary>
    private void SyncTitleBarTheme() =>
        AppWindow.TitleBar.PreferredTheme = (Renderer.CoverTheme ?? RootHost.ActualTheme) == ElementTheme.Dark
            ? Microsoft.UI.Windowing.TitleBarTheme.Dark : Microsoft.UI.Windowing.TitleBarTheme.Light;

    /// <summary>
    /// Sizes the window so its client area is <paramref name="width"/> x <paramref name="height"/>
    /// effective pixels (SwiftUI points) below the title bar, whatever the display scale. <c>AppWindow</c>
    /// takes physical pixels, so at 150% a 1280 x 820 request would give an 853 x 547 window.
    /// The window stays inside its display's work area, smaller than asked if it has to be. Before the window is
    /// first shown this is its size for a person who hasn't yet given it one: later it opens as they left it.
    /// </summary>
    public void ResizeClient(double width, double height)
    {
        if (!IgnoresFirstSize) SetClientSize(width, height);
    }

    private void SetClientSize(double width, double height)
    {
        var scale = GetDpiForWindow(WinRT.Interop.WindowNative.GetWindowHandle(this)) / 96.0;
        if (scale <= 0) scale = 1;
        // Not AppWindow.ResizeClient: it adds the height of the system's title bar, which this window has no room for.
        var (outer, client) = (AppWindow.Size, AppWindow.ClientSize);
        AppWindow.Resize(new Windows.Graphics.SizeInt32(
            (int)Math.Round(width * scale) + outer.Width - client.Width,
            (int)Math.Round((height + RoomForTitleBar) * scale) + outer.Height - client.Height));
        // Windows places a new window before it has this size, which can put its end off the display.
        var work = Microsoft.UI.Windowing.DisplayArea.GetFromWindowId(AppWindow.Id, Microsoft.UI.Windowing.DisplayAreaFallback.Nearest).WorkArea;
        var frame = (AppWindow.Position.X, AppWindow.Position.Y, AppWindow.Size.Width, AppWindow.Size.Height);
        var fitted = WindowPlacement.Fit(frame, (work.X, work.Y, work.Width, work.Height));
        if (fitted != frame) AppWindow.MoveAndResize(new Windows.Graphics.RectInt32(fitted.X, fitted.Y, fitted.Width, fitted.Height));
    }

    /// <summary>
    /// Moves a new window off the place of one that is already open, which it would hide. Call it after giving the window a
    /// size, before <see cref="TakeScenePlacement"/>.
    /// </summary>
    internal void StepAside(IEnumerable<TepWinUIWindow> others)
    {
        if (AppWindow.Presenter is Microsoft.UI.Windowing.OverlappedPresenter { State: Microsoft.UI.Windowing.OverlappedPresenterState.Maximized }) return;
        var work = Microsoft.UI.Windowing.DisplayArea.GetFromWindowId(AppWindow.Id, Microsoft.UI.Windowing.DisplayAreaFallback.Nearest).WorkArea;
        var (x, y) = WindowPlacement.StepAside(
            (AppWindow.Position.X, AppWindow.Position.Y, AppWindow.Size.Width, AppWindow.Size.Height),
            others.Where(w => w != this && w.AppWindow.IsVisible).Select(w => (w.AppWindow.Position.X, w.AppWindow.Position.Y)).ToList(),
            (int)Math.Round(TitleBarHeight * Math.Max(1, GetDpiForWindow(WinRT.Interop.WindowNative.GetWindowHandle(this)) / 96.0)),
            (work.X, work.Y, work.Width, work.Height));
        if ((x, y) != (AppWindow.Position.X, AppWindow.Position.Y)) AppWindow.Move(new Windows.Graphics.PointInt32(x, y));
    }

    /// <summary>
    /// The smallest size the person can give the window, in effective pixels (SwiftUI points) with
    /// the title bar, on whichever display it is.
    /// </summary>
    public void SetMinimumSize(double width, double height)
    {
        MinimumSize = (width, height);
        void Apply()
        {
            if (AppWindow.Presenter is not Microsoft.UI.Windowing.OverlappedPresenter presenter) return;
            var scale = GetDpiForWindow(WinRT.Interop.WindowNative.GetWindowHandle(this)) / 96.0;
            if (scale <= 0) scale = 1;
            presenter.PreferredMinimumWidth = (int)Math.Round(width * scale);
            presenter.PreferredMinimumHeight = (int)Math.Round(height * scale);
        }
        Apply();
        if (_applyMinimumSize is null) RootHost.Loaded += (_, _) => RootHost.XamlRoot.Changed += (_, _) => _applyMinimumSize?.Invoke();
        _applyMinimumSize = Apply; // again when the window moves to a display with another scale
    }

    private Action? _applyMinimumSize;

    internal (double Width, double Height)? MinimumSize { get; private set; }

    [System.Runtime.InteropServices.DllImport("dwmapi.dll")]
    private static extern int DwmFlush();

    [System.Runtime.InteropServices.DllImport("dwmapi.dll")]
    private static extern int DwmSetWindowAttribute(nint hwnd, int attribute, ref int value, int size);

    [System.Runtime.InteropServices.DllImport("user32.dll")]
    private static extern uint GetDpiForWindow(nint hwnd);
}
