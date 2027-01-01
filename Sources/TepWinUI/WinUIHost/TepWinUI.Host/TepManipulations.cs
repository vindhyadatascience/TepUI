using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using Windows.Foundation;

namespace TepWinUI.Host;

/// <summary>
/// Views that hear drags and pinches, one around the other. WinUI follows the movement for the innermost of them only,
/// in the ways that one asks for, and tells those around it of the same movement. So it asks for theirs too.
/// </summary>
internal static class TepManipulations
{
    private const ManipulationModes Ways = ManipulationModes.TranslateX | ManipulationModes.TranslateY | ManipulationModes.Scale | ManipulationModes.Rotate;

    private static readonly DependencyProperty Own =
        DependencyProperty.RegisterAttached("OwnManipulations", typeof(object), typeof(TepManipulations), new PropertyMetadata(null));

    /// <summary>Sets what <paramref name="host"/> itself hears.</summary>
    public static void Hear(FrameworkElement host, ManipulationModes own)
    {
        if (host.GetValue(Own) is null) host.Loaded += (_, _) => Join(host);
        else if (host.GetValue(Own) is int before && before == (int)own) return;
        host.SetValue(Own, (int)own);
        Join(host);
    }

    private static void Join(FrameworkElement host)
    {
        var modes = (ManipulationModes)(int)host.GetValue(Own);
        // Without a movement of its own it leaves all of it to the views around it.
        if ((modes & Ways) != 0)
            for (var view = VisualTreeHelper.GetParent(host); view is not null and not ScrollViewer; view = VisualTreeHelper.GetParent(view))
                if (view.GetValue(Own) is int around) modes |= (ManipulationModes)around & Ways;
        if (host.ManipulationMode != modes) host.ManipulationMode = modes;
    }

    /// <summary>Where a movement began, in <paramref name="host"/>: it is told from the view that WinUI follows it for.</summary>
    public static Point Start(FrameworkElement host, ManipulationStartedRoutedEventArgs e) =>
        e.Container is { } from && !ReferenceEquals(from, host) ? from.TransformToVisual(host).TransformPoint(e.Position) : e.Position;
}
