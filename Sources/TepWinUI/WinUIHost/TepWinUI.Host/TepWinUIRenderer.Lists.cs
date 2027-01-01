using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using TepWinUI.Core;

namespace TepWinUI.Host;

public sealed partial class TepWinUIRenderer
{
    // A tappable row's chrome: the Fluent selection indicator (a short accent pill at the leading
    // edge, as ListViewItem draws it) beside the row's own content.
    private readonly System.Runtime.CompilerServices.ConditionalWeakTable<Button, Grid> _rowChromes = new();

    private Grid RowChrome(Button button)
    {
        if (_rowChromes.TryGetValue(button, out var chrome)) return chrome;
        chrome = new Grid();
        chrome.Children.Add(SelectionIndicator());
        var content = button.Content;
        button.Content = chrome;
        _rowChromes.Add(button, chrome);
        if (content is UIElement view) SetRowChromeContent(chrome, view);
        else if (content is string title) SetButtonTitle(button, title);
        return chrome;
    }

    internal static Border SelectionIndicator() => new()
    {
        Width = 3,
        Height = 16,
        CornerRadius = new CornerRadius(1.5),
        HorizontalAlignment = HorizontalAlignment.Left,
        VerticalAlignment = VerticalAlignment.Center,
        Margin = new Thickness(-9, 0, 0, 0), // in the row's leading padding
        Visibility = Visibility.Collapsed,
        IsHitTestVisible = false,
    };

    // The rows of selectable lists that are not buttons: what the list has as its child for them.
    private readonly Dictionary<ulong, TepListRow> _listRows = new();

    /// <summary>The rows that can't be selected and aren't buttons, and still need a surface or a height of their own.</summary>
    private readonly HashSet<ulong> _plainRows = new();

    /// <summary>How the rows of a list look, and how many of them came before the next one, built or not.</summary>
    private sealed class RowLook(bool alternates, double? minHeight)
    {
        public readonly bool Alternates = alternates;
        public readonly double? MinHeight = minHeight;
        /// <summary>The whole room between two rows, if the app says so.</summary>
        public double? Spacing;
        /// <summary>What a row leaves below, so that there is that room with what the list and the rows leave themselves.</summary>
        public double Below => Spacing is { } room ? room - 2 - Around : 0;
        /// <summary>What the list or section leaves between the views in it. A view that isn't in the window yet doesn't know its parent.</summary>
        public double Around;
        public static double SpacingOf(UIElement view, double otherwise) =>
            view switch { ScrollViewer list => ListRowsOf(list).Spacing, StackPanel stack => stack.Spacing, TepStackLayoutPanel stack => stack.Spacing, _ => otherwise };
        public double? SectionSpacing;
        public string? Background;
        public int Sections, Rows;
        public bool NeedsSurface => Alternates || MinHeight is not null || HasOwn(Background);
        public static bool HasOwn(string? background) => background is not null && BrushFrom(background) is not SolidColorBrush { Color.A: 0 };
    }

    /// <summary>Every other row's, as in tables: a twentieth of the text's color.</summary>
    private static Brush? AlternateBrush(ElementTheme theme) =>
        ThemeBrush("TextFillColorPrimaryBrush", theme) is SolidColorBrush text ? new SolidColorBrush(text.Color) { Opacity = 0.05 } : null;

    private static void SetMinHeight(FrameworkElement row, double? height)
    {
        if (height is { } least) row.MinHeight = Math.Max(0, least - 2); // without its margin
        else if (row.MinHeight != 0) row.ClearValue(FrameworkElement.MinHeightProperty);
    }

    /// <summary>The room above a section's header, or above its rows when it has none.</summary>
    private static void SpaceSection(FrameworkElement element, double? spacing, double around, bool isFirst)
    {
        if (element is not StackPanel { Children: [Grid header, ..] } section) return;
        // Without a header only the room tells it from the section before.
        double? above = isFirst ? null : spacing is { } own ? Math.Max(0, own - around) : header.Visibility == Visibility.Visible ? null : 16;
        var hasHeader = header.Visibility == Visibility.Visible;
        header.Padding = new Thickness(16, hasHeader ? above ?? 12 : 12, 16, 4);
        section.Padding = new Thickness(0, hasHeader ? 0 : above ?? 0, 0, 0);
    }

    /// <summary>A button or link in a selectable list does by itself what a click on it does.</summary>
    private bool WantsListRow(TepWinUIWidgetNode node, TepWinUIWidgetNode parent)
    {
        // A menu around a tagged view has the row's number too, and is the row.
        if (parent.ListRowIndex is not null && (parent.Kind is "contextMenu" or "swipeActions" || IsPresentationKind(parent.Kind))) return false;
        return node.ListRowIndex is not null && WithoutWrappers(node).Kind is not ("button" or "navigationLink" or "section"); // the rows in a section are rows, not it
    }

    private TepWinUIWidgetNode WithoutWrappers(TepWinUIWidgetNode view)
    {
        while (view.Kind != "section" && (ListRowWrapperKinds.Contains(view.Kind) || IsPresentationKind(view.Kind)) && view.SafeChildren.Count > 0 &&
            _store.Nodes.TryGetValue(view.SafeChildren[0], out var inner)) view = inner;
        return view;
    }

    // Where a selection with Shift starts, by list.
    private readonly Dictionary<ulong, int> _rowAnchors = new();
    // The rows selected with it, from there to the last one. In a long list the first may not be built any more.
    private readonly Dictionary<ulong, List<int>> _rowExtents = new();

    /// <summary>
    /// As Windows' own lists do: a click selects one row, with Ctrl it adds a row or takes it out,
    /// and with Shift it selects all rows from the last one clicked.
    /// </summary>
    private void ChooseListRow(ulong row, ulong list, bool toggles, bool extends)
    {
        if (!_store.Nodes.TryGetValue(row, out var node) || node.ListRowIndex is not { } index) return;
        if (!_store.Nodes.TryGetValue(list, out var listNode) || !listNode.SelectsSeveral)
        {
            _events.SendSelectionChanged(list, index);
            return;
        }
        if (toggles && !extends)
        {
            _rowAnchors[list] = index;
            _rowExtents.Remove(list);
            _events.SendSelectionChanged(list, index);
            return;
        }
        List<int> chosen = [index];
        if (extends && _rowAnchors.TryGetValue(list, out var anchor))
        {
            List<int> Range(int from) => ListRowRange.Between(
                list, from, index,
                view => _store.Nodes.TryGetValue(view, out var n) ? n.SafeChildren : [],
                view => _listRows.TryGetValue(view, out var r) && r.List == list && r.IsEnabled &&
                    _store.Nodes.TryGetValue(view, out var n) ? n.ListRowIndex : null);
            if (AreAllBuilt(list, anchor, index))
            {
                chosen = Range(anchor);
                if (chosen[0] != anchor) chosen.Reverse();
            }
            else if (_rowExtents.TryGetValue(list, out var extent) && extent[0] == anchor && AreAllBuilt(list, extent[^1], index))
                chosen = ListRowRange.Extended(extent, Range(extent[^1]));
            else if (BuiltRange(list, index, anchor) is { } built) chosen = built;
            else _rowAnchors[list] = index; // the row where it began is gone
            _rowExtents[list] = chosen;
        }
        else
        {
            _rowAnchors[list] = index;
            _rowExtents[list] = chosen;
        }
        _events.SendSelectionChanges(list, chosen.Prepend(-1).ToArray()); // each is added or taken out, so none may be selected before
    }

    /// <summary>What a list shows, in that order: its rows that can be selected, and the placeholders of those not built.</summary>
    private List<ulong> ShownListRows(ulong list) => ListRowRange.Shown(
        list,
        view => _store.Nodes.TryGetValue(view, out var n) ? n.SafeChildren : [],
        view => _listRows.TryGetValue(view, out var row) ? row.List == list && row.IsEnabled : _lazyPlaceholders.ContainsKey(view)).ToList();

    /// <summary>Whether two rows are built, and all between them. Those between may not be when the two are in different sections.</summary>
    private bool AreAllBuilt(ulong list, int from, int to)
    {
        var shown = ShownListRows(list);
        int At(int number) => shown.FindIndex(view => _listRows.ContainsKey(view) && _store.Nodes[view].ListRowIndex == number);
        var (first, second) = (At(from), At(to));
        return first >= 0 && second >= 0 && !shown.GetRange(Math.Min(first, second), Math.Abs(first - second)).Any(_lazyPlaceholders.ContainsKey);
    }

    /// <summary>
    /// The rows from <paramref name="anchor"/> to the one with number <paramref name="index"/>, which are built a part at a
    /// time for it, and then those that were before. Null if the anchor isn't in the list any more.
    /// </summary>
    private List<int>? BuiltRange(ulong list, int index, int anchor)
    {
        const int part = 200, kept = 20;
        var focus = FocusedListRow(list);
        Dictionary<ulong, TepLazyRows> before = [];
        // A row that was there first is above more often than not.
        var range = Path(anchor > index) ?? Path(anchor < index);
        FocusListRowAgain(list, focus);
        range?.Reverse();
        return range;

        List<int>? Path(bool down)
        {
            var path = PathTo(down);
            foreach (var rows in before.Values) BuildListRows(rows.Group, rows.BuiltFirst, rows.BuiltEnd);
            return path;
        }

        List<int>? PathTo(bool down)
        {
            List<int> path = [index];
            var last = (Placeholder: 0ul, First: -1, Count: 0);
            while (true)
            {
                var shown = ShownListRows(list);
                var at = shown.FindIndex(view => _listRows.ContainsKey(view) && _store.Nodes[view].ListRowIndex == path[^1]);
                if (at < 0) return null;
                for (at += down ? 1 : -1; at >= 0 && at < shown.Count && _listRows.ContainsKey(shown[at]); at += down ? 1 : -1)
                {
                    if (_store.Nodes[shown[at]].ListRowIndex is not { } number) continue;
                    path.Add(number);
                    if (number == anchor) return path;
                }
                if (at < 0 || at >= shown.Count) return null;
                var rows = _lazyPlaceholders[shown[at]].Rows;
                if (last == (shown[at], rows.First, rows.Count)) return null; // the app didn't build any
                last = (shown[at], rows.First, rows.Count);
                var (first, end) = (0, rows.Total);
                if (rows.Total > ShortSection)
                {
                    before.TryAdd(rows.Group, rows);
                    (first, end) = down ? (rows.First - kept, rows.First + part) : (rows.First + rows.Count - part, rows.First + rows.Count + kept);
                }
                _events.SendRowsNeeded(shown[at], Math.Max(0, first), Math.Min(rows.Total, end));
            }
        }
    }

    private void BuildListRows(ulong group, int first, int end)
    {
        var placeholder = _lazyPlaceholders.FirstOrDefault(p => p.Value.Rows.Group == group);
        if (placeholder.Value.Rows is not null) _events.SendRowsNeeded(placeholder.Key, first, end);
    }

    private (ulong Handle, int? Number, FocusState State) FocusedListRow(ulong list)
    {
        var (focused, row) = _listRows.FirstOrDefault(r => r.Value.List == list && r.Value.FocusState != FocusState.Unfocused);
        return (focused, _store.Nodes.TryGetValue(focused, out var node) ? node.ListRowIndex : null, row?.FocusState ?? FocusState.Unfocused);
    }

    /// <summary>For when the row that had the focus was built again.</summary>
    private void FocusListRowAgain(ulong list, (ulong Handle, int? Number, FocusState State) focus)
    {
        if (focus.Number is null || _listRows.ContainsKey(focus.Handle) ||
            _listRows.FirstOrDefault(r => r.Value.List == list && _store.Nodes.TryGetValue(r.Key, out var n) && n.ListRowIndex == focus.Number).Value is not { } again) return;
        again.UpdateLayout();
        again.Focus(focus.State);
    }

    private bool GoToNextListRow(ulong row, ulong list, bool down, bool focusOnly, bool extends) =>
        NextListRow(row, list, down) is { } next && GoToListRow(next, list, focusOnly, extends);

    private bool GoToListRow(ulong row, ulong list, bool focusOnly, bool extends)
    {
        if (!_listRows.TryGetValue(row, out var view)) return false;
        view.Focus(FocusState.Keyboard);
        if (!focusOnly) ChooseListRow(row, list, toggles: false, extends);
        return true;
    }

    /// <summary>
    /// To the list's first or last row. Those between needn't be built for it, but with Shift they are selected, so
    /// they are built a part at a time.
    /// </summary>
    private bool GoToEndOfList(ulong row, ulong list, bool down, bool focusOnly, bool extends)
    {
        const int part = 200, kept = 20;
        extends = extends && !focusOnly && _store.Nodes.TryGetValue(list, out var node) && node.SelectsSeveral;
        var last = (Placeholder: 0ul, First: -1, Count: 0);
        while (true)
        {
            var shown = ShownListRows(list);
            if (shown.Count == 0) return false;
            var at = down ? shown.Count - 1 : 0;
            if (extends)
            {
                var from = shown.IndexOf(row);
                if (from < 0) return false;
                at = from;
                for (var i = from; i >= 0 && i < shown.Count && _listRows.ContainsKey(shown[i]); i += down ? 1 : -1) at = i;
                if (at != from) ChooseListRow(row = shown[at], list, toggles: false, extends: true);
                at += down ? 1 : -1;
                if (at < 0 || at >= shown.Count) break;
            }
            else if (_listRows.ContainsKey(shown[at]))
            {
                row = shown[at];
                break;
            }
            var rows = _lazyPlaceholders[shown[at]].Rows;
            if (last == (shown[at], rows.First, rows.Count)) return false; // the app didn't build any
            last = (shown[at], rows.First, rows.Count);
            var (first, end) = (0, rows.Total);
            if (rows.Total > ShortSection)
            {
                var hiddenEnd = rows.First + rows.Count;
                (first, end) = extends
                    ? down ? (rows.First - kept, rows.First + part) : (hiddenEnd - part, hiddenEnd + kept)
                    : down ? (hiddenEnd - 2 * kept, hiddenEnd) : (0, 2 * kept);
            }
            _events.SendRowsNeeded(shown[at], Math.Max(0, first), Math.Min(rows.Total, end));
        }
        if (!_listRows.TryGetValue(row, out var view)) return false;
        view.UpdateLayout(); // a row that was just built can't have the focus before
        view.Focus(FocusState.Keyboard);
        if (!focusOnly && !extends) ChooseListRow(row, list, toggles: false, extends: false);
        return true;
    }

    /// <summary>To the last row that still shows once the one with the focus is at the list's other edge.</summary>
    private bool GoToNextListPage(ulong row, ulong list, bool down, bool focusOnly, bool extends)
    {
        if (!_listRows.TryGetValue(row, out var start) || ScrollerAround(start) is not { } scroller) return false;
        var room = scroller.ViewportHeight - start.ActualHeight;
        var target = row;
        while (NextListRow(target, list, down) is { } next && _listRows.TryGetValue(target, out var from) && _listRows.TryGetValue(next, out var to))
        {
            // From one to the next: rows built meanwhile may have moved both.
            var step = to.TransformToVisual(from).TransformPoint(default).Y;
            room -= down ? step + to.ActualHeight - from.ActualHeight : -step;
            if (room < 0 && target != row) break;
            target = next;
            // As it goes: the rows that it began with may not be built any more at the end.
            if (extends && !focusOnly) ChooseListRow(target, list, toggles: false, extends: true);
            if (room < 0) break;
        }
        return target != row && GoToListRow(target, list, focusOnly, extends);
    }

    /// <summary>The next row that can be selected, which is built if it isn't yet, or null at the end of the list.</summary>
    private ulong? NextListRow(ulong row, ulong list, bool down)
    {
        // Rows that can't be selected may come first among those built now.
        for (var built = 0; built < 10; built++)
        {
            var shown = ShownListRows(list);
            var from = shown.IndexOf(row);
            var to = down ? from + 1 : from - 1;
            if (from < 0 || to < 0 || to >= shown.Count) return null;
            if (_listRows.TryGetValue(shown[to], out var next))
            {
                if (built > 0) next.UpdateLayout(); // it can't have the focus before
                return shown[to];
            }
            var rows = _lazyPlaceholders[shown[to]].Rows;
            var (first, end) = (0, rows.Total);
            if (rows.Total > ShortSection)
            {
                var half = Math.Max(rows.BuiltCount, 40) / 2;
                first = Math.Clamp((down ? rows.First : rows.First + rows.Count) - half, 0, rows.Total - 2 * half);
                end = first + 2 * half;
            }
            _events.SendRowsNeeded(shown[to], first, end);
        }
        return null;
    }

    /// <summary>Also the rows not built yet. Those of a long list are built a part at a time, and then as many as before.</summary>
    private bool ChooseAllListRows(ulong list)
    {
        if (!_store.Nodes.TryGetValue(list, out var node) || !node.SelectsSeveral) return false;
        const int part = 200;
        var focus = FocusedListRow(list);
        HashSet<int> all = [];
        void Add()
        {
            foreach (var view in ShownListRows(list))
                if (_listRows.ContainsKey(view) && _store.Nodes[view].ListRowIndex is { } index) all.Add(index);
        }
        HashSet<ulong> done = [];
        while (ShownListRows(list).Where(_lazyPlaceholders.ContainsKey).Select(v => _lazyPlaceholders[v].Rows).FirstOrDefault(r => done.Add(r.Group)) is { } rows)
        {
            if (rows.Total <= ShortSection)
            {
                BuildListRows(rows.Group, 0, rows.Total);
                continue;
            }
            var count = Math.Min(part, rows.Total - 1); // with all of them built there would be no placeholder to ask by
            for (var first = 0; first < rows.Total; first += count)
            {
                BuildListRows(rows.Group, Math.Min(first, rows.Total - count), Math.Min(first + count, rows.Total));
                Add();
            }
            BuildListRows(rows.Group, rows.BuiltFirst, rows.BuiltEnd);
        }
        Add();
        _events.SendSelectionChanges(list, all.Prepend(-1).ToArray());
        FocusListRowAgain(list, focus);
        return true;
    }

    private UIElement AsListRow(ulong handle, UIElement element, TepWinUIWidgetNode parent)
    {
        var wants = _store.Nodes.TryGetValue(handle, out var node) &&
            (_cards.Contains(handle) || WantsListRow(node, parent) || (parent.Kind is "list" or "section" && _plainRows.Contains(handle)));
        if (!_listRows.TryGetValue(handle, out var row))
        {
            if (!wants) return element;
            _listRows[handle] = row = new TepListRow();
        }
        if (!wants)
        {
            row.View = null;
            _listRows.Remove(handle);
            return element;
        }
        if (!ReferenceEquals(row.View, element)) DetachFromParent(element);
        row.View = element;
        return row;
    }

    /// <summary>A button's plain title; in a row's button it goes beside the selection indicator.</summary>
    /// <summary>The label of Button("Title", systemImage: "name"): the symbol, the title or both.</summary>
    private sealed class SymbolLabel : StackPanel
    {
        public readonly FontIcon Icon = new() { FontSize = 16 };
        public readonly TextBlock Title = new() { VerticalAlignment = VerticalAlignment.Center };

        public SymbolLabel()
        {
            Orientation = Orientation.Horizontal;
            Children.Add(Icon);
            Children.Add(Title);
        }
    }

    private SymbolLabel? SymbolLabelOf(Button button) =>
        (_rowChromes.TryGetValue(button, out var chrome) ? chrome.Children.ElementAtOrDefault(1) : button.Content) as SymbolLabel;

    private void ShowButtonLabel(Button button, TepWinUIWidgetNode node)
    {
        if (string.IsNullOrEmpty(node.FluentIcon) && string.IsNullOrEmpty(node.FluentGlyph))
        {
            if (node.Title is not null) SetButtonTitle(button, node.Title);
            return;
        }
        var chrome = _rowChromes.TryGetValue(button, out var row) ? row : null;
        var shown = SymbolLabelOf(button);
        var label = shown ?? new SymbolLabel();
        SetSymbol(label.Icon, node.FluentIcon, node.FluentGlyph);
        SizeSymbol(label.Icon, node);
        label.Title.Text = node.Title ?? string.Empty;
        label.Title.Visibility = string.IsNullOrEmpty(node.Title) ? Visibility.Collapsed : Visibility.Visible;
        label.Spacing = string.IsNullOrEmpty(node.Title) ? 0 : 8;
        if (shown is null && chrome is not null) SetRowChromeContent(chrome, label);
        else if (shown is null) button.Content = label;
        // A button is named by its string content only.
        if (string.IsNullOrEmpty(node.AutomationName)) SetOptional(button, Microsoft.UI.Xaml.Automation.AutomationProperties.NameProperty, node.Title);
    }

    private void SetButtonTitle(Button button, string title)
    {
        if (!_rowChromes.TryGetValue(button, out var chrome))
        {
            button.Content = title;
            return;
        }
        var label = chrome.Children.Count > 1 ? chrome.Children[1] as TextBlock : null;
        var previous = label?.Text ?? string.Empty;
        if (label is not null) label.Text = title;
        else SetRowChromeContent(chrome, new TextBlock { Text = title });
        // A button is named by its string content, which it no longer has; a name the app set stays.
        var name = Microsoft.UI.Xaml.Automation.AutomationProperties.GetName(button);
        if (name.Length == 0 || name == previous) Microsoft.UI.Xaml.Automation.AutomationProperties.SetName(button, title);
    }

    private static void SetRowChromeContent(Grid chrome, UIElement content)
    {
        if (chrome.Children.Count > 1 && ReferenceEquals(chrome.Children[1], content)) return;
        while (chrome.Children.Count > 1) chrome.Children.RemoveAt(1);
        DetachFromParent(content);
        chrome.Children.Add(content);
    }

    // A List scrolls its rows itself, as in SwiftUI. Inside a ScrollView it is as tall as its rows.
    private static ScrollViewer CreateList() => new() { Content = new TepListPanel { Orientation = Orientation.Vertical } };

    private static StackPanel ListRowsOf(ScrollViewer list) => (StackPanel)list.Content;

    // ---- Sections ------------------------------------------------------------------------

    /// <summary>
    /// A Section: a header row, then its rows. The header row holds a disclosure chevron when the
    /// section can collapse, then its header view or title, inset to line up with the rows'
    /// content; clicking the chevron (or the header) flips the section's isExpanded binding.
    /// </summary>
    private StackPanel CreateSection(ulong handle)
    {
        var section = new StackPanel { Orientation = Orientation.Vertical };
        var header = new Grid { Padding = new Thickness(16, 12, 16, 4), Visibility = Visibility.Collapsed };
        header.ColumnDefinitions.Add(new ColumnDefinition { Width = GridLength.Auto });
        header.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(1, GridUnitType.Star) });
        var chevron = new Button
        {
            Padding = new Thickness(4),
            Margin = new Thickness(-4, 0, 4, 0), // its glyph, not its frame, is level with the rows
            BorderThickness = new Thickness(0),
            Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent),
            VerticalAlignment = VerticalAlignment.Center,
            Visibility = Visibility.Collapsed,
            Content = new FontIcon { FontFamily = SegoeIcons, FontSize = 10, Glyph = "\uE70D" },
        };
        chevron.Click += (_, _) =>
        {
            if (!_isApplyingProperties && _store.Nodes.TryGetValue(handle, out var node))
                _events.SendBoolChanged(handle, !node.IsExpanded);
        };
        header.Children.Add(chevron);
        var title = new TextBlock
        {
            Style = (Style)Application.Current.Resources["BodyStrongTextBlockStyle"],
            VerticalAlignment = VerticalAlignment.Center,
            Visibility = Visibility.Collapsed,
        };
        Grid.SetColumn(title, 1);
        header.Children.Add(title);
        section.Children.Add(header);
        return section;
    }

    private void SyncSectionHeader(StackPanel section, TepWinUIWidgetNode node)
    {
        if (section.Children.Count == 0 || section.Children[0] is not Grid header) return;
        var chevron = (Button)header.Children[0];
        var title = (TextBlock)header.Children[1];
        chevron.Visibility = node.IsCollapsible ? Visibility.Visible : Visibility.Collapsed;
        if (chevron.Content is FontIcon icon) icon.Glyph = node.IsExpanded ? "\uE70D" : "\uE76C"; // ChevronDown / ChevronRight
        var expandName = node.IsExpanded ? "Collapse" : "Expand";
        Microsoft.UI.Xaml.Automation.AutomationProperties.SetName(chevron, $"{expandName} {node.Title}".Trim());
        title.Text = node.Title ?? string.Empty;
        title.Visibility = !node.SectionHasHeaderView && !string.IsNullOrEmpty(node.Title) ? Visibility.Visible : Visibility.Collapsed;
        UpdateSectionHeaderVisibility(header, node);
        // A header given as plain text looks like one given as a title, unless it has its own font.
        if (node.SectionHasHeaderView && node.SafeChildren.Count > 0 &&
            _store.Nodes.TryGetValue(node.SafeChildren[0], out var headerNode) &&
            headerNode is { Kind: "text", FontSize: null, FluentFontWeight: null } &&
            TryGetContentElement(headerNode.Handle, out var headerText))
        {
            if (headerText is TextBlock text) text.FontWeight = title.FontWeight;
            else if (headerText is RichTextBlock pictured) pictured.FontWeight = title.FontWeight;
        }
    }

    private static void UpdateSectionHeaderVisibility(Grid header, TepWinUIWidgetNode node) =>
        header.Visibility = node.IsCollapsible || node.SectionHasHeaderView || !string.IsNullOrEmpty(node.Title)
            ? Visibility.Visible
            : Visibility.Collapsed;

    private void SetSectionChildren(StackPanel section, TepWinUIWidgetNode node, IReadOnlyList<UIElement> childElements)
    {
        if (section.Children.Count == 0 || section.Children[0] is not Grid header) return;
        var rows = childElements;
        while (header.Children.Count > 2) header.Children.RemoveAt(2);
        if (node.SectionHasHeaderView && childElements.Count > 0)
        {
            var headerView = childElements[0];
            DetachFromParent(headerView);
            Grid.SetColumn((FrameworkElement)headerView, 1);
            header.Children.Add(headerView);
            rows = childElements.Skip(1).ToList();
        }
        // The header row stays first; rows that stay keep their focus and scroll position.
        SyncPanelChildren(section, rows.Prepend(header).ToList());
        SyncSectionHeader(section, node);
    }

    // Level with the content of a tappable row: its margin and padding below.
    private static readonly TepWinUIInsets DefaultRowInsets = new(16, 4, 16, 4);
    private static readonly TepWinUIInsets SwitchRowInsets = new(16, 0, 16, 0);

    private sealed record RowInset(Thickness Own, Thickness Applied);
    private readonly System.Runtime.CompilerServices.ConditionalWeakTable<FrameworkElement, RowInset> _rowInsets = new();

    /// <summary>Insets a row that is not a button from the list's edges, on top of its own .padding (its Margin).</summary>
    private void InsetRow(FrameworkElement row, TepWinUIInsets? rowInsets, double spacing = 0)
    {
        var insets = rowInsets ?? DefaultRowInsets;
        // An update sets the row's own margin again, or leaves what was applied here before.
        var own = _rowInsets.TryGetValue(row, out var last) && row.Margin == last.Applied ? last.Own : row.Margin;
        var applied = new Thickness(own.Left + insets.Left, own.Top + insets.Top, own.Right + insets.Right, own.Bottom + insets.Bottom + spacing);
        row.Margin = applied;
        _rowInsets.AddOrUpdate(row, new RowInset(own, applied));
    }

    // Wrappers a List row can sit in (ForEach flattens into its parent).
    private static readonly HashSet<string> ListRowWrapperKinds = new() { "group", "section", "contextMenu", "swipeActions" };

    /// <summary>
    /// Whether the rows are in this view. A GeometryReader or ViewThatFits is a row itself: with the insets on its content,
    /// it would tell the app a width that the content doesn't have.
    /// </summary>
    private bool WrapsRows(TepWinUIWidgetNode view) =>
        IsPresentationKind(view.Kind) || ListRowWrapperKinds.Contains(view.Kind) &&
        !(view is { Kind: "group", GestureKind: "geometry" or "proposal" } &&
            WithoutWrappers(view).Kind is not ("button" or "navigationLink" or "menu" or "toggle" or "section"));

    /// <summary>
    /// SwiftUI List rows span the list's width with leading content; a tappable row
    /// (Button / NavigationLink) is not drawn as a bordered push button, and the selected
    /// row is highlighted. Runs once per batch, after children have landed, for the lists in which
    /// anything changed.
    /// </summary>
    private void SyncListRows()
    {
        foreach (var node in _store.Nodes.Values)
        {
            if (node.Kind is not ("list" or "form") || !_changed.Within(node.Handle, _store.Nodes)) continue;
            RowPasses = (RowPasses.Lists + 1, RowPasses.Sidebars);
            if (node.Kind == "form")
            {
                StyleFormRows(node, depth: 0, around: 0);
                var sections = 0;
                var around = TryGetContentElement(node.Handle, out var form) ? RowLook.SpacingOf(form, 0) : 0;
                foreach (var child in node.SafeChildren)
                    if (_store.Nodes.TryGetValue(child, out var part) && part.Kind == "section" && _elements.TryGetValue(child, out var section))
                        SpaceSection((FrameworkElement)ContentElementOf(child, section), node.ListSectionSpacing, around, isFirst: sections++ == 0);
            }
            if (node.Kind != "list") continue;
            if (TryGetContentElement(node.Handle, out var list) && list is ScrollViewer scroller)
            {
                ApplyListStyle(node, ListRowsOf(scroller));
                HoldScroll(scroller, null, node.ScrollAnchorY, null, node.ScrollSizeAnchorY);
            }
            var look = new RowLook(node.AlternatesRows, node.MinListRowHeight) { Spacing = node.ListRowSpacing, Around = _elements.TryGetValue(node.Handle, out var shown) ? RowLook.SpacingOf(ContentElementOf(node.Handle, shown), 0) : 0, SectionSpacing = node.ListSectionSpacing };
            StyleListRows(node, node.Handle, depth: 0, look);
            if (shown is not null && ContentElementOf(node.Handle, shown) is ScrollViewer { Content: TepListPanel rows }) (rows.RowCount, rows.SelectsSeveral) = (look.Rows, node.SelectsSeveral);
        }
    }

    /// <summary>
    /// Goes through all lists and sidebars as if everything had changed, and says what that moved or
    /// colored anew: a row that an update should have reached. For tests.
    /// </summary>
    internal List<string> RowsLeftBehind()
    {
        string Look(UIElement element) => element is not FrameworkElement e ? "" :
            $"{e.HorizontalAlignment} {e.VerticalAlignment} {e.Margin} " + e switch
            {
                Button b => $"{b.Padding} {b.HorizontalContentAlignment} {(b.Background as SolidColorBrush)?.Color}",
                TepListRow r => $"{r.Padding} {r.IsEnabled} {(r.Background as SolidColorBrush)?.Color}",
                NavigationView v => $"{(v.SelectedItem as NavigationViewItem)?.Content} " +
                    string.Join(",", v.MenuItems.Concat(v.FooterMenuItems).OfType<NavigationViewItem>().Select(i => $"{i.Content} {i.IsEnabled} {i.InfoBadge?.Value}")),
                _ => "",
            };
        Dictionary<ulong, string> Looks() => _elements.ToDictionary(e => e.Key,
            e => $"{Look(e.Value)} | {Look(ContentElementOf(e.Key, e.Value))} | {(_listRows.TryGetValue(e.Key, out var row) ? Look(row) : "")}");
        var before = Looks();
        foreach (var node in _store.Nodes.Values) _changed.Add(node.Handle);
        OnBatchApplied();
        return Looks().Where(e => before.TryGetValue(e.Key, out var was) && was != e.Value)
            .Select(e => $"{_store.Nodes.GetValueOrDefault(e.Key)?.Kind} {e.Key}: {before[e.Key]} -> {e.Value}").ToList();
    }

    /// <summary>
    /// A Form's rows are on cards, as those of Windows' own settings, and the cards are level with the section headers.
    /// Its buttons stay buttons, at the leading edge, and a footer is a note under the cards.
    /// </summary>
    private void StyleFormRows(TepWinUIWidgetNode container, int depth, double around)
    {
        if (depth > 8) return;
        IEnumerable<ulong> rows = IsPresentationKind(container.Kind) ? container.SafeChildren.Take(1) : container.SafeChildren;
        if (container is { Kind: "section", SectionHasHeaderView: true }) rows = rows.Skip(1); // its header row insets it
        var notes = container is { Kind: "section", SectionHasFooterView: true } ? container.SafeChildren[^1] : 0;
        // Cards are 4 apart, and the section or form already leaves some room between its views.
        if (_elements.TryGetValue(container.Handle, out var shown)) around = RowLook.SpacingOf(ContentElementOf(container.Handle, shown), around);
        var between = (4 - around) / 2;
        var changed = false;
        foreach (var view in container.SafeChildren)
        {
            var wants = view != notes && rows.Contains(view) && _store.Nodes.TryGetValue(view, out var n) && WantsCard(n);
            changed |= wants ? _cards.Add(view) : _cards.Remove(view);
        }
        if (changed)
        {
            OnChildrenChanged(container.Handle, []);
            OnChildrenChanged(container.Handle, container.SafeChildren);
        }
        foreach (var childHandle in rows)
        {
            if (!_store.Nodes.TryGetValue(childHandle, out var child) ||
                !_elements.TryGetValue(childHandle, out var element)) continue;
            if (WrapsRows(child))
            {
                StyleFormRows(child, depth + 1, around);
                continue;
            }
            if (element is not FrameworkElement row) continue;
            if (_cards.Contains(childHandle) && _listRows.TryGetValue(childHandle, out var card))
            {
                (card.IsPlain, card.IsCard) = (true, true);
                card.SetBackgrounds(RowLook.HasOwn(child.ListRowBackgroundHex) ? BrushFrom(child.ListRowBackgroundHex) : null, null);
                card.Show(isSelected: false, isEnabled: false);
                card.Margin = new Thickness(16, between, 16, between);
                card.MinHeight = 48; // a field or a button with 8 above and below
                // A switch has room of its own around it.
                var insets = child.ListRowInsets ?? (child is { Kind: "toggle", ToggleStyle: not ("checkbox" or "button") } ? SwitchCardInsets : CardInsets);
                card.Padding = new Thickness(Math.Max(0, insets.Left - 1), Math.Max(0, insets.Top - 1), Math.Max(0, insets.Right - 1), Math.Max(0, insets.Bottom - 1));
                InsetRow(row, NoInsets);
                row.HorizontalAlignment = HorizontalAlignment.Stretch;
                row.VerticalAlignment = VerticalAlignment.Center;
                continue;
            }
            if (IsLinkCard(child) && PressedRow(childHandle, child, row) is { } link)
            {
                // With a badge the link is in a view that holds both.
                row.HorizontalAlignment = HorizontalAlignment.Stretch;
                PlaceBadge(row, beside: 15 + 12 + 12); // the arrow
                link.HorizontalAlignment = HorizontalAlignment.Stretch;
                link.HorizontalContentAlignment = HorizontalAlignment.Stretch;
                link.Padding = new Thickness(15, 7, 15, 7);
                link.MinHeight = 48;
                ShowWayOn(RowChrome(link), !child.FillMaxWidth);
                InsetRow(row, new TepWinUIInsets(16, between, 16, between));
                continue;
            }
            var hugs = child.Kind is "button" or "navigationLink" or "menu" && !child.FillMaxWidth;
            row.HorizontalAlignment = hugs ? HorizontalAlignment.Left : HorizontalAlignment.Stretch;
            InsetRow(row, child.ListRowInsets);
        }
    }

    private static readonly TepWinUIInsets CardInsets = new(16, 8, 16, 8), SwitchCardInsets = new(16, 4, 16, 4), NoInsets = new(0, 0, 0, 0);

    /// <summary>The rows of forms that are on a card.</summary>
    private readonly HashSet<ulong> _cards = new();

    /// <summary>
    /// Whether a form's row is put on a card. Buttons and groups are surfaces themselves, and a clear row background asks for none.
    /// </summary>
    private bool WantsCard(TepWinUIWidgetNode row) => !WrapsRows(row) && row.LazyRows is null &&
        (row.ListRowBackgroundHex is null || RowLook.HasOwn(row.ListRowBackgroundHex)) && WithoutWrappers(row) switch
        {
            { Kind: "button" or "navigationLink" } button => button.FluentButtonStyle is not (null or "DefaultButtonStyle" or "AccentButtonStyle"),
            { Kind: "menu" or "link" or "disclosureGroup" or "groupBox" or "divider" or "spacer" or "color" } => false,
            _ => true,
        };

    /// <summary>A link to a page in a form, which is a card that can be pressed, unless the app gives it a style.</summary>
    private static bool IsLinkCard(TepWinUIWidgetNode row) => row is { Kind: "navigationLink", FluentButtonStyle: null };

    /// <summary>The button that a row is, also with a badge beside it.</summary>
    private Button? PressedRow(ulong handle, TepWinUIWidgetNode node, FrameworkElement row) =>
        row as Button ?? (node.BadgeText is null ? null : ContentElementOf(handle, row) as Button);

    /// <summary>The arrow at the end of a card that leads to a page.</summary>
    private static void ShowWayOn(Grid chrome, bool isLeading)
    {
        if (chrome.Children.Count < 2) return;
        if (isLeading) ((FrameworkElement)chrome.Children[1]).HorizontalAlignment = HorizontalAlignment.Left;
        if (chrome.Children.Count > 2) return;
        chrome.Children.Add(new FontIcon
        {
            FontFamily = SegoeIcons, FontSize = 12, Glyph = "\uE76C", MirroredWhenRightToLeft = true,
            HorizontalAlignment = HorizontalAlignment.Right, VerticalAlignment = VerticalAlignment.Center, IsHitTestVisible = false,
        });
    }

    /// <summary>Whether the view is a row that needs a surface which it doesn't have by itself.</summary>
    private bool WantsPlainRow(TepWinUIWidgetNode row, TepWinUIWidgetNode container, RowLook look) =>
        (look.NeedsSurface || RowLook.HasOwn(row.ListRowBackgroundHex)) && !WantsListRow(row, container) && !WrapsRows(row) && row.LazyRows is null &&
        !(row.Kind is "navigationLink" or "button" && row.FluentButtonStyle is not ("DefaultButtonStyle" or "AccentButtonStyle"));

    private void StyleListRows(TepWinUIWidgetNode container, ulong list, int depth, RowLook look)
    {
        if (depth > 8) return;
        // What a row is made of, or whether it can be selected, may be known only after it came.
        foreach (var view in container is { Kind: "section", SectionHasHeaderView: true } ? container.SafeChildren.Skip(1) : container.SafeChildren)
        {
            if (_store.Nodes.TryGetValue(view, out var n) && WantsPlainRow(n, container, look)) _plainRows.Add(view);
            else _plainRows.Remove(view);
        }
        if (container.SafeChildren.Any(h => _store.Nodes.TryGetValue(h, out var n) && (WantsListRow(n, container) || _plainRows.Contains(h)) != _listRows.ContainsKey(h)))
        {
            OnChildrenChanged(container.Handle, []);
            OnChildrenChanged(container.Handle, container.SafeChildren);
        }
        // A sheet or alert attached to a row wraps it: the row is its first child, the rest is what it presents.
        IEnumerable<ulong> rows = IsPresentationKind(container.Kind) ? container.SafeChildren.Take(1) : container.SafeChildren;
        if (container is { Kind: "section", SectionHasHeaderView: true }) rows = rows.Skip(1); // its header row insets it
        foreach (var childHandle in rows)
        {
            if (!_store.Nodes.TryGetValue(childHandle, out var child) ||
                !_elements.TryGetValue(childHandle, out var element)) continue;
            var isSelectable = _listRows.TryGetValue(childHandle, out var selectable);
            var own = RowLook.HasOwn(child.ListRowBackgroundHex ?? look.Background) ? BrushFrom(child.ListRowBackgroundHex ?? look.Background) : null;
            var isRow = isSelectable || !WrapsRows(child) && child.LazyRows is null;
            if (isRow) look.Rows++;
            else if (child.LazyRows is { } unbuilt) look.Rows += unbuilt.Count;
            var rest = isRow && look.Alternates && look.Rows % 2 == 0 ? AlternateBrush(OwnThemeOf(childHandle)) : null;
            if (child.ListRowIndex is not null && element is FrameworkElement dragged) SyncDragAndDrop(child, selectable ?? dragged);
            if (isSelectable)
            {
                // The view in it may have come as a row, before the menu around it was known to be one.
                if (child.SafeChildren.Any(_listRows.ContainsKey) && child.Kind is not "list")
                {
                    OnChildrenChanged(childHandle, []);
                    OnChildrenChanged(childHandle, child.SafeChildren);
                }
                var isPlain = _plainRows.Contains(childHandle);
                selectable!.IsPlain = isPlain;
                selectable.SetBackgrounds(own, rest);
                selectable.Margin = new Thickness(4, 1, 4, 1 + look.Below);
                SetMinHeight(selectable, look.MinHeight);
                selectable.List = list;
                selectable.Position = look.Rows;
                selectable.Chosen = (toggles, extends) => ChooseListRow(childHandle, list, toggles, extends);
                selectable.Opened = child is { Kind: "contextMenu", GestureKind: "tap" } ? () => _events.SendClick(childHandle) : null;
                selectable.AllChosen = () => ChooseAllListRows(list);
                selectable.WentOn = (down, focusOnly, extends) => GoToNextListRow(childHandle, list, down, focusOnly, extends);
                selectable.WentFar = (key, focusOnly, extends) => key is Windows.System.VirtualKey.Home or Windows.System.VirtualKey.End
                    ? GoToEndOfList(childHandle, list, key == Windows.System.VirtualKey.End, focusOnly, extends)
                    : GoToNextListPage(childHandle, list, key == Windows.System.VirtualKey.PageDown, focusOnly, extends);
                selectable.Show(child.ListRowIsSelected, !child.IsDisabled && !isPlain);
                var insets = child.ListRowInsets ?? (isPlain && child is { Kind: "toggle", ToggleStyle: not ("checkbox" or "button") } ? SwitchRowInsets : DefaultRowInsets);
                var margin = selectable.Margin;
                selectable.Padding = new Thickness(Math.Max(0, insets.Left - margin.Left), Math.Max(0, insets.Top - margin.Top),
                    Math.Max(0, insets.Right - margin.Right), Math.Max(0, insets.Bottom - 1));
                if (element is FrameworkElement view)
                {
                    view.HorizontalAlignment = child.Kind is "button" or "navigationLink" or "menu" && !child.FillMaxWidth ? HorizontalAlignment.Left : HorizontalAlignment.Stretch;
                    if (look.MinHeight is not null) view.VerticalAlignment = VerticalAlignment.Center;
                }
                if (ContentElementOf(childHandle, element) is FrameworkElement content && !ReferenceEquals(content, element) && !child.FillMaxWidth)
                    content.HorizontalAlignment = HorizontalAlignment.Left;
                continue;
            }
            if (WrapsRows(child))
            {
                var (background, spacing, around) = (look.Background, look.Spacing, look.Around);
                look.Background = child.ListRowBackgroundHex ?? background;
                if (child.Kind == "section")
                {
                    look.Spacing = child.ListRowSpacing ?? spacing;
                    SpaceSection((FrameworkElement)ContentElementOf(childHandle, element), look.SectionSpacing, look.Around, isFirst: look.Sections++ == 0);
                }
                look.Around = RowLook.SpacingOf(ContentElementOf(childHandle, element), around);
                StyleListRows(child, list, depth + 1, look);
                (look.Background, look.Spacing, look.Around) = (background, spacing, around);
                continue;
            }
            if (element is not FrameworkElement row) continue;
            // .buttonStyle(.bordered) or .borderedProminent asks for a push button: it stays one, at the leading edge.
            if (child.Kind is "button" or "navigationLink" && child.FluentButtonStyle is "DefaultButtonStyle" or "AccentButtonStyle")
            {
                row.HorizontalAlignment = child.FillMaxWidth ? HorizontalAlignment.Stretch : HorizontalAlignment.Left;
                InsetRow(row, child.ListRowInsets, look.Below);
                continue;
            }
            row.HorizontalAlignment = HorizontalAlignment.Stretch;
            // A wrapped row (background, badge) keeps its content leading, as rows do.
            var pressed = child.Kind is "navigationLink" or "button" ? PressedRow(childHandle, child, row) : null;
            if (pressed is null && ContentElementOf(childHandle, row) is FrameworkElement inner && !ReferenceEquals(inner, row) && !child.FillMaxWidth)
                inner.HorizontalAlignment = HorizontalAlignment.Left;
            // A switch is 40 high with the room its template keeps around it, which is inset enough.
            if (row is not Button && pressed is null) InsetRow(row, child.ListRowInsets ?? (child is { Kind: "toggle", ToggleStyle: not ("checkbox" or "button") } ? SwitchRowInsets : null), look.Below);
            if (pressed is { } button)
            {
                button.HorizontalContentAlignment = HorizontalAlignment.Left;
                button.Padding = new Thickness(12, 8, 12, 8);
                row.Margin = new Thickness(4, 1, 4, 1 + look.Below); // Fluent list items inset their fill from the edges
                SetMinHeight(button, look.MinHeight);
                button.BorderThickness = new Thickness(0);
                button.CornerRadius = new CornerRadius(4);
                button.Background = own ?? (child.IsSelected
                    ? ThemeBrush("SubtleFillColorSecondaryBrush", OwnThemeOf(childHandle))
                    : rest ?? new SolidColorBrush(Microsoft.UI.Colors.Transparent));
                button.HorizontalContentAlignment = HorizontalAlignment.Stretch;
                var chrome = RowChrome(button);
                chrome.Children[0].Visibility = child.IsSelected ? Visibility.Visible : Visibility.Collapsed;
                ((Border)chrome.Children[0]).Background = ThemeBrush("AccentFillColorDefaultBrush", OwnThemeOf(childHandle));
                if (chrome.Children.Count > 1 && chrome.Children[1] is FrameworkElement rowContent && !child.FillMaxWidth)
                    rowContent.HorizontalAlignment = HorizontalAlignment.Left;
                Microsoft.UI.Xaml.Automation.AutomationProperties.SetItemStatus(button, child.IsSelected ? "selected" : "");
            }
        }
    }
}
