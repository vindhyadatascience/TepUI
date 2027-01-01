using System.Runtime.CompilerServices;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Controls.Primitives;
using Microsoft.UI.Xaml.Media;
using TepWinUI.Core;

namespace TepWinUI.Host;

public sealed partial class TepWinUIRenderer
{
    private sealed record Decoration(Border Wrapper, UIElement Content)
    {
        /// <summary>With .shadow: a Grid holding the shadow layer behind the wrapper (see Shadows.cs).</summary>
        public Grid? ShadowHost { get; set; }
        public Canvas? ShadowLayer { get; set; }
        public Border? Line { get; set; }
        /// <summary>Around the content, and around all of it (see Effects.cs).</summary>
        public TepEffectHost? InnerEffects { get; set; }
        public TepEffectHost? OuterEffects { get; set; }
        public Microsoft.UI.Composition.SpriteVisual? ShadowSprite { get; set; }
        public bool IsClipped { get; set; }
    }

    // Views with .background / .border that can't paint one themselves (TextBlock, Image, icons,
    // and panels without Padding/CornerRadius such as the stack layout panel) are laid out through
    // a wrapper Border; _elements maps their handle to the wrapper.
    private readonly Dictionary<ulong, Decoration> _decorations = new();

    /// <summary>The element that renders the node's own content (inside any decoration wrapper).</summary>
    private UIElement ContentElementOf(ulong handle, UIElement element) =>
        _decorations.TryGetValue(handle, out var d) ? d.Content
            : _ratioBoxes.TryGetValue(handle, out var box) ? box.Child! : element;

    /// <summary>Looks up the element that holds a node's content (its children), skipping any wrapper.</summary>
    private bool TryGetContentElement(ulong handle, out UIElement element)
    {
        if (_elements.TryGetValue(handle, out var el))
        {
            element = ContentElementOf(handle, el);
            return true;
        }
        element = null!;
        return false;
    }

    // A TepModifiedViewPanel lays out by itself, without the padding that a Grid would have inside its background.
    private static bool CanDecorateNatively(UIElement element) => element is StackPanel or Grid and not TepModifiedViewPanel or Control or Border;

    /// <summary>
    /// A text, image or icon in a fixed .frame, and a text in one with a least size, is laid out through a wrapper Border the frame's
    /// size, so it sits at the frame's alignment (center by default) with any padding that came
    /// before the frame inside it, as in SwiftUI. Sized directly, it would draw top-left.
    /// </summary>
    private static bool WantsFrameWrapper(TepWinUIWidgetNode node, UIElement content) =>
        (node.Width is not null || node.Height is not null) &&
        content is TextBlock or RichTextBlock or Image or IconElement ||
        node is { MinWidth: > 0 } or { MinHeight: > 0 } && content is TextBlock or RichTextBlock ||
        HasPaddingInFrame(node) ||
        content is ProgressRing && (IsRoomy(node.Width) || IsRoomy(node.Height) || IsRoomy(node.MinWidth) || IsRoomy(node.MinHeight));

    /// <summary>
    /// Padding that came before a frame takes its room from the frame. As a Margin it would add to it.
    /// Not around a background that came before the padding: the wrapper would draw that under the padding too.
    /// </summary>
    private static bool HasPaddingInFrame(TepWinUIWidgetNode node) =>
        node is { PaddingInsideFrame: true, Padding: { } padding } && ToThickness(padding) != default &&
        (node.PaddingInsideBackground || !WantsDecoration(node));

    /// <summary>
    /// The room of padding that came after a frame and before a background: the element that draws the background
    /// is larger than the frame by that much, or smaller.
    /// </summary>
    private static (double Width, double Height) PaddingAroundFrame(TepWinUIWidgetNode node) =>
        node is { PaddingInsideBackground: true, PaddingInsideFrame: false, Padding: { } padding } &&
        (node.Width is not null || node.Height is not null || node.MinWidth is > 0 || node.MinHeight is > 0
            || node.MaxWidth is not null || node.MaxHeight is not null)
            ? (padding.Left + padding.Right, padding.Top + padding.Bottom) : (0, 0);

    private static double? With(double? size, double room) => size + room is double all ? Math.Max(all, 0) : null;

    /// <summary>
    /// Padding inside a background that is negative at a side: the view is larger there than what is behind it. WinUI
    /// has no such padding, so it is the margin of the view in a wrapper.
    /// </summary>
    private static bool HasNegativePadding(TepWinUIWidgetNode node) =>
        node is { PaddingInsideBackground: true, Padding: { } padding } && Math.Min(Math.Min(padding.Left, padding.Right), Math.Min(padding.Top, padding.Bottom)) < 0;

    /// <summary>
    /// A color, a shape or a button with a bezel paints only itself, so a background under the padding
    /// around it needs a wrapper. So does one behind a color or shape, which it may show through, and one around
    /// a view that is drawn for its size, which must not count the padding.
    /// </summary>
    private static bool WantsBackgroundWrapper(TepWinUIWidgetNode node, UIElement content) =>
        HasNegativePadding(node) || (content is Border or TepReaderHost or TepIdealHeightHost || (content is ButtonBase && node.FluentButtonStyle != PlainButtonStyleKey)) && node is { PaddingInsideBackground: true, BackgroundHex: not null, Padding: { } padding } && ToThickness(padding) != default
        || content is Border && node is { FillHex: not null, BackgroundHex: not null };

    /// <summary>One line that gets smaller to fit, in a <see cref="TepShrinkHost"/> inside its wrapper.</summary>
    private static bool WantsShrinking(TepWinUIWidgetNode node, UIElement content) =>
        node is { MinimumScaleFactor: not null, LineLimit: 1, FixedSizeHorizontal: false } && content is TextBlock or RichTextBlock || WantsShortening(node, content);

    /// <summary>One line that is shortened at its start or in its middle. With parts of different styles it loses its end as any other.</summary>
    private static bool WantsShortening(TepWinUIWidgetNode node, UIElement content) =>
        node is { TruncationMode: "head" or "middle", LineLimit: 1, FixedSizeHorizontal: false, TextRuns: not { Count: > 0 } } && content is TextBlock;

    /// <summary>More than a spinner's own size: it sits in such a frame rather than stretching to it.</summary>
    private static bool IsRoomy(double? size) => size > 32;

    private static bool WantsDecoration(TepWinUIWidgetNode node) =>
        node.BackgroundHex is not null || (node.BorderHex is not null && node.BorderWidth is > 0);

    /// <summary>
    /// SwiftUI's .background / .cornerRadius / .border apply to any view. Panels and controls take
    /// them directly; other elements get a wrapper Border, created the first time they need one.
    /// <paramref name="attached"/> is false while the node is being created (no parent yet).
    /// </summary>
    private void SyncDecoration(TepWinUIWidgetNode node, bool attached)
    {
        if (!_elements.TryGetValue(node.Handle, out var element)) return;
        if (_ratioBoxes.TryGetValue(node.Handle, out var box)) element = box.Child!;
        var hasWrapper = _decorations.TryGetValue(node.Handle, out var decoration);
        var content = hasWrapper ? decoration!.Content : element;

        if (!hasWrapper && (WantsOverlay(node) || WantsActionHost(node, content) || WantsFrameWrapper(node, content) || WantsBackgroundWrapper(node, content) || WantsShrinking(node, content) || (WantsDecoration(node) && !CanDecorateNatively(content))))
        {
            var wrapper = new Border();
            decoration = new Decoration(wrapper, content);
            _decorations[node.Handle] = decoration;
            Rewrap(node.Handle, content, wrapper, attached);
            wrapper.Child = content;
            hasWrapper = true;
            if (_nativelyDecorated.Remove(content)) RemoveNativeDecoration(content);
        }

        TepActionHost? pressable = null;
        if (hasWrapper)
        {
            // Both hosts stay once made. With 1 as its limit the first changes nothing.
            var wrapper = decoration!.Wrapper;
            if (WantsShrinking(node, content) && ShrinkHostIn(wrapper) is null)
            {
                if (wrapper.Child is TepActionHost around)
                {
                    around.Children.Clear();
                    around.Children.Add(new TepShrinkHost(content));
                }
                else
                {
                    wrapper.Child = null;
                    wrapper.Child = new TepShrinkHost(content);
                }
            }
            if (ShrinkHostIn(wrapper) is { } host)
            {
                host.Minimum = WantsShrinking(node, content) ? node.MinimumScaleFactor ?? 1 : 1;
                var isShortened = WantsShortening(node, content);
                host.Shorten(isShortened ? node.Text ?? string.Empty : null, node.TruncationMode == "head");
                // Screen readers say all of it, as they do for a text that loses its end.
                if (string.IsNullOrEmpty(node.AutomationName))
                    SetOptional(content, Microsoft.UI.Xaml.Automation.AutomationProperties.NameProperty, isShortened ? node.Text : null);
            }
            if (WantsActionHost(node, content) && wrapper.Child is not TepActionHost)
            {
                var view = wrapper.Child;
                wrapper.Child = null;
                wrapper.Child = new TepActionHost(view);
            }
            pressable = wrapper.Child as TepActionHost;
            if (pressable is not null) MoveSpeech(node, content, pressable);
            ApplyWrapper(node, decoration.Wrapper, decoration.Content);
            // What is outside of the clipping is in another box, so it is around all of this one.
            if (node.IsClipped && content is FrameworkElement unclipped) SyncClip(false, unclipped);
            if (node.IsClipped || decoration.IsClipped) SyncClip(decoration.IsClipped = node.IsClipped, wrapper);
            SyncShadow(node, decoration, attached);
            SyncEffects(node, decoration, attached);
        }
        else if (WantsDecoration(node) || node.CornerRadius is not null || ButtonCorner(node) is not null)
        {
            ApplyNativeDecoration(node, content);
            _nativelyDecorated.AddOrUpdate(content, content);
        }
        else if (_nativelyDecorated.Remove(content))
        {
            RemoveNativeDecoration(content);
        }
        if ((hasWrapper ? decoration!.Wrapper : content) is FrameworkElement clipped) SyncCircleClip(node, clipped);
        SyncAccessibilityActions(node, content, pressable);
    }

    private static TepShrinkHost? ShrinkHostIn(Border wrapper) =>
        (wrapper.Child is TepActionHost { Children: [var view] } ? view : wrapper.Child) as TepShrinkHost;

    /// <summary>Panels and controls whose own background or corners a modifier set.</summary>
    private static readonly System.Runtime.CompilerServices.ConditionalWeakTable<UIElement, object> _nativelyDecorated = new();

    private static void RemoveNativeDecoration(UIElement element)
    {
        var (background, padding, corners) = element switch
        {
            StackPanel => (Panel.BackgroundProperty, StackPanel.PaddingProperty, StackPanel.CornerRadiusProperty),
            Grid => (Panel.BackgroundProperty, Grid.PaddingProperty, Grid.CornerRadiusProperty),
            Control => (Control.BackgroundProperty, Control.PaddingProperty, Control.CornerRadiusProperty),
            _ => default,
        };
        if (background is null) return;
        SetOptional(element, background, null);
        SetOptional(element, padding, null);
        if (_requestedRadii.TryGetValue((FrameworkElement)element, out var radius))
        {
            radius.Value = double.NaN; // its own corners again, at any size
            element.ClearValue(corners);
        }
    }

    /// <summary>What applies to a view with all that is drawn around it (see ApplyProperties), for a wrapper it gets.</summary>
    private void MoveEffects(ulong handle, UIElement element, UIElement wrapper)
    {
        wrapper.Opacity = element.Opacity;
        if (wrapper.Opacity <= 0) TepHiddenFocus.Follow(wrapper);
        element.Opacity = 1;
        foreach (var property in new[] { UIElement.IsHitTestVisibleProperty, UIElement.RenderTransformOriginProperty, UIElement.RenderTransformProperty })
        {
            if (!_beforeModifiers.TryGetValue(element, out var set) || !set.ContainsKey(property)) continue;
            var value = element.GetValue(property);
            SetOptional(element, property, null);
            SetOptional(wrapper, property, value);
        }
        // It is moved by a share of its size, which the wrapper gets only at the next layout.
        if (_store.Nodes.TryGetValue(handle, out var node)) SyncShift(wrapper, node);
    }

    /// <summary>Puts a new wrapper where the element was: in its aspect-ratio box, or in the parent.</summary>
    private void Rewrap(ulong handle, UIElement element, UIElement wrapper, bool attached)
    {
        if (_ratioBoxes.TryGetValue(handle, out var box))
        {
            box.Child = wrapper;
            return;
        }
        _elements[handle] = wrapper;
        MoveEffects(handle, element, wrapper);
        if (attached) ReattachToParent(handle, element);
    }

    /// <summary>Swaps a newly wrapped element for its wrapper in the parent (or as the root).</summary>
    private void ReattachToParent(ulong handle, UIElement content)
    {
        switch ((content as FrameworkElement)?.Parent)
        {
            case Panel p: p.Children.Remove(content); break;
            case Border b: b.Child = null; break;
            case ContentControl c: c.Content = null; break;
        }
        var parent = _store.Nodes.Values.FirstOrDefault(n => n.SafeChildren.Contains(handle));
        if (parent is not null)
        {
            // The parent's own child list is rebuilt from _elements (now the wrapper). WinUI
            // reports Parent == null for children of a panel outside the tree, so this also
            // clears the content out of such a parent.
            OnChildrenChanged(parent.Handle, parent.SafeChildren);
        }
        else if (_store.RootHandle == handle)
        {
            RootElementChanged?.Invoke(CurrentRootElement);
        }
    }

    private static Thickness ToThickness(TepWinUIInsets? pad) =>
        pad is { } p ? new Thickness(p.Left, p.Top, p.Right, p.Bottom) : new Thickness(0);

    private void ApplyWrapper(TepWinUIWidgetNode node, Border wrapper, UIElement content)
    {
        // Padding before .background or a fixed .frame is inside it (Border.Padding), after them
        // outside (Margin).
        var pad = ToThickness(node.Padding);
        var inside = node.PaddingInsideBackground || node.PaddingInsideFrame;
        wrapper.Padding = inside ? new Thickness(Math.Max(pad.Left, 0), Math.Max(pad.Top, 0), Math.Max(pad.Right, 0), Math.Max(pad.Bottom, 0)) : new Thickness(0);
        wrapper.Margin = inside ? new Thickness(0) : pad;
        wrapper.Background = BrushFrom(node.BackgroundHex);
        SetCornerRadius(wrapper, node.CornerRadius ?? 0);

        // The wrapper is what the parent lays out: frame sizes move to it from the content.
        if (content is FrameworkElement fe)
        {
            fe.Margin = new Thickness(0);
            if (wrapper.Child is FrameworkElement shown)
                shown.Margin = inside ? new Thickness(Math.Min(pad.Left, 0), Math.Min(pad.Top, 0), Math.Min(pad.Right, 0), Math.Min(pad.Bottom, 0)) : new Thickness(0);
            var room = PaddingAroundFrame(node);
            MoveSize(fe, wrapper, FrameworkElement.WidthProperty, With(node.Width, room.Width));
            MoveSize(fe, wrapper, FrameworkElement.HeightProperty, With(node.Height, room.Height));
            MoveSize(fe, wrapper, FrameworkElement.MinWidthProperty, With(node.MinWidth, room.Width));
            MoveSize(fe, wrapper, FrameworkElement.MaxWidthProperty, With(node.MaxWidth, room.Width));
            MoveSize(fe, wrapper, FrameworkElement.MinHeightProperty, With(node.MinHeight, room.Height));
            // That is the frame's. A button's standard height stays its own.
            if (node.MinHeight is null) SetOptional(fe, FrameworkElement.MinHeightProperty, StandardButtonHeight(node, fe));
            MoveSize(fe, wrapper, FrameworkElement.MaxHeightProperty, With(node.MaxHeight, room.Height));
            SetLines(node, fe); // its own height, not the frame's
            if (content is ProgressRing ring) ApplyProgressRingSize(node, ring);
            // A leaf centers in a frame larger than itself, as in SwiftUI; a container fills the
            // wrapper so its own alignment and greedy children keep working.
            var fills = content is Panel or Border; // shapes and colors fill their frame
            // It sits at the frame's alignment (.frame(…, alignment:)).
            // A button without a frame is as large as its wrapper, which has the size its label asks for.
            var bezel = content is ButtonBase && WantsBackgroundWrapper(node, content);
            // A view that takes the room it is offered, as an editor does, has all of the frame. A row with a badge has the row.
            var (fillsWidth, fillsHeight) = (
                fills || (bezel || node.BadgeText is not null) && !FramesWidth(node) || !node.FixedSizeHorizontal && ContentIsGreedy(node, horizontal: true, 0),
                fills || bezel && !FramesHeight(node) || !node.FixedSizeVertical && ContentIsGreedy(node, horizontal: false, 0));
            fe.HorizontalAlignment = node.FillMaxWidth || fillsWidth ? FillHorizontal(node, fe) : ToHorizontal(node.FrameHorizontalAlignment);
            fe.VerticalAlignment = node.FillMaxHeight || fillsHeight ? FillVertical(node, fe) : ToVertical(node.FrameVerticalAlignment);
            if (node.FillMaxWidth) wrapper.HorizontalAlignment = HorizontalAlignment.Stretch;
            if (node.FillMaxHeight) wrapper.VerticalAlignment = VerticalAlignment.Stretch;
            // The outermost of the hosts around it sits there instead.
            if (wrapper.Child is Panel host and (TepActionHost or TepShrinkHost or TepEffectHost))
            {
                (host.HorizontalAlignment, host.VerticalAlignment) = (fe.HorizontalAlignment, fe.VerticalAlignment);
                (fe.HorizontalAlignment, fe.VerticalAlignment) = (HorizontalAlignment.Stretch, VerticalAlignment.Stretch);
            }
        }
    }

    // Requested radii, for elements whose radius follows their size (see SetCornerRadius).
    private static readonly System.Runtime.CompilerServices.ConditionalWeakTable<FrameworkElement, StrongBox<double>> _requestedRadii = new();

    /// <summary>
    /// Sets a corner radius the way SwiftUI draws it: never more than half the shorter side, so
    /// a capsule (or any radius larger than the view) is a pill. WinUI instead stretches an
    /// oversized radius into an ellipse.
    /// </summary>
    internal static void SetCornerRadius(FrameworkElement element, double requested)
    {
        if (!_requestedRadii.TryGetValue(element, out var box))
        {
            if (requested <= 0 && ReadCornerRadius(element) is null or { TopLeft: 0 }) return;
            box = new StrongBox<double>(requested);
            _requestedRadii.Add(element, box);
            element.SizeChanged += (_, _) => ApplyCornerRadius(element, box.Value);
        }
        box.Value = requested;
        ApplyCornerRadius(element, requested);
    }

    private static void ApplyCornerRadius(FrameworkElement element, double requested)
    {
        if (double.IsNaN(requested)) return;
        var shorter = Math.Min(element.ActualWidth, element.ActualHeight);
        var radius = new CornerRadius(shorter > 0 ? Math.Min(requested, shorter / 2) : double.IsInfinity(requested) ? 0 : requested);
        switch (element)
        {
            case Border border when border.CornerRadius != radius: border.CornerRadius = radius; break;
            case StackPanel stack when stack.CornerRadius != radius: stack.CornerRadius = radius; break;
            case Grid grid when grid.CornerRadius != radius: grid.CornerRadius = radius; break;
            case Control control when control.CornerRadius != radius: control.CornerRadius = radius; break;
        }
    }

    /// <summary>
    /// Round corners around padding are those of the background. They reach the color inside only where the padding is
    /// narrow: the radius that cuts as much off its corners.
    /// </summary>
    private static double RadiusInside(TepWinUIWidgetNode node, double radius)
    {
        if (node is not { ShapeKind: null, PaddingInsideBackground: true, Padding: { } padding }) return radius;
        var around = Math.Max(0, Math.Min(Math.Min(padding.Left, padding.Right), Math.Min(padding.Top, padding.Bottom)));
        return Math.Max(0, (Math.Sqrt(2) * (radius - around) - radius) / (Math.Sqrt(2) - 1));
    }

    private static CornerRadius? ReadCornerRadius(FrameworkElement element) => element switch
    {
        Border border => border.CornerRadius,
        StackPanel stack => stack.CornerRadius,
        Grid grid => grid.CornerRadius,
        Control control => control.CornerRadius,
        _ => null,
    };

    private static void ApplyProgressRingSize(TepWinUIWidgetNode node, ProgressRing ring)
    {
        if (node.Width is not null || node.Height is not null) return;
        double? ringSize = node.ControlSize switch
        {
            "mini" => 16,
            "small" => 20,
            "large" => 40,
            "extraLarge" => 48,
            _ => null, // WinUI's own is 32
        };
        if (ringSize is double s)
        {
            ring.Width = s;
            ring.Height = s;
        }
        else
        {
            ring.ClearValue(FrameworkElement.WidthProperty);
            ring.ClearValue(FrameworkElement.HeightProperty);
        }
    }

    private static void MoveSize(FrameworkElement from, FrameworkElement to, DependencyProperty property, double? value)
    {
        from.ClearValue(property);
        if (value is double v) to.SetValue(property, v);
        else to.ClearValue(property);
    }

    private static void ApplyNativeDecoration(TepWinUIWidgetNode node, UIElement element)
    {
        var background = BrushFrom(node.BackgroundHex);
        var radius = node.CornerRadius ?? ButtonCorner(node) ?? 0;
        var insidePadding = node.PaddingInsideBackground && node.Padding is not null;
        switch (element)
        {
            case Border:
                return; // shapes, colors and Borders handle their own fill and corners
            case StackPanel stack:
                SetOptional(stack, Panel.BackgroundProperty, background);
                SetCornerRadius(stack, radius);
                SetOptional(stack, StackPanel.PaddingProperty, insidePadding ? ToThickness(node.Padding) : null);
                if (insidePadding) { stack.Margin = new Thickness(0); }
                break;
            case Grid grid:
                SetOptional(grid, Panel.BackgroundProperty, background);
                SetCornerRadius(grid, radius);
                SetOptional(grid, Grid.PaddingProperty, insidePadding ? ToThickness(node.Padding) : null);
                if (insidePadding) { grid.Margin = new Thickness(0); }
                break;
            case Control control:
                if (background is not null) SetOptional(control, Control.BackgroundProperty, background);
                SetCornerRadius(control, radius);
                SetOptional(control, Control.PaddingProperty, insidePadding ? ToThickness(node.Padding) : null);
                if (insidePadding) { control.Margin = new Thickness(0); }
                break;
        }
    }
}
