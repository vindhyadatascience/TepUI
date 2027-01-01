using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Controls.Primitives;
using Microsoft.UI.Xaml.Documents;
using Microsoft.UI.Xaml.Media;
using Windows.Foundation;

namespace TepWinUI.Host;

/// <summary>
/// Where the lines of text in a view are, for rows whose views stand on one line of text
/// (<c>HStack(alignment: .firstTextBaseline)</c>, <c>Grid(alignment: .leadingFirstTextBaseline)</c>).
/// </summary>
internal static class TepTextLine
{
    /// <summary>
    /// How far below the top of a measured view, its margin included, its first or last line of text stands.
    /// As in SwiftUI a view without text stands on its lower edge.
    /// </summary>
    public static double In(UIElement view, bool last) => Find(view, last) ?? view.DesiredSize.Height;

    /// <summary>How far the views of a row reach above and below the line that they share.</summary>
    public static (double Above, double Below) Around(IEnumerable<UIElement> views, bool last)
    {
        var (above, below) = (0.0, 0.0);
        foreach (var view in views)
        {
            var line = In(view, last);
            (above, below) = (Math.Max(above, line), Math.Max(below, view.DesiredSize.Height - line));
        }
        return (above, below);
    }

    /// <summary>As <see cref="In"/>, but null for a view without text.</summary>
    internal static double? Find(UIElement view, bool last)
    {
        if (view.Visibility != Visibility.Visible) return null;
        var margin = (view as FrameworkElement)?.Margin ?? default;
        var height = view.DesiredSize.Height - margin.Top - margin.Bottom;
        double? line = view switch
        {
            TextBlock { Text.Length: 0, Inlines.Count: 0 } => null,
            TextBlock text => last ? Last(text.BaselineOffset, text.ContentStart, text.ContentEnd, height) : text.BaselineOffset,
            RichTextBlock text => last ? Last(text.BaselineOffset, text.ContentStart, text.ContentEnd, height) : text.BaselineOffset,
            // The middle of an icon is as high as that of a capital letter.
            FontIcon icon => height / 2 + 0.35 * icon.FontSize,
            TepShrinkHost { Children: [var text] } host => Find(text, last) * host.ShownScale,
            TepStackLayoutPanel stack => stack.LineOfText(last),
            TextBox { AcceptsReturn: false } or PasswordBox or ComboBox or ToggleSwitch => height / 2 + 0.35 * ((Control)view).FontSize,
            Viewbox or ScrollViewer or ListViewBase or ItemsRepeater or TextBox or RichEditBox => null,
            _ => InChildren(view, height, last),
        };
        return line + margin.Top;
    }

    /// <summary>The line in the views that a view holds: the highest first one, or the lowest last one.</summary>
    private static double? InChildren(UIElement view, double height, bool last)
    {
        var (top, bottom) = view switch
        {
            Border b => (b.BorderThickness.Top + b.Padding.Top, b.BorderThickness.Bottom + b.Padding.Bottom),
            ContentPresenter p => (p.BorderThickness.Top + p.Padding.Top, p.BorderThickness.Bottom + p.Padding.Bottom),
            _ => (0.0, 0.0),
        };
        double? found = null;
        for (var i = 0; i < VisualTreeHelper.GetChildrenCount(view); i++)
        {
            if (VisualTreeHelper.GetChild(view, i) is not UIElement child || Find(child, last) is not { } line) continue;
            var spare = Math.Max(0, height - top - bottom - child.DesiredSize.Height);
            // A control places its content, as a button does in its middle.
            var placing = view is ContentPresenter { VerticalContentAlignment: not VerticalAlignment.Stretch } presenter
                ? presenter.VerticalContentAlignment : (child as FrameworkElement)?.VerticalAlignment;
            var at = top + line + spare * (placing switch
            {
                VerticalAlignment.Top => 0,
                VerticalAlignment.Bottom => 1,
                VerticalAlignment.Stretch when child is TextBlock or RichTextBlock => 0,
                _ => 0.5,
            });
            found = found is not { } other ? at : last ? Math.Max(other, at) : Math.Min(other, at);
        }
        return found;
    }

    private static double Last(double first, TextPointer start, TextPointer end, double height)
    {
        var (from, to) = (start.GetCharacterRect(LogicalDirection.Forward), end.GetCharacterRect(LogicalDirection.Backward));
        // The end of a shortened text is past what it shows.
        var below = Math.Max(0, from.Bottom - first);
        return Math.Max(first, Math.Min(first + Math.Max(0, to.Top - from.Top), height - below));
    }
}

public sealed partial class TepStackLayoutPanel
{
    private bool? _standsOnLastLine;

    /// <summary>For an HStack whose views stand on one line of text: whether that is the last line of each, not the first. Else null.</summary>
    public bool? StandsOnLastLine
    {
        get => _standsOnLastLine;
        set { if (_standsOnLastLine != value) { _standsOnLastLine = value; InvalidateMeasure(); } }
    }

    /// <summary>A view that fills the height has all of it, and no part in where the line is.</summary>
    private (double Above, double Below) AroundLine(List<UIElement> children, bool last) => TepTextLine.Around(children.Where(c => !FillsCross(c)), last);

    /// <summary>Where the first or last line of text in the stack is, from its top; null without text.</summary>
    internal double? LineOfText(bool last)
    {
        var children = VisibleChildren();
        double? found = null;
        var position = 0.0;
        var around = !IsVertical && StandsOnLastLine is { } own ? AroundLine(children, own) : default;
        foreach (var child in children)
        {
            var height = IsVertical ? FixedLength(child) : child.DesiredSize.Height;
            if (TepTextLine.Find(child, last) is { } line)
            {
                var at = line + (IsVertical ? position
                    : StandsOnLastLine is { } lastLine ? around.Above - TepTextLine.In(child, lastLine)
                    : Math.Max(0, DesiredSize.Height - Margin.Top - Margin.Bottom - height) * CrossPosition);
                found = found is not { } other ? at : last ? Math.Max(other, at) : Math.Min(other, at);
            }
            position += height + _spacing;
        }
        return found;
    }
}

/// <summary>A SwiftUI <c>Grid</c>. WinUI's has no rows whose cells stand on one line of text.</summary>
internal sealed class TepSwiftUIGrid : Grid
{
    private Dictionary<int, bool> _lines = new();

    /// <summary>The rows whose cells stand on one line of text: whether that is the last line of each, not the first.</summary>
    public void SetLines(Dictionary<int, bool> lines)
    {
        if (lines.Count == _lines.Count && lines.All(l => _lines.TryGetValue(l.Key, out var last) && last == l.Value)) return;
        foreach (var row in _lines.Keys.Where(r => !lines.ContainsKey(r) && r < RowDefinitions.Count)) RowDefinitions[row].MinHeight = 0;
        _lines = lines;
        InvalidateMeasure();
    }

    private IEnumerable<UIElement> CellsOf(int row) => Children.Where(c => c is FrameworkElement { Visibility: Visibility.Visible } cell
        && GetRow(cell) == row && cell.VerticalAlignment != VerticalAlignment.Stretch);

    protected override Size MeasureOverride(Size available)
    {
        var size = base.MeasureOverride(available);
        var isHigher = false;
        foreach (var (row, last) in _lines)
        {
            if (row >= RowDefinitions.Count) continue;
            var (above, below) = TepTextLine.Around(CellsOf(row), last);
            if (Math.Abs(RowDefinitions[row].MinHeight - above - below) < 0.01) continue;
            RowDefinitions[row].MinHeight = above + below;
            isHigher = true;
        }
        return isHigher ? base.MeasureOverride(available) : size;
    }

    protected override Size ArrangeOverride(Size final)
    {
        var size = base.ArrangeOverride(final);
        foreach (var (row, last) in _lines)
        {
            var cells = CellsOf(row).ToList();
            var (above, _) = TepTextLine.Around(cells, last);
            foreach (var cell in cells)
            {
                var slot = LayoutInformation.GetLayoutSlot((FrameworkElement)cell);
                cell.Arrange(new Rect(slot.X, slot.Y + above - TepTextLine.In(cell, last), slot.Width, cell.DesiredSize.Height));
            }
        }
        return size;
    }
}
