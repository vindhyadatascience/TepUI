using System.Runtime.CompilerServices;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Documents;
using Microsoft.UI.Xaml.Media;
using TepWinUI.Core;
using Windows.UI.Text;

namespace TepWinUI.Host;

// Text whose parts differ in style, or that has links (strata-akh.23).
public sealed partial class TepWinUIRenderer
{
    private sealed record StyledText(ulong Handle, IReadOnlyList<TepWinUITextRun> Runs, double FontSize, ElementTheme Theme);

    private readonly ConditionalWeakTable<FrameworkElement, StyledText> _styledTexts = new();

    /// <summary>Shows the node's text, in parts when it has them. Called once the block has its own font.</summary>
    private void ApplyText(TextBlock block, TepWinUIWidgetNode node)
    {
        var styled = _styledTexts.TryGetValue(block, out var shown);
        if (node.TextRuns is not { Count: > 0 } runs)
        {
            if (styled)
            {
                _styledTexts.Remove(block);
                block.TextHighlighters.Clear();
                block.Inlines.Clear();
            }
            // One that is shortened at its start or in its middle shows less than this, and keeps that.
            if ((block.Parent as TepShrinkHost)?.Shows(node.Text) != true || !WantsShortening(node, block)) block.Text = node.Text ?? string.Empty;
            return;
        }

        ShowRuns(block, node, runs, block.FontSize, block.Foreground, block.TextHighlighters, () => block.Inlines);
    }

    /// <summary>
    /// A text with images or raised parts among its words. A TextBlock takes no elements in its lines, but this does.
    /// The same settings as for a TextBlock, which are other properties here.
    /// </summary>
    private void ApplyPicturedText(RichTextBlock block, TepWinUIWidgetNode node)
    {
        block.IsTextSelectionEnabled = node.IsTextSelectable;
        if (node.IsTextSelectable) TepTripleClick.Follow(block);
        SetOptional(block, RichTextBlock.FontSizeProperty, node.FontSize);
        SetOptional(block, RichTextBlock.IsTextScaleFactorEnabledProperty, node.IsFontSizeFixed ? false : null);
        SetOptional(block, RichTextBlock.FontFamilyProperty, node.FluentFontFamily is string family ? TepFonts.Family(family) : null);
        SetOptional(block, RichTextBlock.FontStretchProperty, node.FluentFontStretch is string stretch ? TepFonts.Stretch(stretch) : null);
        SetOptional(block, Typography.CapitalsProperty, node.SmallCaps is string caps ? TepFonts.Capitals(caps) : null);
        SetOptional(block, Typography.NumeralAlignmentProperty, node.IsMonospacedDigit ? FontNumeralAlignment.Tabular : null);
        SetOptional(block, RichTextBlock.FontWeightProperty, node.FluentFontWeight is string weight ? ParseFontWeight(weight) : null);
        block.FontStyle = node.IsItalic ? FontStyle.Italic : FontStyle.Normal;
        block.TextWrapping = node.FixedSizeHorizontal ? TextWrapping.NoWrap : TextWrapping.Wrap;
        block.TextTrimming = node.FixedSizeHorizontal ? TextTrimming.None : TextTrimming.CharacterEllipsis;
        SetOptional(block, RichTextBlock.MaxLinesProperty, node.LineLimit);
        // Lines are at least this high, and higher with a tall image in them.
        SetOptional(block, RichTextBlock.LineHeightProperty, TepFonts.LineHeight(block.FontSize, node.FluentFontFamily, node.LineSpacing));
        block.CharacterSpacing = node.Tracking is double tracking && block.FontSize > 0 ? (int)Math.Round(tracking / block.FontSize * 1000) : 0;
        SetOptional(block, RichTextBlock.TextAlignmentProperty, AlignmentOfLines(node));
        SetOptional(block, RichTextBlock.ForegroundProperty, BrushFrom(node.ForegroundHex));
        ShowRuns(block, node, node.TextRuns!, block.FontSize, block.Foreground, block.TextHighlighters, () =>
        {
            var paragraph = new Paragraph();
            block.Blocks.Clear();
            block.Blocks.Add(paragraph);
            return paragraph.Inlines;
        });
    }

    /// <summary>An image on the line, in its own size. Null if there is none by that name.</summary>
    private static InlineUIContainer? PictureIn(TepWinUITextRun run)
    {
        if (!run.IsPicture || ImageLocation(run.ImageName!) is not { } location) return null;
        var image = new Image { Source = ImageSourceFor(new Uri(location)), Stretch = Stretch.None, FlowDirection = FlowDirection.LeftToRight };
        if (run is { ImageWidth: double width, ImageHeight: double height })
            (image.Width, image.Height, image.Stretch) = (width, height, Stretch.Fill);
        Microsoft.UI.Xaml.Automation.AutomationProperties.SetAccessibilityView(image, Microsoft.UI.Xaml.Automation.Peers.AccessibilityView.Raw);
        return new InlineUIContainer { Child = image };
    }

    /// <summary>
    /// Whether the text needs the other kind of element, as it got its first image or lost its last, or an image because
    /// it got caps, tiles or sharp pixels.
    /// </summary>
    private static bool IsOfOtherKind(TepWinUIWidgetNode node, UIElement element) =>
        node.Kind == "text" && (element is RichTextBlock && !node.HasElementsInText || element is TextBlock && node.HasElementsInText) ||
        node.Kind == "image" && (element is Image && IsDrawnPicture(node) || element is TepDrawnPicture && !IsDrawnPicture(node) ||
            element is FontIcon or Viewbox && element is Viewbox != node.ImageResizable);

    private void ReplaceElement(TepWinUIWidgetNode node)
    {
        OnNodeDestroyed(node.Handle);
        OnNodeCreated(node);
        if (_store.RootHandle == node.Handle) OnRootChanged(node.Handle);
        else if (_store.Nodes.Values.FirstOrDefault(n => n.SafeChildren.Contains(node.Handle)) is { } parent)
            OnChildrenChanged(parent.Handle, parent.SafeChildren);
    }

    private void ShowRuns(
        FrameworkElement block, TepWinUIWidgetNode node, IReadOnlyList<TepWinUITextRun> runs, double fontSize, Brush usual,
        IList<TextHighlighter> highlighters, Func<InlineCollection> emptied)
    {
        // What stands for symbols and images means nothing when read out.
        if (string.IsNullOrEmpty(node.AutomationName) && runs.Any(run => run.IsStandIn) || node.HasRaisedParts)
            SetOptional(block, Microsoft.UI.Xaml.Automation.AutomationProperties.NameProperty, node.SpokenText);

        // Parts made anew would take the keyboard focus off a link and drop the selection.
        if (_styledTexts.TryGetValue(block, out var shown) && shown.Handle == node.Handle && shown.FontSize == fontSize &&
            shown.Theme == _appliedTheme && shown.Runs.SequenceEqual(runs)) return;
        _styledTexts.AddOrUpdate(block, new StyledText(node.Handle, runs, fontSize, _appliedTheme));

        highlighters.Clear();
        var inlines = emptied();
        inlines.Clear();
        var start = 0;
        var painted = new List<(Run Part, string Paint, string Stops, TextHighlighter? Highlighter)>();
        foreach (var run in runs)
        {
            if (block is RichTextBlock && PictureIn(run) is { } picture)
            {
                inlines.Add(picture); // no character for the highlighters
                continue;
            }
            if (block is RichTextBlock && run.BaselineOffset != 0)
            {
                foreach (var raised in RaisedParts(run, node.Handle, fontSize, usual)) inlines.Add(raised);
                continue;
            }
            var part = StyledRun(run, fontSize);
            inlines.Add(run.Link is { } address ? LinkTo(address, part, node.Handle) : part);
            TextHighlighter? marked = null;
            if (BrushFrom(run.BackgroundHex) is { } background && part.Text.Length > 0)
            {
                var highlighter = new TextHighlighter { Background = background };
                // A highlighter draws its text in the system's highlight color unless given one.
                highlighter.Foreground = BrushFrom(run.ForegroundHex) ?? usual;
                highlighter.Ranges.Add(new TextRange { StartIndex = start, Length = part.Text.Length });
                highlighters.Add(marked = highlighter);
            }
            if (run is { Paint: { } paint, PaintStops: { } stops, IsSymbol: false }) painted.Add((part, paint, stops, marked));
            start += part.Text.Length;
        }
        TepPaintedText.Show(block, painted);
    }

    private Hyperlink LinkTo(string address, Run part, ulong handle)
    {
        // The view decides what a press does (openURL), so there is no NavigateUri.
        var link = new Hyperlink { UnderlineStyle = UnderlineStyle.Single };
        link.Click += (_, _) => _events.SendTextChanged(handle, address);
        link.Inlines.Add(part);
        return link;
    }

    /// <summary>
    /// A part above or below the line: WinUI has all characters of a line on it, but an element stands where its margin
    /// says. Each word is one, so that lines break between them. They can't be selected, and a gradient is its first color.
    /// </summary>
    private IEnumerable<Inline> RaisedParts(TepWinUITextRun run, ulong handle, double fontSize, Brush usual)
    {
        var words = run.Link is null ? System.Text.RegularExpressions.Regex.Split(run.Text, @"(\s+)") : [run.Text];
        foreach (var word in words.Where(word => word.Length > 0))
        {
            var part = StyledRun(run with { Text = word }, fontSize);
            if (string.IsNullOrWhiteSpace(word))
            {
                yield return part;
                continue;
            }
            var block = new TextBlock { FontSize = fontSize, Foreground = usual };
            block.Inlines.Add(run.Link is { } address ? LinkTo(address, part, handle) : part);
            if (BrushFrom(run.BackgroundHex) is { } background)
            {
                var highlighter = new TextHighlighter { Background = background, Foreground = part.Foreground };
                highlighter.Ranges.Add(new TextRange { StartIndex = 0, Length = word.Length });
                block.TextHighlighters.Add(highlighter);
            }
            Microsoft.UI.Xaml.Automation.AutomationProperties.SetAccessibilityView(block, run.Link is null
                ? Microsoft.UI.Xaml.Automation.Peers.AccessibilityView.Raw : Microsoft.UI.Xaml.Automation.Peers.AccessibilityView.Content);
            block.Measure(new Windows.Foundation.Size(double.PositiveInfinity, double.PositiveInfinity));
            // An element stands on the line with its lower edge, but a TextBlock with its own line, whatever its margin is.
            var below = run.BaselineOffset - (block.DesiredSize.Height - block.BaselineOffset);
            yield return new InlineUIContainer { Child = new Border { Child = block, Margin = new Thickness(0, 0, 0, below) } };
        }
    }

    private static Run StyledRun(TepWinUITextRun run, double blockFontSize)
    {
        var part = new Run { Text = run.Text };
        if (run.FontSize is double size)
        {
            part.FontSize = size;
            part.IsTextScaleFactorEnabled = !run.IsFontSizeFixed;
        }
        if (run.FluentFontWeight is { } weight) part.FontWeight = ParseFontWeight(weight);
        if (run.IsItalic is bool italic) part.FontStyle = italic ? FontStyle.Italic : FontStyle.Normal;
        if (run.IsMonospaced) part.FontFamily = new FontFamily("Cascadia Mono");
        if (run.FluentFontFamily is { } family) part.FontFamily = TepFonts.Family(family);
        if (run.FluentFontStretch is { } stretch) part.FontStretch = TepFonts.Stretch(stretch);
        if (run.Language is { } language) part.Language = language;
        if (run.SmallCaps is { } caps) Typography.SetCapitals(part, TepFonts.Capitals(caps));
        if (run.IsSymbol)
        {
            // An inline element isn't possible in a TextBlock, but a symbol is a character of an icon font.
            (part.FontFamily, part.Text) = SymbolGlyph(run.FluentIcon, run.FluentGlyph);
            // At the size of the text: an icon stands on the baseline, so a larger one sits too high.
            // The fonts have one weight; another one would be drawn by smearing it.
            part.FontWeight = Microsoft.UI.Text.FontWeights.Normal;
            part.FontStyle = FontStyle.Normal;
        }
        if (BrushFrom(run.ForegroundHex) is { } foreground) part.Foreground = foreground;
        var lines = TextDecorations.None;
        if (run.IsUnderlined) lines |= TextDecorations.Underline;
        if (run.IsStruckThrough) lines |= TextDecorations.Strikethrough;
        if (lines != TextDecorations.None) part.TextDecorations = lines;
        // WinUI counts letter spacing in thousandths of the font size.
        var fontSize = run.FontSize ?? blockFontSize;
        if (run.Tracking is double tracking && fontSize > 0) part.CharacterSpacing = (int)Math.Round(tracking / fontSize * 1000);
        return part;
    }
}
