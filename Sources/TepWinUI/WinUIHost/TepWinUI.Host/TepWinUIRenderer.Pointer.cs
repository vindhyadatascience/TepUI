using Microsoft.UI.Input;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using TepWinUI.Core;
using Windows.Foundation;
using Windows.System;

namespace TepWinUI.Host;

/// <summary>Drags, <c>onSecondaryDrag</c> and <c>onScrollWheel</c>.</summary>
public sealed partial class TepWinUIRenderer
{
    /// <summary>What the core sends as the amount of gestures without a drag among them.</summary>
    private const double NoDrag = -1e6;

    /// <summary>
    /// A drag with the left button, a finger or a pen. WinUI begins a manipulation with the first movement, so a
    /// drag of no distance is told of the press itself, and of a release without any movement.
    /// </summary>
    /// <param name="amount">
    /// The least distance. Below zero: for so many seconds a scroll view around it can have a finger, and
    /// <see cref="NoDrag"/> where there are only taps and long presses.
    /// </param>
    private Grid CreateDragHost(ulong handle, double amount)
    {
        var scrolls = amount <= NoDrag;
        var host = new Grid { Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent) };
        // A manipulation would keep a finger from scrolling the page.
        TepManipulations.Hear(host, scrolls ? ManipulationModes.System : ManipulationModes.TranslateX | ManipulationModes.TranslateY);
        var start = new Point();
        uint? pressed = null; // until it moves
        var isDragging = false;

        void Report(string phase, Point by)
        {
            if (!_isApplyingProperties) _events.SendDrag(handle, phase, start.X, start.Y, start.X + by.X, start.Y + by.Y);
        }
        Point Way(PointerRoutedEventArgs e)
        {
            var at = host.FromLeft(e.GetCurrentPoint(host).Position);
            return scrolls ? new Point(at.X - start.X, at.Y - start.Y) : new Point();
        }
        void Finish(PointerRoutedEventArgs e, string phase)
        {
            if (pressed != e.Pointer.PointerId) return;
            pressed = null;
            Report(phase, Way(e));
        }

        host.PointerPressed += (_, e) =>
        {
            var at = e.GetCurrentPoint(host);
            if (TepFirstGesture.IsOnAt(host) || isDragging || pressed is not null || !at.Properties.IsLeftButtonPressed) return;
            // Below zero it isn't a distance.
            if (!_store.Nodes.TryGetValue(handle, out var node) || node.DoubleValue > 0) return;
            pressed = e.Pointer.PointerId;
            start = host.FromLeft(at.Position);
            Report("changed", new Point());
        };
        host.PointerMoved += (_, e) =>
        {
            if (scrolls && pressed == e.Pointer.PointerId) Report("changed", Way(e));
        };
        host.PointerReleased += (_, e) => Finish(e, "ended");
        // A release elsewhere isn't told here, and capturing the pointer would take the taps from the views inside.
        // Those tell of leaving them too.
        host.PointerExited += (_, e) =>
        {
            var at = e.GetCurrentPoint(host).Position;
            if (at.X < 0 || at.Y < 0 || at.X >= host.ActualWidth || at.Y >= host.ActualHeight) Finish(e, "cancelled");
        };
        host.PointerCanceled += (_, e) => Finish(e, "cancelled");
        host.Unloaded += (_, _) =>
        {
            var wasPressed = pressed is not null;
            (pressed, isDragging) = (null, false);
            if (wasPressed) Report("cancelled", new Point());
        };
        host.ManipulationStarted += (_, e) =>
        {
            if (scrolls) return; // a pinch inside it
            (isDragging, pressed) = (true, null);
            start = host.FromLeft(TepManipulations.Start(host, e));
        };
        // WinUI counts it to the right also from right to left, unlike a place in the view.
        host.ManipulationDelta += (_, e) =>
        {
            if (isDragging) Report("changed", e.Cumulative.Translation);
        };
        host.ManipulationCompleted += (_, e) =>
        {
            if (!isDragging) return;
            isDragging = false;
            Report("ended", e.Cumulative.Translation);
        };
        return host;
    }

    /// <summary>What <c>.highPriorityGesture</c> hears by itself, before the views inside.</summary>
    private void SyncFirstGesture(TepWinUIWidgetNode node, FrameworkElement host)
    {
        var handle = node.Handle;
        var first = TepFirstGesture.On(host);
        first.IsOn = node.GestureGoesFirst && !node.IsDisabled;
        switch (host)
        {
            case TepTapGestureHost tap:
                first.WaitsForMore = () => tap.Count > 1;
                first.Tapped = at =>
                {
                    if (!tap.Completes(isDoubleTap: false)) return false;
                    at = tap.FromLeft(at);
                    if (!_isApplyingProperties) _events.SendTap(handle, at.X, at.Y);
                    return true;
                };
                break;
            case TepLongPressHost press:
                press.First = first.IsOn ? first : null;
                break;
            case Grid when node.GestureKind == "drag":
                first.DragDistance = () => _store.Nodes.TryGetValue(handle, out var its) ? Math.Max(its.DoubleValue, 0) : null;
                first.Dragged = (phase, from, to) =>
                {
                    (from, to) = (host.FromLeft(from), host.FromLeft(to));
                    if (!_isApplyingProperties) _events.SendDrag(handle, phase, from.X, from.Y, to.X, to.Y);
                };
                // Else WinUI would begin a manipulation as well. Without a drag among the gestures a finger still scrolls.
                TepManipulations.Hear(host, node.DoubleValue <= NoDrag ? ManipulationModes.System
                    : first.IsOn ? ManipulationModes.None : ManipulationModes.TranslateX | ManipulationModes.TranslateY);
                break;
        }
    }

    /// <summary>
    /// A drag with the right or middle button, or a pen's barrel button. A press that doesn't move
    /// as far as the view's minimum distance is left to the context menu.
    /// </summary>
    private Grid CreateSecondaryDragHost(ulong handle)
    {
        var host = new Grid { Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent) };
        uint? pointer = null;
        var isDragging = false;
        var justDragged = false;
        var (start, last) = (new Point(), new Point());
        var (button, kind) = ("secondary", "mouse");

        void Report(string phase)
        {
            if (!_isApplyingProperties) _events.SendDrag(handle, phase, start.X, start.Y, last.X, last.Y, button, kind);
        }
        void Finish(string phase)
        {
            var dragged = isDragging;
            (pointer, isDragging) = (null, false);
            if (dragged) Report(phase);
        }

        // Also for a press that a control in it has handled.
        host.AddHandler(UIElement.PointerPressedEvent, new PointerEventHandler((_, e) =>
        {
            justDragged = false;
            var at = e.GetCurrentPoint(host);
            var isMiddle = at.Properties.IsMiddleButtonPressed;
            if (pointer is not null || !(isMiddle || at.Properties.IsRightButtonPressed || at.Properties.IsBarrelButtonPressed)) return;
            pointer = e.Pointer.PointerId;
            start = last = host.FromLeft(at.Position);
            button = isMiddle ? "tertiary" : "secondary";
            kind = PointerKindName(at);
        }), handledEventsToo: true);
        host.AddHandler(UIElement.PointerMovedEvent, new PointerEventHandler((_, e) =>
        {
            if (pointer != e.Pointer.PointerId) return;
            var at = host.FromLeft(e.GetCurrentPoint(host).Position);
            if (at == last) return;
            last = at;
            if (!isDragging)
            {
                var least = _store.Nodes.TryGetValue(handle, out var node) ? node.DoubleValue : 0;
                if (Math.Sqrt(Math.Pow(last.X - start.X, 2) + Math.Pow(last.Y - start.Y, 2)) < least) return;
                isDragging = justDragged = true;
                host.CapturePointer(e.Pointer);
            }
            e.Handled = true;
            Report("changed");
        }), handledEventsToo: true);
        host.AddHandler(UIElement.PointerReleasedEvent, new PointerEventHandler((_, e) =>
        {
            if (pointer != e.Pointer.PointerId) return;
            if (isDragging) last = host.FromLeft(e.GetCurrentPoint(host).Position);
            Finish("ended");
            host.ReleasePointerCapture(e.Pointer);
        }), handledEventsToo: true);
        void Lost(object sender, PointerRoutedEventArgs e)
        {
            if (pointer == e.Pointer.PointerId) Finish("cancelled");
        }
        host.PointerCaptureLost += Lost;
        host.PointerCanceled += Lost;
        // The end of a drag is no right click.
        host.RightTapped += (_, e) => e.Handled |= justDragged;
        host.ContextRequested += (_, e) => e.Handled |= justDragged;
        return host;
    }

    /// <summary>
    /// A drag that goes on as one of the window. It must not be a manipulation, nor capture the mouse: Windows
    /// would wait for that to end and then move nothing.
    /// </summary>
    private Grid CreateWindowDragHost(ulong handle)
    {
        var host = new Grid { Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent) };
        Point? pressed = null;
        host.PointerPressed += (_, e) =>
        {
            var at = e.GetCurrentPoint(host);
            pressed = at.Properties.IsLeftButtonPressed ? at.Position : null;
        };
        host.PointerReleased += (_, _) => pressed = null;
        void Moved(object sender, PointerRoutedEventArgs e)
        {
            if (pressed is not { } start || _isApplyingProperties) return;
            var at = e.GetCurrentPoint(host);
            if (!at.Properties.IsLeftButtonPressed) { pressed = null; return; }
            var least = _store.Nodes.TryGetValue(handle, out var node) ? node.DoubleValue : 0;
            if (Math.Sqrt(Math.Pow(at.Position.X - start.X, 2) + Math.Pow(at.Position.Y - start.Y, 2)) < least) return;
            // The app asks for the window to move with the first, and hears no more of this drag.
            pressed = null;
            var (from, to) = (host.FromLeft(start), host.FromLeft(at.Position));
            _events.SendDrag(handle, "changed", from.X, from.Y, to.X, to.Y);
            _events.SendDrag(handle, "ended", from.X, from.Y, to.X, to.Y);
        }
        host.PointerMoved += Moved;
        host.PointerExited += Moved; // a quick mouse is out of a small view at once
        return host;
    }

    /// <summary>The wheel, in notches: down and to the right are positive. With Shift or Ctrl it is left alone.</summary>
    private Grid CreateScrollWheelHost(ulong handle)
    {
        var host = new Grid { Background = new SolidColorBrush(Microsoft.UI.Colors.Transparent) };
        host.PointerWheelChanged += (_, e) =>
        {
            if ((e.KeyModifiers & (VirtualKeyModifiers.Shift | VirtualKeyModifiers.Control)) != 0 || _isApplyingProperties) return;
            var at = e.GetCurrentPoint(host);
            var notches = at.Properties.MouseWheelDelta / 120.0;
            if (notches == 0) return;
            var (x, y) = at.Properties.IsHorizontalMouseWheel ? (notches, 0.0) : (0.0, -notches);
            var place = host.FromLeft(at.Position);
            _events.SendScrollWheel(handle, x, y, place.X, place.Y);
            e.Handled = true;
        };
        return host;
    }

    private static string PointerKindName(PointerPoint at) => at.PointerDeviceType switch
    {
        PointerDeviceType.Touch => "touch",
        PointerDeviceType.Pen => at.Properties.IsEraser ? "eraser" : "stylus",
        _ => "mouse",
    };
}
