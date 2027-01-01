using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Windows.Foundation;

namespace TepWinUI.Host;

/// <summary>
/// One line of text that gets smaller to fit (<c>.minimumScaleFactor</c>). It asks for its whole
/// width, so it grows back. Past the smallest scale the text ends in an ellipsis. A Viewbox has no such limit.
/// Also one line that is shortened at its start or in its middle (<c>.truncationMode</c>): WinUI only shortens the end.
/// </summary>
internal sealed class TepShrinkHost : Panel
{
    private readonly ScaleTransform _scale = new();
    private double _minimum = 1;

    public TepShrinkHost(UIElement text)
    {
        Children.Add(text);
        RenderTransform = _scale; // the text's own is for .scaleEffect and the like
    }

    /// <summary>How much smaller the text is now.</summary>
    public double ShownScale => _scale.ScaleX;

    public double Minimum
    {
        get => _minimum;
        set
        {
            if (_minimum == value) return;
            _minimum = value;
            InvalidateMeasure();
        }
    }

    private string? _whole;
    private bool _fromStart;

    /// <summary>A text to shorten at its start or in its middle where it is too long; null to leave the text alone.</summary>
    public void Shorten(string? whole, bool fromStart)
    {
        if (_whole == whole && _fromStart == fromStart) return;
        (_whole, _fromStart) = (whole, fromStart);
        InvalidateMeasure();
    }

    /// <summary>Whether what the text shows comes from <paramref name="whole"/>, shortened or not.</summary>
    public bool Shows(string? whole) => _whole is not null && _whole == whole;

    /// <summary>As many whole characters as fit beside an ellipsis.</summary>
    private void Shorten(TextBlock text, string whole, double width)
    {
        var starts = System.Globalization.StringInfo.ParseCombiningCharacters(whole);
        int At(int character) => character < starts.Length ? starts[character] : whole.Length;
        string With(int kept)
        {
            var before = _fromStart ? 0 : (kept + 1) / 2;
            return whole[..At(before)].TrimEnd() + "\u2026" + whole[At(starts.Length - (kept - before))..].TrimStart();
        }
        var (fits, tooMany) = (0, starts.Length);
        while (tooMany - fits > 1)
        {
            var kept = (fits + tooMany) / 2;
            text.Text = With(kept);
            text.Measure(new Size(double.PositiveInfinity, double.PositiveInfinity));
            if (text.DesiredSize.Width <= width) fits = kept; else tooMany = kept;
        }
        text.Text = With(fits);
    }

    protected override Size MeasureOverride(Size available)
    {
        if (Children is not [var text]) return default;
        if (_whole is not null && text is TextBlock all && all.Text != _whole) all.Text = _whole;
        text.Measure(new Size(double.PositiveInfinity, double.PositiveInfinity));
        var whole = text.DesiredSize;
        // The height counts too: a frame may be lower than the line.
        var scale = Math.Min(1, Math.Min(Ratio(available.Width, whole.Width), Ratio(available.Height, whole.Height)));
        if (scale < _minimum)
        {
            scale = _minimum;
            if (_whole is { } whole && text is TextBlock line && whole.Length > 0 && whole.IndexOfAny(['\n', '\r']) < 0 && text.DesiredSize.Width > available.Width / scale)
                Shorten(line, whole, available.Width / scale);
            text.Measure(new Size(available.Width / scale, double.PositiveInfinity));
        }
        _scale.ScaleX = _scale.ScaleY = scale;
        return new Size(Math.Min(text.DesiredSize.Width * scale, available.Width), text.DesiredSize.Height * scale);
    }

    private static double Ratio(double available, double wanted) => wanted > 0 ? available / wanted : 1;

    protected override Size ArrangeOverride(Size final)
    {
        if (Children is [var text]) text.Arrange(new Rect(0, 0, final.Width / _scale.ScaleX, final.Height / _scale.ScaleY));
        return final;
    }
}
