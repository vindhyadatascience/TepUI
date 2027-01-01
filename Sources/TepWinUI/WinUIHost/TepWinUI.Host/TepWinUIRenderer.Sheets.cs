using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using TepWinUI.Core;

namespace TepWinUI.Host;

/// <summary>
/// The body of a <c>.sheet</c>'s dialog: the presented views, and below them a footer with the
/// buttons of their toolbars that confirm or cancel, trailing and with Cancel last, as Windows
/// dialogs have them. The sheet has the ideal size its content asks for, within the window; a
/// <c>.fullScreenCover</c> has the window's, below the title bar, which still moves the window.
/// </summary>
public sealed partial class TepWinUIRenderer
{
    /// <summary>Space kept between a sheet and each edge of the window.</summary>
    private const double SheetWindowMargin = 32;
    /// <summary>The widest a sheet gets when its content asks for no width.</summary>
    private const double SheetNaturalMaxWidth = 640;
    /// <summary>The narrowest, then: two buttons and a field that shows what is typed.</summary>
    private const double SheetNaturalMinWidth = 440;

    private sealed class SheetParts
    {
        public readonly Grid Body = new();
        public readonly SheetContent Content = new();
        public readonly Border FooterBand;
        public readonly StackPanel Footer = new()
        {
            Orientation = Orientation.Horizontal,
            Spacing = 8,
            HorizontalAlignment = HorizontalAlignment.Right,
        };

        public SheetParts()
        {
            Body.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) });
            Body.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });
            FooterBand = ThemedBorder("SolidBackgroundFillColorBaseBrush", "CardStrokeColorDefaultBrush");
            FooterBand.Child = Footer;
            FooterBand.Padding = new Thickness(16); // level with the title and a page's own padding
            FooterBand.BorderThickness = new Thickness(0, 1, 0, 0);
            FooterBand.Visibility = Visibility.Collapsed;
            Grid.SetRow(FooterBand, 1);
            Body.Children.Add(Content);
            Body.Children.Add(FooterBand);
        }

        /// <summary>Lets go of the Tep elements, for their next parent.</summary>
        public void Clear()
        {
            Content.Children.Clear();
            Footer.Children.Clear();
        }
    }

    /// <summary>
    /// The presented views. A page's scrolling part takes all the height it is offered, as it
    /// should in a window; in a sheet that asks for no height it gets only what it needs.
    /// </summary>
    private sealed class SheetContent : Grid
    {
        private bool _fits;

        public bool FitsContent
        {
            get => _fits;
            set
            {
                if (_fits == value) return;
                _fits = value;
                InvalidateMeasure();
            }
        }

        protected override Windows.Foundation.Size MeasureOverride(Windows.Foundation.Size available)
        {
            if (_fits && !double.IsInfinity(available.Height))
            {
                var ideal = base.MeasureOverride(new Windows.Foundation.Size(available.Width, double.PositiveInfinity));
                available.Height = Math.Min(available.Height, ideal.Height);
            }
            return base.MeasureOverride(available);
        }
    }

    /// <summary>Before the dialog's template applies: no limits or padding but the sheet's own.</summary>
    private static void PrepareSheetDialog(ContentDialog dialog)
    {
        dialog.Resources["ContentDialogMaxWidth"] = 10_000.0;
        dialog.Resources["ContentDialogMaxHeight"] = 10_000.0;
        dialog.Resources["ContentDialogMinHeight"] = 0.0;
        dialog.Resources["ContentDialogPadding"] = new Thickness(0);
    }

    /// <summary><c>.presentationBackground</c> and <c>.presentationCornerRadius</c>. What covers the window keeps its corners.</summary>
    private void StyleSheet(TepWinUIWidgetNode node, SheetParts sheet, ContentDialog dialog)
    {
        var roots = node.SafeChildren.Skip(1).ToList();
        string? First(Func<TepWinUIWidgetNode, string?> says) => roots.Select(r => FirstInPresentation(r, says, 0)).FirstOrDefault(s => s is not null);
        var background = BrushFrom(First(n => n.SheetBackgroundHex));
        // The dialog's own layer over its background. Read when the dialog first shows, so a color that comes later is in Body.
        if (background is not null && dialog.Content is null) dialog.Resources["ContentDialogTopOverlay"] = new Microsoft.UI.Xaml.Media.SolidColorBrush(Microsoft.UI.Colors.Transparent);
        else if (!dialog.Resources.ContainsKey("ContentDialogTopOverlay")) sheet.Body.Background = background;
        SetOptional(dialog, Control.BackgroundProperty, background);
        if (node.CoversWindow) return;
        var radius = First(n => n.SheetCornerRadius?.ToString(System.Globalization.CultureInfo.InvariantCulture));
        SetOptional(dialog, Control.CornerRadiusProperty,
            radius is null ? null : new CornerRadius(Math.Max(0, double.Parse(radius, System.Globalization.CultureInfo.InvariantCulture))));
    }

    /// <summary>Like <see cref="FirstInPage"/>, but also from the pages of a stack in the sheet.</summary>
    private string? FirstInPresentation(ulong handle, Func<TepWinUIWidgetNode, string?> says, int depth)
    {
        if (depth > 64 || !_store.Nodes.TryGetValue(handle, out var node)) return null;
        if (says(node) is { } said) return said;
        if (node.Kind is "list" or "table" or "menu") return null;
        foreach (var child in IsPresentationKind(node.Kind) ? node.SafeChildren.Take(1) : node.SafeChildren)
        {
            if (FirstInPresentation(child, says, depth + 1) is { } found) return found;
        }
        return null;
    }

    /// <summary>
    /// Runs after every batch while the sheet is open, so it changes only what differs: a view
    /// taken out and put back would lose the keyboard focus in the middle of a word.
    /// </summary>
    private void FillSheet(TepWinUIWidgetNode node, PresentationState state, ContentDialog dialog)
    {
        if (state.Sheet is not { } sheet)
        {
            state.Sheet = sheet = new SheetParts();
            // Its buttons have their full height only once their template applies.
            sheet.FooterBand.SizeChanged += (_, e) =>
            {
                if (e.NewSize.Height != e.PreviousSize.Height) SyncPresentations();
            };
        }
        SyncPanelChildren(sheet.Content, state.Content);
        StyleSheet(node, sheet, dialog);

        var roots = node.SafeChildren.Skip(1).ToList();
        var actions = new List<(TepWinUIWidgetNode Item, UIElement Element)>();
        foreach (var root in roots) CollectSheetActions(root, actions, 0);
        var ordered = actions.OrderBy(a => a.Item.ToolbarPlacement == "cancellationAction" ? 1 : 0).ToList();
        SyncPanelChildren(sheet.Footer, ordered.Select(a => a.Element).ToList());
        foreach (var (item, element) in ordered) StyleSheetAction(item, element);
        sheet.FooterBand.Visibility = ordered.Count > 0 ? Visibility.Visible : Visibility.Collapsed;

        if (roots.Count > 0) ClearSheetEdge(roots[0]);
        if (node.CoversWindow) CoverWindow(sheet, roots, dialog.XamlRoot);
        else SizeSheet(sheet, roots, dialog.XamlRoot);
        if (!ReferenceEquals(dialog.Content, sheet.Body)) dialog.Content = sheet.Body;
    }

    /// <summary>The toolbar items that end the sheet, from the toolbars of the page it shows.</summary>
    private void CollectSheetActions(ulong handle, List<(TepWinUIWidgetNode, UIElement)> found, int depth)
    {
        if (depth > 256 || !_store.Nodes.TryGetValue(handle, out var node)) return;
        if (node.Kind is "list" or "table" or "menu" or "tabView") return;
        var children = IsPresentationKind(node.Kind) ? node.SafeChildren.Take(1) : node.SafeChildren;
        foreach (var child in children)
        {
            if (node.Kind == "toolbar" && _store.Nodes.TryGetValue(child, out var item) && item.ToolbarPlacement is { } placement)
            {
                if (placement is "confirmationAction" or "cancellationAction" or "destructiveAction" &&
                    _elements.TryGetValue(child, out var element))
                {
                    found.Add((item, element));
                }
                continue;
            }
            CollectSheetActions(child, found, depth + 1);
        }
        if (node.Kind == "toolbar" && _elements.TryGetValue(handle, out var host) &&
            ContentElementOf(handle, host) is Grid toolbar)
        {
            // Not DetachFromParent: a toolbar not yet on screen is not reported as their parent.
            foreach (var slot in ((Grid)toolbar.Children[0]).Children.Cast<StackPanel>())
            {
                foreach (var (_, element) in found) slot.Children.Remove(element);
            }
            HideEmptyToolbarBar(toolbar);
        }
    }

    /// <summary>A button as wide as a dialog's own; the one that confirms is the accent one.</summary>
    private void StyleSheetAction(TepWinUIWidgetNode item, UIElement element)
    {
        var node = item;
        while (node.Kind != "button" && node.SafeChildren.Count == 1 && _store.Nodes.TryGetValue(node.SafeChildren[0], out var only))
        {
            node = only;
        }
        if (node.Kind != "button" || !_elements.TryGetValue(node.Handle, out var outer) ||
            ContentElementOf(node.Handle, outer) is not Button button) return;
        button.MinWidth = 120;
        if (item.ToolbarPlacement == "confirmationAction" && node.ButtonRole != "destructive" &&
            Application.Current.Resources.TryGetValue("AccentButtonStyle", out var accent) && !ReferenceEquals(button.Style, accent))
        {
            button.Style = accent as Style;
        }
    }

    /// <summary>
    /// The sheet's title, or a toolbar with nothing above it, is clear of the dialog's edge: in a
    /// window, a bar or title above gives them their space. Follows what the sheet draws first.
    /// </summary>
    private void ClearSheetEdge(ulong handle)
    {
        var atTop = true;
        for (var depth = 0; depth < 64 && _store.Nodes.TryGetValue(handle, out var node); depth++)
        {
            if (node.Kind == "navigationStack" && _navigationHeaders.TryGetValue(handle, out var header))
            {
                SetHeaderRoom(header, 16);
                if (header.Row.Visibility == Visibility.Visible) atTop = false;
            }
            else if (node.Kind == "toolbar" && ToolbarHostOf(handle) is { } toolbar)
            {
                var bar = (Grid)toolbar.Children[0];
                bar.Margin = new Thickness(16, atTop && node.Padding is not { Top: > 0 } ? 16 : 0, 16, 8);
                if (bar.Visibility == Visibility.Visible) atTop = false;
            }
            if (node.Padding is { Top: > 0 }) atTop = false;
            var drawn = node.SafeChildren.Where(c => _store.Nodes.TryGetValue(c, out var n) && n.ToolbarPlacement is null &&
                !(n.Kind == "group" && n.SafeChildren.Count == 0)).ToList();
            if (drawn.Count == 0) return;
            switch (node.Kind)
            {
                case "zStack":
                    handle = node.StackSizedBy == "last" ? drawn[^1] : drawn[0]; // an overlay or background: the view itself
                    break;
                case "group" or "navigationStack" or "toolbar" or "vStack":
                case var kind when IsPresentationKind(kind):
                    handle = drawn[0];
                    break;
                default:
                    return;
            }
        }
    }

    private void CoverWindow(SheetParts sheet, IReadOnlyList<ulong> roots, XamlRoot root)
    {
        sheet.Body.Width = root.Size.Width;
        sheet.Body.Height = root.Size.Height;
        sheet.Body.Padding = new Thickness(0, TepWinUIWindow.TitleBarHeight, 0, 0);
        foreach (var view in roots) CenterInWindow(view);
        if (roots.Count == 1) LimitSheetMinimum(roots[0], root.Size.Width, root.Size.Height - TepWinUIWindow.TitleBarHeight - FooterHeight(sheet, root.Size.Width));
    }

    private static double FooterHeight(SheetParts sheet, double width)
    {
        if (sheet.FooterBand.Visibility != Visibility.Visible) return 0;
        if (sheet.FooterBand.ActualHeight == 0)
        {
            sheet.FooterBand.Measure(new Windows.Foundation.Size(width, double.PositiveInfinity));
        }
        return Math.Max(sheet.FooterBand.ActualHeight, sheet.FooterBand.DesiredSize.Height);
    }

    private void SizeSheet(SheetParts sheet, IReadOnlyList<ulong> roots, XamlRoot root)
    {
        var maxWidth = Math.Max(200, root.Size.Width - 2 * SheetWindowMargin);
        var maxHeight = Math.Max(160, root.Size.Height - 2 * SheetWindowMargin);
        var (width, height, minWidth) = roots.Count == 1 ? SheetFrame(roots[0]) : default;
        // .presentationDetents([.height(240)]), which is the height of the whole sheet.
        var whole = roots.Select(r => FirstInPresentation(r, n => n.SheetHeight?.ToString(System.Globalization.CultureInfo.InvariantCulture), 0))
            .FirstOrDefault(s => s is not null) is { } asked ? double.Parse(asked, System.Globalization.CultureInfo.InvariantCulture) : (double?)null;
        // .presentationSizing: also of the whole sheet. What it leaves open is as large as the content.
        var sizing = roots.Select(r => FirstInPresentation(r, n => n.SheetSize, 0)).FirstOrDefault(s => s is not null)?.Split(',')
            .Select(s => double.TryParse(s, System.Globalization.CultureInfo.InvariantCulture, out var points) ? points : (double?)null).ToArray();
        var wholeWidth = sizing?[0];
        whole ??= sizing?[1];

        var isNatural = sizing is null && width is null;
        sheet.Body.MaxWidth = isNatural ? Math.Min(maxWidth, Math.Max(SheetNaturalMaxWidth, minWidth ?? 0)) : maxWidth;
        sheet.Body.MinWidth = isNatural ? Math.Min(maxWidth, SheetNaturalMinWidth) : 0;
        sheet.Body.MaxHeight = maxHeight;
        // Not a list's height: it would make every row, however many.
        sheet.Content.FitsContent = height is null && whole is null && !roots.Any(r => HoldsList(r, 0));
        // A scroller already at the height it was given doesn't say that its content grew.
        if (sheet.Content.FitsContent) sheet.Content.InvalidateMeasure();
        sheet.Body.Width = (wholeWidth ?? width) is double w ? Math.Min(w, maxWidth) : double.NaN;
        // The height asked for is the content's: its footer comes on top.
        var footer = FooterHeight(sheet, maxWidth);
        sheet.Body.Height = (whole ?? height + footer) is double h ? Math.Clamp(h, 0, maxHeight) : double.NaN;
        // In a size that isn't its own, it is in the middle unless it takes all of it.
        if ((whole ?? wholeWidth) is not null && roots.Count == 1) CenterInWindow(roots[0]);
        if (roots.Count == 1) LimitSheetMinimum(roots[0], Math.Min(wholeWidth ?? maxWidth, maxWidth), Math.Min(whole ?? maxHeight, maxHeight) - footer);
    }

    /// <summary>
    /// A sheet can't be larger than the window, so the least its content wants gives way to that:
    /// its end would be under the footer. Read from the node, so it returns when the window grows.
    /// </summary>
    private void LimitSheetMinimum(ulong root, double width, double height)
    {
        foreach (var node in SheetFrames(root))
        {
            if ((node.MinWidth is > 0 || node.MinHeight is > 0) && _elements.TryGetValue(node.Handle, out var element) && element is FrameworkElement view)
            {
                var around = PaddingAroundFrame(node);
                if (node.MinWidth is double w) view.MinWidth = Math.Clamp(width - view.Margin.Left - view.Margin.Right, 0, Math.Max(w + around.Width, 0));
                if (node.MinHeight is double h) view.MinHeight = Math.Clamp(height - view.Margin.Top - view.Margin.Bottom, 0, Math.Max(h + around.Height, 0));
            }
            if (node.Kind == "navigationStack" && _navigationHeaders.TryGetValue(node.Handle, out var header) && header.Row.Visibility == Visibility.Visible)
            {
                if (header.Row.DesiredSize.Height == 0) header.Row.Measure(new Windows.Foundation.Size(width, double.PositiveInfinity));
                height -= header.Row.DesiredSize.Height;
            }
        }
    }

    private bool HoldsList(ulong handle, int depth) =>
        depth < 256 && _store.Nodes.TryGetValue(handle, out var node) &&
        (node.Kind is "list" or "table" ||
         (IsPresentationKind(node.Kind) ? node.SafeChildren.Take(1) : node.SafeChildren).Any(c => HoldsList(c, depth + 1)));

    /// <summary>
    /// The size the sheet's content asks for: its outermost ideal or fixed frame.
    /// </summary>
    private (double? Width, double? Height, double? MinWidth) SheetFrame(ulong handle)
    {
        double? width = null, height = null, minWidth = null;
        foreach (var node in SheetFrames(handle))
        {
            width ??= node.IdealWidth ?? node.Width;
            height ??= node.IdealHeight ?? node.Height;
            minWidth ??= node.MinWidth;
        }
        return (width, height, minWidth);
    }

    /// <summary>The views that are as large as the sheet's content, from the outermost in.</summary>
    private IEnumerable<TepWinUIWidgetNode> SheetFrames(ulong handle)
    {
        for (var depth = 0; depth < 64 && _store.Nodes.TryGetValue(handle, out var node); depth++)
        {
            yield return node;
            var inner = node.Kind switch
            {
                "group" or "navigationStack" or "toolbar" => node.SafeChildren
                    .Where(c => _store.Nodes.TryGetValue(c, out var n) && n.ToolbarPlacement is null).ToList(),
                _ when IsPresentationKind(node.Kind) => node.SafeChildren.Take(1).ToList(),
                _ => new List<ulong>(),
            };
            if (inner.Count != 1) break;
            handle = inner[0];
        }
    }
}
