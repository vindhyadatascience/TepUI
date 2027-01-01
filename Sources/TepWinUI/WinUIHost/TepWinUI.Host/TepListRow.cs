using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Automation.Peers;
using Microsoft.UI.Xaml.Automation.Provider;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Microsoft.UI.Xaml.Media;
using Windows.System;

namespace TepWinUI.Host;

/// <summary>
/// A row of a <c>List(selection:)</c> that is not a button itself. A click anywhere in it, Space or
/// Enter selects it, the arrow keys select the next one, and it looks and reads like a native list item.
/// </summary>
internal sealed class TepListRow : Grid
{
    private readonly Border _indicator;
    private UIElement? _view;
    private bool _isSelected, _isHovered, _isPressed;

    public TepListRow()
    {
        Margin = new Thickness(4, 1, 4, 1); // as the rows that are buttons
        CornerRadius = new CornerRadius(4);
        IsTabStop = true;
        UseSystemFocusVisuals = true;
        _indicator = TepWinUIRenderer.SelectionIndicator();
        Children.Add(_indicator);
        Paint();
        ActualThemeChanged += (_, _) => Paint();
        PointerEntered += (_, _) => { _isHovered = true; Paint(); };
        PointerExited += (_, _) => { _isHovered = _isPressed = false; Paint(); };
        PointerPressed += (_, e) => { _isPressed = !IsInControl(e.OriginalSource); Paint(); };
        PointerReleased += (_, _) => { _isPressed = false; Paint(); };
        PointerCanceled += (_, _) => { _isHovered = _isPressed = false; Paint(); };
        PointerCaptureLost += (_, _) => { _isPressed = false; Paint(); };
        Tapped += (_, e) =>
        {
            if (IsInControl(e.OriginalSource)) return;
            Focus(FocusState.Pointer);
            Choose(IsDown(VirtualKey.Control), IsDown(VirtualKey.Shift));
        };
        // The second of two quick clicks comes only as this.
        DoubleTapped += (_, e) =>
        {
            if (!IsEnabled || Opened is null || IsInControl(e.OriginalSource)) return;
            Opened();
            e.Handled = true;
        };
        KeyDown += (_, e) =>
        {
            if (!ReferenceEquals(e.OriginalSource, this)) return;
            switch (e.Key)
            {
                // Enter on a selected row opens it, or is for the views around the list, which may do so.
                case VirtualKey.Enter when _isSelected:
                    if (!IsEnabled || Opened is null) break;
                    Opened();
                    e.Handled = true;
                    break;
                case VirtualKey.Space or VirtualKey.Enter:
                    Choose(IsDown(VirtualKey.Control), IsDown(VirtualKey.Shift));
                    e.Handled = true;
                    break;
                case VirtualKey.Up or VirtualKey.Down:
                    e.Handled = WentOn?.Invoke(e.Key == VirtualKey.Down, IsDown(VirtualKey.Control), IsDown(VirtualKey.Shift)) == true;
                    break;
                case VirtualKey.Home or VirtualKey.End or VirtualKey.PageUp or VirtualKey.PageDown when !IsDown(VirtualKey.Menu):
                    e.Handled = WentFar?.Invoke(e.Key, IsDown(VirtualKey.Control), IsDown(VirtualKey.Shift)) == true;
                    break;
                case VirtualKey.A when IsDown(VirtualKey.Control) && !IsDown(VirtualKey.Shift) && !IsDown(VirtualKey.Menu):
                    e.Handled = AllChosen?.Invoke() == true;
                    break;
            }
        };
    }

    /// <summary>
    /// What a click does, with Ctrl (add it or take it out) and Shift (all rows up to it). The app then
    /// says whether the row is selected.
    /// </summary>
    public Action<bool, bool>? Chosen { get; set; }

    /// <summary>The primary action of the list's <c>.contextMenu(forSelectionType:)</c>, if it has one.</summary>
    public Action? Opened { get; set; }

    /// <summary>Selects every row, and says whether the list can have several selected.</summary>
    public Func<bool>? AllChosen { get; set; }

    /// <summary>
    /// Goes to the row below (or above) and selects it, or the ones up to it with Shift. With Ctrl only
    /// the focus goes there. False if there is none.
    /// </summary>
    public Func<bool, bool, bool, bool>? WentOn { get; set; }

    /// <summary>The same for Home and End, to the list's first and last row, and for the page keys, as far as the list shows at once.</summary>
    public Func<VirtualKey, bool, bool, bool>? WentFar { get; set; }

    /// <summary>
    /// A row that can't be chosen by itself, such as a text, but has a surface as the others do. A screen reader goes
    /// straight to what is in it.
    /// </summary>
    public bool IsPlain { get; set; }

    /// <summary>A plain row of a form: on a card, as the rows of Windows' own settings are.</summary>
    public bool IsCard
    {
        get => _isCard;
        set
        {
            if (_isCard == value) return;
            _isCard = value;
            BorderThickness = new Thickness(value ? 1 : 0);
            Paint();
        }
    }

    private bool _isCard;
    private Brush? _own, _rest;

    /// <summary>The row's own background, which also stays when the row is selected, and the one it has while nothing is done with it.</summary>
    public void SetBackgrounds(Brush? own, Brush? rest)
    {
        (_own, _rest) = (own, rest);
        Paint();
    }

    /// <summary>The list that the row is in.</summary>
    public ulong List { get; set; }

    public bool IsEnabled { get; private set; } = true;

    /// <summary>The row's own view.</summary>
    public UIElement? View
    {
        get => _view;
        set
        {
            if (ReferenceEquals(_view, value) && (value is null || Children.Contains(value))) return;
            if (_view is not null) Children.Remove(_view);
            _view = value;
            if (value is not null) Children.Add(value);
        }
    }

    /// <summary>Counted from 1 through the whole list, with the rows that aren't built.</summary>
    public int Position { get; set; }
    public bool IsSelected => _isSelected;

    public void Show(bool isSelected, bool isEnabled)
    {
        IsEnabled = IsTabStop = isEnabled;
        var changed = _isSelected != isSelected;
        _isSelected = isSelected;
        Paint();
        if (changed && isSelected && AutomationPeer.ListenerExists(AutomationEvents.SelectionItemPatternOnElementSelected))
            FrameworkElementAutomationPeer.FromElement(this)?.RaiseAutomationEvent(AutomationEvents.SelectionItemPatternOnElementSelected);
    }

    private void Choose(bool toggles, bool extends)
    {
        if (IsEnabled) Chosen?.Invoke(toggles, extends);
    }

    private static bool IsDown(VirtualKey key) =>
        Microsoft.UI.Input.InputKeyboardSource.GetKeyStateForCurrentThread(key).HasFlag(Windows.UI.Core.CoreVirtualKeyStates.Down);

    /// <summary>Whether something in the row takes the click: a button, a switch, or a view with a tap gesture.</summary>
    private bool IsInControl(object source)
    {
        for (var at = source as DependencyObject; at is not null && !ReferenceEquals(at, this); at = VisualTreeHelper.GetParent(at))
        {
            if (at is Control or TepTapGestureHost { Count: 1 }) return true; // a double click is something else
        }
        return false;
    }

    private void Paint()
    {
        _indicator.Visibility = _isSelected ? Visibility.Visible : Visibility.Collapsed;
        _indicator.Background = TepWinUIRenderer.ThemeBrush("AccentFillColorDefaultBrush", ActualTheme);
        if (_isCard)
        {
            Background = _own ?? TepWinUIRenderer.ThemeBrush("CardBackgroundFillColorDefaultBrush", ActualTheme);
            BorderBrush = TepWinUIRenderer.ThemeBrush("CardStrokeColorDefaultBrush", ActualTheme);
            return;
        }
        Background = _own ?? (!IsEnabled || !(_isSelected || _isHovered || _isPressed)
            ? _rest ?? new SolidColorBrush(Microsoft.UI.Colors.Transparent) // which can still be clicked
            : TepWinUIRenderer.ThemeBrush(_isPressed ? "SubtleFillColorTertiaryBrush" : "SubtleFillColorSecondaryBrush", ActualTheme));
    }

    protected override AutomationPeer OnCreateAutomationPeer() => new Peer(this);

    private sealed class Peer(TepListRow owner) : FrameworkElementAutomationPeer(owner), ISelectionItemProvider
    {
        protected override AutomationControlType GetAutomationControlTypeCore() => owner.IsPlain ? AutomationControlType.Group : AutomationControlType.ListItem;
        protected override bool IsControlElementCore() => !owner.IsPlain && base.IsControlElementCore();
        protected override bool IsContentElementCore() => !owner.IsPlain && base.IsContentElementCore();
        protected override string GetClassNameCore() => nameof(TepListRow);
        protected override bool IsEnabledCore() => owner.IsEnabled;

        protected override string GetNameCore() =>
            base.GetNameCore() is { Length: > 0 } name ? name : owner._view is { } view ? string.Join(", ", Texts(view)) : "";

        private static IEnumerable<string> Texts(DependencyObject at)
        {
            if (at is UIElement { Visibility: Visibility.Collapsed } || AutomationProperties.GetAccessibilityView(at) == AccessibilityView.Raw) return [];
            var name = AutomationProperties.GetName(at);
            if (name.Length == 0 && at is TextBlock or RichTextBlock) name = CreatePeerForElement((UIElement)at)?.GetName() ?? "";
            return name.Length > 0 ? new[] { name }
                : Enumerable.Range(0, VisualTreeHelper.GetChildrenCount(at)).SelectMany(i => Texts(VisualTreeHelper.GetChild(at, i)));
        }

        protected override object? GetPatternCore(PatternInterface pattern) =>
            pattern == PatternInterface.SelectionItem && !owner.IsPlain ? this : base.GetPatternCore(pattern);

        public bool IsSelected => owner._isSelected;
        public IRawElementProviderSimple? SelectionContainer =>
            TepListPanel.Around(owner) is { } list ? ProviderFromPeer(CreatePeerForElement(list)) : null;
        protected override int GetPositionInSetCore() => owner.IsPlain || owner.Position == 0 ? base.GetPositionInSetCore() : owner.Position;
        protected override int GetSizeOfSetCore() => owner.IsPlain || TepListPanel.Around(owner) is not { RowCount: > 0 } list ? base.GetSizeOfSetCore() : list.RowCount;
        public void Select() => owner.Choose(toggles: false, extends: false);
        public void AddToSelection() { if (!owner._isSelected) owner.Choose(toggles: true, extends: false); }
        public void RemoveFromSelection() { if (owner._isSelected) owner.Choose(toggles: true, extends: false); }
    }
}
