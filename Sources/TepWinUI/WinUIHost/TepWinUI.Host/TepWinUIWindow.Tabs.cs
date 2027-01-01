using System.Runtime.InteropServices;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using TepWinUI.Core;
using Windows.System;

namespace TepWinUI.Host;

/// <summary>
/// <c>.windowTabs</c>: the app's documents as a <see cref="TabView"/> in the title bar. The app has
/// the list and shows the content, so the TabView is only a strip. What a person does in it is a
/// wish that goes to the app, and the strip follows what the app says afterwards.
/// </summary>
public sealed partial class TepWinUIWindow
{
    /// <summary>What Windows asks for beside the tabs: the caption buttons and something to drag the window by.</summary>
    private const double DragRegionWidth = 188;
    /// <summary>How long the strip shows a wish before it goes back to what the app says.</summary>
    private static readonly TimeSpan WishTime = TimeSpan.FromSeconds(2);

    private TabView? _tabs;
    private TepWinUIWindowTabs? _shownTabs;
    private Action<string>? _wish;
    private Action? _addTab;
    private bool _isUpdatingTabs;
    private bool _isTabCheckQueued;
    private bool _isSelectedTabQueued;
    private double _stripWidth;
    private Microsoft.UI.Dispatching.DispatcherQueueTimer? _wishTimer;

    internal void ShowTabs(TepWinUIWindowTabs? tabs, Action<string> wish, Action add)
    {
        (_shownTabs, _wish, _addTab) = (tabs, wish, add);
        if (tabs is null)
        {
            RemoveTabs();
            return;
        }
        if (_tabs is null) AddTabs();
        if (_tabs is { IsLoaded: true }) UpdateTabs();
    }

    /// <summary>
    /// Ends a long title in an ellipsis; a tab without a template cuts it off within a letter. The margin takes back the room
    /// that a tab keeps free above and below its title, which a large title needs. A tab isn't less than 32 high without it.
    /// </summary>
    private static DataTemplate TabTitleTemplate => (DataTemplate)Microsoft.UI.Xaml.Markup.XamlReader.Load(
        "<DataTemplate xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation'>" +
        "<TextBlock Text='{Binding}' TextTrimming='CharacterEllipsis' Margin='0,-3'/></DataTemplate>");

    private void AddTabs()
    {
        _titleRow.Children.Remove(TitleIcon);
        _titleRow.Visibility = Visibility.Collapsed; // the taskbar still has the title
        TitleIcon.Margin = new Thickness(0, 0, 12, 0);
        TitleIcon.VerticalAlignment = VerticalAlignment.Center;
        var drag = new Grid { Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent), MinWidth = DragRegionWidth };
        var tabs = new TabView
        {
            TabStripHeader = TitleIcon, TabStripFooter = drag,
            VerticalAlignment = VerticalAlignment.Bottom, Height = TitleBarHeight,
            TabWidthMode = TabViewWidthMode.Equal, CanDragTabs = false,
        };
        tabs.AddTabButtonClick += (_, _) => _addTab?.Invoke();
        tabs.TabCloseRequested += (_, e) => Wish("close", e.Tab);
        tabs.TabDroppedOutside += (_, e) =>
        {
            if (IsTornOff(tabs)) Wish("tearOff", e.Tab);
        };
        tabs.SelectionChanged += (_, _) => QueueTabCheck();
        tabs.TabItemsChanged += (_, _) => QueueTabCheck();
        tabs.SizeChanged += (_, _) => QueueSelectedTab();
        // The strip keeps as much room for its footer as the footer had when it was last measured. With more tabs than fit from
        // the start that's none, and the window's own buttons lie over the strip's arrow and +. So the tabs come after it.
        tabs.Loaded += (_, _) =>
        {
            if (_tabs != tabs) return;
            tabs.UpdateLayout();
            UpdateTabs();
        };
        _tabs = tabs;
        GrowTabs();
        _titleBar.Children.Add(tabs);
        SyncTitleBar();
        SetTitleBar(drag); // all else in the row takes clicks
        foreach (var accelerator in TabAccelerators) RootHost.KeyboardAccelerators.Add(accelerator);
    }

    /// <summary>The app may close the window as its answer to a wish, and nothing may touch the strip after that.</summary>
    private void CloseTabs()
    {
        Renderer.WindowTabsChanged -= ShowTabs;
        _wishTimer?.Stop();
        _tabs = null;
    }

    private void RemoveTabs()
    {
        if (_tabs is not { } tabs) return;
        _tabs = null;
        tabs.TabStripHeader = null;
        _titleBar.Children.Remove(tabs);
        TitleIcon.Margin = new Thickness(0);
        _titleRow.Children.Insert(0, TitleIcon);
        _titleRow.Visibility = Visibility.Visible;
        SyncTitleBar();
        foreach (var accelerator in TabAccelerators) RootHost.KeyboardAccelerators.Remove(accelerator);
    }

    /// <summary>Makes the strip what the app says. A tab that stays keeps its element, with the focus and its place in a scrolled strip.</summary>
    private void UpdateTabs()
    {
        if (_tabs is not { } strip || _shownTabs is not { } shown) return;
        _wishTimer?.Stop();
        _isUpdatingTabs = true;
        if (strip.IsAddTabButtonVisible != shown.CanAdd)
        {
            strip.IsAddTabButtonVisible = shown.CanAdd;
            strip.UpdateLayout(); // the tabs' share is what this leaves
        }
        strip.CanReorderTabs = shown.CanMove;
        strip.AllowDropTabs = shown.CanMove;
        strip.CanDragTabs = shown.CanTearOff;
        var keys = shown.Tabs.Select(t => t.Key).ToHashSet();
        var isShorter = shown.Tabs.Count < strip.TabItems.Count;
        foreach (var gone in strip.TabItems.OfType<TabViewItem>().Where(i => !keys.Contains((string)i.Tag)).ToList()) strip.TabItems.Remove(gone);
        for (var index = 0; index < shown.Tabs.Count; index++)
        {
            var tab = shown.Tabs[index];
            var item = strip.TabItems.OfType<TabViewItem>().FirstOrDefault(i => (string)i.Tag == tab.Key);
            if (item is null)
            {
                // A drag tells which tab it is by the content. Without one it would always be the first tab.
                item = new TabViewItem { Tag = tab.Key, HeaderTemplate = TabTitleTemplate, Content = new Border() };
                item.ContextRequested += ShowTabMenu;
                strip.TabItems.Insert(index, item);
            }
            else if (strip.TabItems.IndexOf(item) != index)
            {
                strip.TabItems.Remove(item);
                strip.TabItems.Insert(index, item);
            }
            if (item.Header as string != tab.Title) item.Header = tab.Title;
            item.IsClosable = tab.IsClosable;
        }
        strip.SelectedItem = strip.TabItems.OfType<TabViewItem>().FirstOrDefault(i => (string)i.Tag == shown.Selected);
        if (isShorter) ShareOutWidth(strip);
        _isUpdatingTabs = false;
    }

    /// <summary>
    /// WinUI calls it dropped outside whenever nothing took the tab: also after Escape, where the button is still down, and
    /// over the strip itself when its tabs can't be moved.
    /// </summary>
    private bool IsTornOff(TabView strip)
    {
        if (_tabs != strip || _shownTabs is not { CanTearOff: true } || IsMouseDown() || !GetCursorPos(out var at)) return false;
        var corner = ContentCorner();
        var scale = strip.XamlRoot.RasterizationScale;
        var (x, y) = ((at.X - corner.X) / scale, (at.Y - corner.Y) / scale);
        return x < 0 || x > strip.XamlRoot.Size.Width || y < 0 || y > strip.TransformToVisual(null).TransformPoint(default).Y + strip.ActualHeight;
    }

    /// <summary>By a right click, by a finger that holds the tab, or by the keys for a menu.</summary>
    private void ShowTabMenu(UIElement tab, ContextRequestedEventArgs e)
    {
        if (e.Handled || Renderer.WindowTabMenu((string)((TabViewItem)tab).Tag) is not { } menu) return;
        e.Handled = true;
        if (e.TryGetPosition(tab, out var at)) menu.ShowAt(tab, new() { Position = at });
        else menu.ShowAt((TabViewItem)tab);
    }

    /// <summary>The strip does it before it has laid out a change, so its arrows would stay when all tabs fit again. It does it anew for another width.</summary>
    private static void ShareOutWidth(TabView strip)
    {
        strip.UpdateLayout();
        strip.Margin = new Thickness(0, 0, 1, 0);
        strip.UpdateLayout();
        strip.Margin = new Thickness(0);
        strip.UpdateLayout();
    }

    private void OnTextScaleChanged()
    {
        Renderer.ApplyPaneWidths();
        Renderer.ApplySymbolSizes();
        if (_tabs is not null) GrowTabs();
    }

    /// <summary>
    /// WinUI gives a tab at least 100 points, half of them for its title, however large the person's text is. It also keeps
    /// 8 points free above the tabs, and a large title needs some of them.
    /// </summary>
    private void GrowTabs()
    {
        Application.Current.Resources["TabViewItemMinWidth"] = 50 + 50 * TepWinUIApplication.TextScale;
        if (_tabs is not { } strip) return;
        // A tab's text size, in the font that this PC has for it. The tab adds its border.
        var title = new TextBlock { Text = "X", FontSize = TepWinUIApplication.ShownTextSize(12), IsTextScaleFactorEnabled = false };
        title.Measure(new Windows.Foundation.Size(double.PositiveInfinity, double.PositiveInfinity));
        strip.Padding = new Thickness(0, Math.Clamp(TitleBarHeight - Math.Ceiling(title.DesiredSize.Height) - 2, 0, 8), 0, 0);
        if (strip.IsLoaded) ShareOutWidth(strip);
    }

    /// <summary>
    /// Keeps the selected tab in sight in a narrower window. WinUI does it only while the tabs change their width, so no
    /// longer once all have the smallest one. <see cref="ShareOutWidth"/> ends with the width it began with.
    /// </summary>
    private void QueueSelectedTab()
    {
        if (_isSelectedTabQueued) return;
        _isSelectedTabQueued = true;
        DispatcherQueue.Enqueue(() =>
        {
            _isSelectedTabQueued = false;
            if (_tabs is not { } strip || strip.ActualWidth == _stripWidth) return;
            _stripWidth = strip.ActualWidth;
            (strip.SelectedItem as TabViewItem)?.StartBringIntoView(new BringIntoViewOptions { AnimationDesired = false });
        });
    }

    /// <summary>
    /// A drag takes the tab out of the strip and puts it back, and chooses another tab in between,
    /// so what a person did is read once all of that is over.
    /// </summary>
    private void QueueTabCheck()
    {
        if (_isUpdatingTabs || _isTabCheckQueued) return;
        _isTabCheckQueued = true;
        DispatcherQueue.Enqueue(Microsoft.UI.Dispatching.DispatcherQueuePriority.Low, () =>
        {
            _isTabCheckQueued = false;
            if (_tabs is not { } strip || _shownTabs is not { } shown) return;
            var now = strip.TabItems.OfType<TabViewItem>().Select(i => (string)i.Tag).ToList();
            var before = shown.Tabs.Select(t => t.Key).ToList();
            if (now.Count != before.Count) return; // still in the air
            if (TabOrder.Moved(before, now) is { } move) Wish($"move {move.Key} {move.Index}");
            else if (strip.SelectedItem is TabViewItem { Tag: string key } && key != shown.Selected) Wish($"select {key}");
        });
    }

    private void Wish(string what, TabViewItem tab) => Wish($"{what} {(string)tab.Tag}");

    private void Wish(string wish)
    {
        if (_wishTimer is null)
        {
            _wishTimer = DispatcherQueue.CreateTimer();
            _wishTimer.IsRepeating = false;
            _wishTimer.Interval = WishTime;
            _wishTimer.OnTick(() => UpdateTabs());
        }
        _wishTimer.Stop();
        _wishTimer.Start();
        _wish?.Invoke(wish);
    }

    /// <summary>A TabView has these keys only while the focus is in it, and here the content is elsewhere.</summary>
    private IReadOnlyList<KeyboardAccelerator> TabAccelerators => _tabAccelerators ??= new[]
    {
        Accelerator(VirtualKey.Tab, VirtualKeyModifiers.Control, () => ChooseNext(1)),
        Accelerator(VirtualKey.Tab, VirtualKeyModifiers.Control | VirtualKeyModifiers.Shift, () => ChooseNext(-1)),
        Accelerator(VirtualKey.F4, VirtualKeyModifiers.Control, () =>
        {
            if (_tabs?.SelectedItem is TabViewItem { IsClosable: true } tab) Wish("close", tab);
        }),
    };
    private KeyboardAccelerator[]? _tabAccelerators;

    private void ChooseNext(int step)
    {
        if (_tabs is not { TabItems.Count: > 1 } strip) return;
        strip.SelectedIndex = (Math.Max(strip.SelectedIndex, 0) + step + strip.TabItems.Count) % strip.TabItems.Count;
    }

    private static KeyboardAccelerator Accelerator(VirtualKey key, VirtualKeyModifiers modifiers, Action action)
    {
        var accelerator = new KeyboardAccelerator { Key = key, Modifiers = modifiers };
        accelerator.Invoked += (_, e) =>
        {
            e.Handled = true;
            action();
        };
        return accelerator;
    }
}
