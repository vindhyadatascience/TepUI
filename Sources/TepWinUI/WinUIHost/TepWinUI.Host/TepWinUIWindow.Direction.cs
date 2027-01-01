using System.Runtime.InteropServices;
using Microsoft.UI.Xaml;

namespace TepWinUI.Host;

/// <summary>
/// The window's frame from right to left, when all that it shows goes that way: its title is at the right, and its
/// buttons are at the left. WinUI mirrors only what is in a window, so the window itself is told in the older way.
/// </summary>
public sealed partial class TepWinUIWindow
{
    internal bool IsRightToLeft { get; private set; }

    private (FrameworkElement View, long Token)? _directionSource;

    private void FollowDirection(FrameworkElement? root)
    {
        if (_directionSource is var (view, token)) view.UnregisterPropertyChangedCallback(FrameworkElement.FlowDirectionProperty, token);
        _directionSource = root is null ? null : (root, root.RegisterPropertyChangedCallback(FrameworkElement.FlowDirectionProperty, (_, _) => SyncDirection(root)));
        if (root is not null) SyncDirection(root);
    }

    private void SyncDirection(FrameworkElement root)
    {
        // A picture never goes from right to left itself, whatever is around it, and as all of a window it has nothing around it.
        var isRightToLeft = root.FlowDirection == FlowDirection.RightToLeft;
        if (isRightToLeft == IsRightToLeft) return;
        IsRightToLeft = isRightToLeft;
        _titleBar.FlowDirection = root.FlowDirection;
        var style = GetWindowLongPtrW(Handle, GWL_EXSTYLE);
        SetWindowLongPtrW(Handle, GWL_EXSTYLE, isRightToLeft ? style | WS_EX_LAYOUTRTL : style & ~WS_EX_LAYOUTRTL);
        // Its size, place and order stay; only then does Windows lay out the frame again.
        SetWindowPos(Handle, 0, 0, 0, 0, 0, SWP_NOSIZE | SWP_NOMOVE | SWP_NOZORDER | SWP_NOACTIVATE | SWP_FRAMECHANGED);
    }

    /// <summary>The top left corner of the window's content on the screen. ClientToScreen counts from the right in a mirrored window.</summary>
    private Windows.Graphics.PointInt32 ContentCorner()
    {
        GetClientRect(Handle, out var content);
        MapWindowPoints(Handle, 0, ref content, 2); // the two corners of one: it keeps left and right in order
        return new(content.X, content.Y);
    }

    private const int GWL_EXSTYLE = -20;
    private const nint WS_EX_LAYOUTRTL = 0x0040_0000;
    private const uint SWP_NOSIZE = 1, SWP_NOMOVE = 2, SWP_NOZORDER = 4, SWP_NOACTIVATE = 0x10, SWP_FRAMECHANGED = 0x20;

    [DllImport("user32.dll")]
    private static extern nint GetWindowLongPtrW(nint hwnd, int index);

    [DllImport("user32.dll")]
    private static extern bool SetWindowPos(nint hwnd, nint after, int x, int y, int width, int height, uint flags);

    // Left, top, right and bottom, whatever the type's names are.
    [DllImport("user32.dll")]
    private static extern bool GetClientRect(nint hwnd, out Windows.Graphics.RectInt32 content);

    [DllImport("user32.dll")]
    private static extern int MapWindowPoints(nint from, nint to, ref Windows.Graphics.RectInt32 points, uint count);
}
