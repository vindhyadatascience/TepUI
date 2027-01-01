using System.Runtime.ExceptionServices;
using System.Text.Json;

namespace TepWinUI.Core;

public sealed record TepWinUIInsets(double Left, double Top, double Right, double Bottom);

public sealed record TepWinUIGradientStop(string ColorHex, double Location);

/// <summary>A part of a text with its own style; what is null is as on the text itself.</summary>
public sealed record TepWinUISliderTick(double Value, string? Label);

/// <summary>What a slider has besides its value, range and step.</summary>
public sealed record TepWinUISliderDetails(
    IReadOnlyList<TepWinUISliderTick> Ticks, double? NeutralValue, double? EnabledLower, double? EnabledUpper, bool HidesThumb);

public sealed record TepWinUITextRun(
    string Text,
    double? FontSize = null,
    string? FluentFontWeight = null,
    bool? IsItalic = null,
    bool IsMonospaced = false,
    string? ForegroundHex = null,
    string? BackgroundHex = null,
    bool IsUnderlined = false,
    bool IsStruckThrough = false,
    double? Tracking = null,
    string? Link = null,
    string? FluentIcon = null,
    string? FluentGlyph = null,
    string? ImageName = null,
    double? ImageWidth = null,
    double? ImageHeight = null,
    bool IsFontSizeFixed = false,
    string? FluentFontFamily = null,
    string? FluentFontStretch = null,
    // JSON: a gradient, and its colors.
    string? Paint = null,
    string? PaintStops = null,
    double BaselineOffset = 0,
    // By its name in CSS.
    string? SmallCaps = null,
    string? Language = null)
{
    /// <summary>Whether a symbol is shown in place of <see cref="Text"/>.</summary>
    public bool IsSymbol => !string.IsNullOrEmpty(FluentIcon) || !string.IsNullOrEmpty(FluentGlyph);

    /// <summary>Whether an image is shown in place of <see cref="Text"/>.</summary>
    public bool IsPicture => !string.IsNullOrEmpty(ImageName);

    /// <summary>Whether <see cref="Text"/> only stands for something that isn't words.</summary>
    public bool IsStandIn => IsSymbol || IsPicture;
}

/// <summary>An image whose pixels the app gives when asked (<see cref="ITepWinUIEventSink.CopyPixels"/>). Each image has a number of its own.</summary>
public readonly record struct TepImagePixels(ulong Number, int Width, int Height)
{
    internal static TepImagePixels? From(JsonElement el)
    {
        if (!el.TryGetProperty("imagePixels", out var values) || values.ValueKind != JsonValueKind.Array || values.GetArrayLength() != 3) return null;
        return new(values[0].GetUInt64(), values[1].GetInt32(), values[2].GetInt32());
    }
}

public sealed record TepWinUIWidgetNode(
    ulong Handle,
    string Kind,
    string NativeControl,
    string? Text = null,
    string? Title = null,
    string? Placeholder = null,
    string? Subtitle = null,
    string? FluentGlyph = null,
    string? FluentIcon = null,
    bool IsOn = false,
    bool? IsOpaque = null, // of a Canvas: a shape that is drawn as one has none
    bool HasDoubleValue = false,
    double DoubleValue = 0.0,
    double RangeLower = 0.0,
    double RangeUpper = 1.0,
    // The range of a stepper or a date picker, which may have only one end or none.
    double? LeastValue = null,
    double? LargestValue = null,
    double? GradientStartX = null,
    double? GradientStartY = null,
    double? GradientEndX = null,
    double? GradientEndY = null,
    string? ShadowHex = null,
    double? ShadowRadius = null,
    double ShadowX = 0,
    double ShadowY = 0,
    double StepValue = 0, // 0: any value
    TepWinUISliderDetails? SliderDetails = null,
    string? UrlString = null,
    bool IsExpanded = true,
    bool MenuIndicatorHidden = false,
    bool ScrollIndicatorsHidden = false,
    bool ScrollDisabled = false,
    string? ScrollSnap = null,
    double? ScrollSnapX = null,
    double? ScrollSnapY = null,
    bool ScrollSnapsByOne = false,
    bool ScrollLocksAxis = false,
    int ScrollBarFlashes = 0,
    bool IsScrollTargetLayout = false,
    bool SectionHasHeaderView = false,
    bool SectionHasFooterView = false,
    bool IsCollapsible = false,
    string? ButtonRole = null,
    string? FluentButtonStyle = null,
    double Spacing = 8.0,
    string? HorizontalAlignment = null,
    string? VerticalAlignment = null,
    string? GestureKind = null,
    bool GestureGoesFirst = false,
    bool FillsWhenOpened = false,
    bool MeasuresIdealHeight = false,
    bool IgnoresChildMinSize = false,
    double? PlacedHeight = null,
    TepAskedSizes? AskedSizes = null,
    TepLayoutHeights? LayoutHeights = null,
    bool ReportsPosition = false,
    TepLazyRows? LazyRows = null,
    string? SectionPart = null,
    double? MinLength = null,
    string? NativeViewType = null,
    IReadOnlyDictionary<string, string>? NativeViewData = null,
    TepWinUIInsets? Padding = null,
    bool PaddingInsideBackground = false,
    bool PaddingInsideFrame = false,
    string? FrameHorizontalAlignment = null,
    string? FrameVerticalAlignment = null,
    string? ToolbarPlacement = null,
    string? CommandMenuRole = null,
    string? ExtraGlyph = null,
    bool ExtraOpensWindow = false,
    string? AnimationName = null,
    string? TransitionName = null,
    string? DragPayload = null,
    bool AcceptsDrop = false,
    bool IsMovable = false,
    string? RowDrop = null,
    int? ListRowIndex = null,
    bool ListRowIsSelected = false,
    bool SelectsSeveral = false,
    string? PickerStyle = null,
    string? TextFieldStyle = null,
    string? ListStyle = null,
    string? TintHex = null,
    string? BadgeText = null,
    string? ImageName = null,
    bool ImageResizable = false,
    string? ImageContentMode = null,
    TepImageResizing? ImageResizing = null,
    bool ImageIsSharp = false,
    bool IsTemplateImage = false,
    double? Width = null,
    double? Height = null,
    double? MinWidth = null,
    double? IdealWidth = null,
    double? MaxWidth = null,
    double? MinHeight = null,
    double? IdealHeight = null,
    double? MaxHeight = null,
    bool FillMaxWidth = false,
    bool FillMaxHeight = false,
    string? TextAlignment = null,
    string? ScrollAxes = null,
    double? ScrollAnchorX = null,
    double? ScrollAnchorY = null,
    double? ScrollSizeAnchorX = null,
    double? ScrollSizeAnchorY = null,
    double? ScrollAlignmentX = null,
    double? ScrollAlignmentY = null,
    double? FontSize = null,
    // Whether it stays when the person changes the size of text, as .system(size:) does.
    bool IsFontSizeFixed = false,
    string? FluentFontWeight = null,
    string? FluentFontFamily = null,
    string? FluentFontStretch = null,
    string? SmallCaps = null,
    bool IsMonospacedDigit = false,
    bool IsItalic = false,
    bool LabelsHidden = false,
    int? LineLimit = null,
    int? MinLines = null,
    bool IsMultiline = false,
    bool ReturnSubmits = false,
    double? MinimumScaleFactor = null,
    string? TruncationMode = null,
    double? LineSpacing = null,
    double? Tracking = null,
    string? ForegroundHex = null,
    string? BackgroundHex = null,
    string? FillHex = null,
    string? BorderHex = null,
    double? BorderWidth = null,
    string? ShapeKind = null,
    string? StrokeHex = null,
    double? StrokeWidth = null,
    double? CornerRadius = null,
    double Opacity = 1.0,
    bool IsDisabled = false,
    bool IsClipped = false,
    string? ControlSize = null,
    bool IsTextSelectable = false,
    bool IsHeading = false,
    int? HeadingLevel = null,
    string? LayoutDirection = null,
    string? ControlName = null,
    string? PointerStyle = null,
    int? CompactColumn = null,
    bool ReadsOnlyItsLabel = false,
    bool CombinesChildren = false,
    bool IsFocused = false,
    bool HasFocusState = false,
    bool IsFocusable = false,
    bool TakesFocusOnClick = false,
    bool HidesFocusEffect = false,
    bool TracksPresses = false,
    bool IsSelected = false,
    string? NavigationTitle = null,
    string? TitleAlignment = null,
    bool IsSearchMinimized = false,
    bool CanGoBack = false,
    int NavigationDepth = 0,
    int? GridColumnCount = null,
    string? AcceleratorKey = null,
    IReadOnlyList<string>? AcceleratorModifiers = null,
    string? TooltipText = null,
    string? AutomationName = null,
    string? AccessibilityHint = null,
    string? AccessibilityIdentifier = null,
    string? AccessibilityValue = null,
    bool AccessibilityHidden = false,
    IReadOnlyList<string>? AccessibilityActions = null,
    double? AccessibilitySortPriority = null,
    bool AllowsHitTesting = true,
    IReadOnlyList<string>? ColumnTitles = null,
    IReadOnlyList<string>? GridColumnSpecs = null,
    double? GridHorizontalSpacing = null,
    int? SortColumnIndex = null,
    IReadOnlyList<double>? TableColumnWidths = null,
    IReadOnlyList<double>? TableColumnMinWidths = null,
    IReadOnlyList<string>? TableColumnIDs = null,
    IReadOnlyList<string>? TableColumnTitles = null,
    IReadOnlyList<bool>? TableColumnShown = null,
    string? TableSelectionMode = null,
    int? TotalRowCount = null,
    int? VisibleRowStart = null,
    int? VisibleRowEnd = null,
    bool? SortAscending = null,
    IReadOnlyList<string>? Options = null,
    IReadOnlyList<string>? TabGlyphs = null,
    IReadOnlyList<string>? TabFluentIcons = null,
    string? TabViewStyle = null,
    IReadOnlyList<string>? TabBadges = null,
    IReadOnlyList<string>? TabSections = null,
    IReadOnlyList<string>? TabParts = null,
    bool PrefersTabSidebar = false,
    string? PageDots = null,
    int SelectedIndex = 0,
    bool IsPresented = false,
    bool CoversWindow = false,
    bool ConfirmsDismissal = false,
    /// <summary>An alert that code showed, not a view: it doesn't wait for an open sheet.</summary>
    bool IsAboveSheets = false,
    /// <summary>What the views of a sheet ask for, <c>dark</c> or <c>light</c>.</summary>
    string? PreferredColorScheme = null,
    string? AlertTitle = null,
    string? AlertMessage = null,
    IReadOnlyList<TepWinUIGradientStop>? GradientStops = null,
    IReadOnlyList<TepWinUITextRun>? TextRuns = null,
    bool ShowsTextRuns = false,
    IReadOnlyList<int>? TextSelection = null,
    string? CanvasCommandsJson = null,
    IReadOnlyList<string>? CanvasColors = null,
    string? ImageDataBase64 = null,
    TepImagePixels? ImagePixels = null,
    double? ImagePointWidth = null,
    double? ImagePointHeight = null,
    IReadOnlyList<ulong>? Children = null,
    string? ToggleStyle = null,
    double? AspectRatio = null,
    string? AspectRatioContentMode = null,
    bool FixedSizeHorizontal = false,
    bool FixedSizeVertical = false,
    double? RotationDegrees = null,
    double? RotationX = null,
    double? RotationY = null,
    double? AnchorX = null,
    double? AnchorY = null,
    double? ScaleX = null,
    double? ScaleY = null,
    double? OffsetX = null,
    double? OffsetY = null,
    double? ShiftX = null,
    double? ShiftY = null,
    /// "vertical" or "horizontal": a removed view on its way out, which takes no room in its stack any more.
    string? Collapses = null,
    /// <summary>The nine parts of a matrix the view is drawn through, row by row.</summary>
    IReadOnlyList<double>? Projection = null,
    IReadOnlyList<double>? ColorMatrix = null,
    string? ClipPathJson = null,
    string? BlendMode = null,
    bool IsMask = false,
    string? WebHTML = null,
    string? WebBaseURL = null,
    bool WebJavaScriptEnabled = true,
    double? LayoutPriority = null,
    bool IgnoresSafeArea = false,
    bool IgnoresTopSafeArea = false,
    bool HidesWindowToolbar = false,
    TepWinUIWindowTabs? WindowTabs = null,
    string? ProgressViewStyle = null,
    double? BlurRadius = null,
    bool GlassEffect = false,
    string? ColumnVisibility = null,
    bool RemovesSidebarToggle = false,
    TepWinUIInsets? ListRowInsets = null,
    int GridCellColumns = 1,
    string? GridColumnAlignment = null,
    double? GridCellAnchorX = null,
    double? GridCellAnchorY = null,
    bool GridCellUnsizedHorizontally = false,
    bool GridCellUnsizedVertically = false,
    double? ImageScale = null,
    string? NavigationSubtitle = null,
    bool? HidesBackButton = null,
    string? BarBackgroundHex = null,
    string? BarColorScheme = null,
    string? BarForegroundHex = null,
    bool HidesTabBar = false,
    bool HidesBottomBar = false,
    bool ReportsSize = false,
    bool ScrollShowsOverflow = false,
    bool KeepsMenuOpen = false,
    bool AlignsByWriting = false,
    string? BadgeProminence = null,
    bool HasRadiosInRow = false,
    bool ShowsCalendar = false,
    bool HidesScrollBackground = false,
    string? SheetBackgroundHex = null,
    double? SheetCornerRadius = null,
    double? SheetHeight = null,
    string? SheetSize = null,
    bool InteractiveDismissDisabled = false,
    string? ButtonBorderShape = null,
    string? ListRowBackgroundHex = null,
    bool AlternatesRows = false,
    double? MinListRowHeight = null,
    double? ListRowSpacing = null,
    double? ListSectionSpacing = null,
    bool HidesColumnHeaders = false,
    bool IsBordered = false,
    double? SidebarWidth = null,
    string? SplitColumns = null,
    double? ContentColumnWidth = null,
    string? StackSizedBy = null,
    string? WindowSceneID = null,
    string? MatchedGeometryID = null,
    // What a page with .navigationTransition(.zoom) grows out of has the first, the page the second.
    string? ZoomSourceID = null,
    string? ZoomPageID = null
)
{
    public IReadOnlyList<ulong> SafeChildren => Children ?? Array.Empty<ulong>();

    /// <summary>Whether something is among its words that isn't on the line as they are: images, and parts that are raised or lowered.</summary>
    public bool HasElementsInText => TextRuns?.Any(run => run.IsPicture) == true || HasRaisedParts;

    /// <summary>How far above its line all of the text is; below 0 for one under it.</summary>
    public double Raise => TextRuns is { Count: > 0 } runs && !HasRaisedParts ? runs[0].BaselineOffset : 0;

    public bool HasRaisedParts => TextRuns is { Count: > 1 } runs && runs.Any(run => run.BaselineOffset != runs[0].BaselineOffset);

    /// <summary>The text as it is read out: without the stand-ins of its symbols and images, unless there is nothing else.</summary>
    public string? SpokenText
    {
        get
        {
            if (TextRuns?.Any(run => run.IsStandIn) != true) return Text;
            var words = string.Concat(TextRuns.Where(run => !run.IsStandIn).Select(run => run.Text)).Trim();
            return words.Length > 0 ? words : Text;
        }
    }

    private static readonly IReadOnlyDictionary<string, string> NoData = new Dictionary<string, string>();

    public IReadOnlyDictionary<string, string> SafeNativeViewData => NativeViewData ?? NoData;
}

/// <summary>
/// Maintains the live widget graph parsed from Swift TepWinUI mutation batches and emits
/// fine-grained events so the WinUI 3 renderer patches only mutated UIElements.
/// </summary>
public sealed class TepWinUIStore
{
    private readonly Dictionary<ulong, TepWinUIWidgetNode> _nodes = new();

    public IReadOnlyDictionary<ulong, TepWinUIWidgetNode> Nodes => _nodes;
    public ulong? RootHandle { get; private set; }

    public event Action<TepWinUIWidgetNode>? NodeCreated;
    public event Action<TepWinUIWidgetNode>? NodeUpdated;
    public event Action<ulong>? NodeDestroyed;
    public event Action<ulong, IReadOnlyList<ulong>>? ChildrenChanged;
    public event Action<ulong?>? RootChanged;

    /// <summary>
    /// Scroll to show a widget: its anchor point (0–1 on each axis) goes to the same point of the
    /// visible area; without one, scroll as little as it takes.
    /// </summary>
    public event Action<ulong, double?, double?, bool>? ScrollRequested;

    /// <summary>What the window's views ask for, <c>dark</c> or <c>light</c>, or null for the system's.</summary>
    public string? PreferredColorScheme { get; private set; }
    public event Action<string?>? PreferredColorSchemeChanged;

    /// <summary>Raised once after every mutation in a batch has been applied.</summary>
    public event Action? BatchApplied;

    /// The `withAnimation` animation of the batch being applied (null outside one); set before
    /// its first mutation, cleared after BatchApplied.
    public string? BatchAnimationName { get; private set; }

    /// <summary>Whether the view answered the last key press with .handled.</summary>
    public bool KeyWasHandled { get; internal set; }

    /// <summary>Raised before a batch's first mutation (BatchAnimationName is already set).</summary>
    public event Action? BatchStarting;

    private readonly Queue<string> _batches = new();
    private bool _isApplying;

    /// <summary>
    /// Applies a batch, and those that came meanwhile after it. WinUI can run queued work while a view is made, which
    /// brings the next batch: the rest of this one would then take back what that has changed.
    /// </summary>
    public void ApplyMutationBatchJson(string json)
    {
        _batches.Enqueue(json);
        if (_isApplying) return;
        _isApplying = true;
        ExceptionDispatchInfo? failure = null;
        while (_batches.TryDequeue(out var batch))
        {
            try { ApplyBatch(batch); }
            catch (Exception e) { failure ??= ExceptionDispatchInfo.Capture(e); }
        }
        _isApplying = false;
        failure?.Throw();
    }

    private void ApplyBatch(string json)
    {
        if (string.IsNullOrWhiteSpace(json))
        {
            return;
        }

        using var doc = JsonDocument.Parse(json);
        if (!doc.RootElement.TryGetProperty("mutations", out var mutations) ||
            mutations.ValueKind != JsonValueKind.Array)
        {
            return;
        }
        if (doc.RootElement.TryGetProperty("keyWasHandled", out var handled) && handled.ValueKind == JsonValueKind.True) KeyWasHandled = true;
        // Most state changes that touch no widget still send a batch. Nothing in the tree changed,
        // so the renderer's pass over all of it has nothing to do.
        if (mutations.GetArrayLength() == 0) return;
        BatchAnimationName = doc.RootElement.TryGetProperty("animationName", out var anim) && anim.ValueKind == JsonValueKind.String
            ? anim.GetString()
            : null;
        BatchStarting?.Invoke();

        foreach (var item in mutations.EnumerateArray())
        {
            var op = item.GetProperty("op").GetString();
            switch (op)
            {
                case "create":
                {
                    var handle = item.GetProperty("handle").GetUInt64();
                    var widget = ParseWidget(handle, item.GetProperty("widget"), Array.Empty<ulong>());
                    _nodes[handle] = widget;
                    NodeCreated?.Invoke(widget);
                    break;
                }
                case "update":
                {
                    var handle = item.GetProperty("handle").GetUInt64();
                    var existingChildren = _nodes.TryGetValue(handle, out var prev)
                        ? prev.SafeChildren
                        : Array.Empty<ulong>();
                    var widget = ParseWidget(handle, item.GetProperty("widget"), existingChildren);
                    if (GetBool(item, "keepsImageData") == true) widget = widget with { ImageDataBase64 = prev?.ImageDataBase64 };
                    _nodes[handle] = widget;
                    NodeUpdated?.Invoke(widget);
                    break;
                }
                case "destroy":
                {
                    var handle = item.GetProperty("handle").GetUInt64();
                    _nodes.Remove(handle);
                    NodeDestroyed?.Invoke(handle);
                    break;
                }
                case "setChildren":
                {
                    var parent = item.GetProperty("handle").GetUInt64();
                    var list = new List<ulong>();
                    if (item.TryGetProperty("children", out var arr) && arr.ValueKind == JsonValueKind.Array)
                    {
                        foreach (var el in arr.EnumerateArray())
                        {
                            list.Add(el.GetUInt64());
                        }
                    }
                    if (_nodes.TryGetValue(parent, out var existing))
                    {
                        _nodes[parent] = existing with { Children = list };
                    }
                    ChildrenChanged?.Invoke(parent, list);
                    break;
                }
                case "setRoot":
                {
                    ulong? nextRoot = null;
                    if (item.TryGetProperty("handle", out var handleEl) &&
                        handleEl.ValueKind == JsonValueKind.Number)
                    {
                        nextRoot = handleEl.GetUInt64();
                    }
                    RootHandle = nextRoot;
                    RootChanged?.Invoke(nextRoot);
                    break;
                }
                case "preferredColorScheme":
                    PreferredColorScheme = GetString(item, "text");
                    PreferredColorSchemeChanged?.Invoke(PreferredColorScheme);
                    break;
                case "scrollIntoView":
                    ScrollRequested?.Invoke(
                        item.GetProperty("handle").GetUInt64(), GetDouble(item, "anchorX"), GetDouble(item, "anchorY"),
                        item.TryGetProperty("onlyClosest", out var only) && only.GetBoolean());
                    break;
            }
        }

        BatchApplied?.Invoke();
        BatchAnimationName = null;
    }

    private static TepWinUIWidgetNode ParseWidget(ulong handle, JsonElement el, IReadOnlyList<ulong> existingChildren)
    {
        TepWinUIInsets? InsetsOf(string name) =>
            el.TryGetProperty(name, out var insets) && insets.ValueKind == JsonValueKind.Object
                ? new TepWinUIInsets(
                    GetDouble(insets, "left") ?? 0,
                    GetDouble(insets, "top") ?? 0,
                    GetDouble(insets, "right") ?? 0,
                    GetDouble(insets, "bottom") ?? 0)
                : null;
        var padding = InsetsOf("padding");
        var nativeViewData = el.TryGetProperty("nativeViewData", out var dataEl) && dataEl.ValueKind == JsonValueKind.Object
            ? dataEl.EnumerateObject().ToDictionary(entry => entry.Name, entry => entry.Value.GetString() ?? string.Empty)
            : null;

        IReadOnlyList<TepWinUIGradientStop>? gradientStops = null;
        if (el.TryGetProperty("gradientStops", out var stopsEl) && stopsEl.ValueKind == JsonValueKind.Array)
        {
            var stops = new List<TepWinUIGradientStop>();
            foreach (var s in stopsEl.EnumerateArray())
            {
                if (GetString(s, "colorHex") is string hex)
                {
                    stops.Add(new TepWinUIGradientStop(hex, GetDouble(s, "location") ?? 0.0));
                }
            }
            gradientStops = stops;
        }

        TepWinUISliderDetails? sliderDetails = null;
        if (el.TryGetProperty("sliderDetails", out var sliderEl) && sliderEl.ValueKind == JsonValueKind.Object)
        {
            sliderDetails = new TepWinUISliderDetails(
                sliderEl.TryGetProperty("ticks", out var ticksEl) && ticksEl.ValueKind == JsonValueKind.Array
                    ? ticksEl.EnumerateArray().Select(t => new TepWinUISliderTick(GetDouble(t, "value") ?? 0, GetString(t, "label"))).ToList()
                    : [],
                GetDouble(sliderEl, "neutralValue"),
                GetDouble(sliderEl, "enabledLower"),
                GetDouble(sliderEl, "enabledUpper"),
                GetBool(sliderEl, "hidesThumb") ?? false);
        }

        IReadOnlyList<TepWinUITextRun>? textRuns = null;
        if (el.TryGetProperty("textRuns", out var runsEl) && runsEl.ValueKind == JsonValueKind.Array && runsEl.GetArrayLength() > 0)
        {
            textRuns = runsEl.EnumerateArray().Select(run => new TepWinUITextRun(
                GetString(run, "text") ?? string.Empty,
                GetDouble(run, "fontSize"),
                GetString(run, "fluentFontWeight"),
                GetBool(run, "isItalic"),
                GetBool(run, "isMonospaced") ?? false,
                GetString(run, "foregroundHex"),
                GetString(run, "backgroundHex"),
                GetBool(run, "isUnderlined") ?? false,
                GetBool(run, "isStruckThrough") ?? false,
                GetDouble(run, "tracking"),
                GetString(run, "link"),
                GetString(run, "fluentIcon"),
                GetString(run, "fluentGlyph"),
                GetString(run, "imageName"),
                GetDouble(run, "imageWidth"),
                GetDouble(run, "imageHeight"),
                GetBool(run, "fontSizeIsFixed") ?? false,
                GetString(run, "fluentFontFamily"),
                GetString(run, "fluentFontStretch"),
                run.TryGetProperty("paint", out var paint) && paint.ValueKind == JsonValueKind.Object ? paint.GetRawText() : null,
                run.TryGetProperty("paintStops", out var stops) && stops.ValueKind == JsonValueKind.Array ? stops.GetRawText() : null,
                GetDouble(run, "baselineOffset") ?? 0,
                GetString(run, "smallCaps"),
                GetString(run, "language"))).ToList();
        }

        string? canvasCommandsJson = null;
        if (el.TryGetProperty("canvasCommands", out var cmdsEl) && cmdsEl.ValueKind == JsonValueKind.Array)
        {
            canvasCommandsJson = cmdsEl.GetRawText();
        }

        return new TepWinUIWidgetNode(
            Handle: handle,
            Kind: GetString(el, "kind") ?? "group",
            NativeControl: GetString(el, "nativeControl") ?? string.Empty,
            Text: GetString(el, "text"),
            Title: GetString(el, "title"),
            Placeholder: GetString(el, "placeholder"),
            Subtitle: GetString(el, "subtitle"),
            FluentGlyph: GetString(el, "fluentGlyph"),
            FluentIcon: GetString(el, "fluentIcon"),
            IsOn: GetBool(el, "isOn") ?? false,
            IsOpaque: GetBool(el, "isOn"),
            HasDoubleValue: GetBool(el, "hasDoubleValue") ?? (GetDouble(el, "doubleValue") is not null),
            DoubleValue: GetDouble(el, "doubleValue") ?? 0.0,
            RangeLower: GetDouble(el, "rangeLower") ?? 0.0,
            GradientStartX: GetDouble(el, "gradientStartX"),
            GradientStartY: GetDouble(el, "gradientStartY"),
            GradientEndX: GetDouble(el, "gradientEndX"),
            GradientEndY: GetDouble(el, "gradientEndY"),
            ShadowHex: GetString(el, "shadowHex"),
            ShadowRadius: GetDouble(el, "shadowRadius"),
            ShadowX: GetDouble(el, "shadowX") ?? 0,
            ShadowY: GetDouble(el, "shadowY") ?? 0,
            RangeUpper: GetDouble(el, "rangeUpper") ?? 1.0,
            LeastValue: GetDouble(el, "rangeLower"),
            LargestValue: GetDouble(el, "rangeUpper"),
            StepValue: GetDouble(el, "stepValue") ?? 0,
            SliderDetails: sliderDetails,
            UrlString: GetString(el, "urlString"),
            IsExpanded: GetBool(el, "isExpanded") ?? true,
            MenuIndicatorHidden: GetBool(el, "menuIndicatorHidden") ?? false,
            ScrollIndicatorsHidden: GetBool(el, "scrollIndicatorsHidden") ?? false,
            ScrollDisabled: GetBool(el, "scrollDisabled") ?? false,
            ScrollSnap: GetString(el, "scrollSnap"),
            ScrollSnapX: GetDouble(el, "scrollSnapX"),
            ScrollSnapY: GetDouble(el, "scrollSnapY"),
            ScrollSnapsByOne: GetBool(el, "scrollSnapsByOne") ?? false,
            ScrollLocksAxis: GetBool(el, "scrollLocksAxis") ?? false,
            ScrollBarFlashes: GetInt(el, "scrollBarFlashes") ?? 0,
            IsScrollTargetLayout: GetBool(el, "isScrollTargetLayout") ?? false,
            SectionHasHeaderView: GetBool(el, "sectionHasHeaderView") ?? false,
            SectionHasFooterView: GetBool(el, "sectionHasFooterView") ?? false,
            IsCollapsible: GetBool(el, "isCollapsible") ?? false,
            ButtonRole: GetString(el, "buttonRole"),
            FluentButtonStyle: GetString(el, "fluentButtonStyle"),
            Spacing: GetDouble(el, "spacing") ?? 8.0,
            HorizontalAlignment: GetString(el, "horizontalAlignment"),
            VerticalAlignment: GetString(el, "verticalAlignment"),
            GestureKind: GetString(el, "gestureKind"),
            GestureGoesFirst: GetBool(el, "gestureGoesFirst") ?? false,
            FillsWhenOpened: GetBool(el, "fillsWhenOpened") ?? false,
            MeasuresIdealHeight: GetBool(el, "measuresIdealHeight") ?? false,
            IgnoresChildMinSize: GetBool(el, "ignoresChildMinSize") ?? false,
            PlacedHeight: GetDouble(el, "placedHeight"),
            AskedSizes: TepAskedSizes.Parse(el),
            LayoutHeights: TepLayoutHeights.Parse(el),
            ReportsPosition: GetBool(el, "reportsPosition") ?? false,
            LazyRows: TepLazyRows.Parse(el),
            SectionPart: GetString(el, "sectionPart"),
            MinLength: GetDouble(el, "minLength"),
            NativeViewType: GetString(el, "nativeViewType"),
            NativeViewData: nativeViewData,
            Padding: padding,
            PaddingInsideBackground: GetBool(el, "paddingInsideBackground") ?? false,
            PaddingInsideFrame: GetBool(el, "paddingInsideFrame") ?? false,
            FrameHorizontalAlignment: GetString(el, "frameHorizontalAlignment"),
            FrameVerticalAlignment: GetString(el, "frameVerticalAlignment"),
            ToolbarPlacement: GetString(el, "toolbarPlacement"),
            CommandMenuRole: GetString(el, "commandMenuRole"),
            ExtraGlyph: GetString(el, "extraGlyph"),
            ExtraOpensWindow: GetBool(el, "extraOpensWindow") ?? false,
            AnimationName: GetString(el, "animationName"),
            TransitionName: GetString(el, "transitionName"),
            DragPayload: GetString(el, "dragPayload"),
            AcceptsDrop: GetBool(el, "acceptsDrop") ?? false,
            IsMovable: GetBool(el, "isMovable") ?? false,
            RowDrop: GetString(el, "rowDrop"),
            ListRowIndex: GetInt(el, "listRowIndex"),
            ListRowIsSelected: GetBool(el, "listRowIsSelected") ?? false,
            SelectsSeveral: GetBool(el, "selectsSeveral") ?? false,
            PickerStyle: GetString(el, "pickerStyle"),
            TextFieldStyle: GetString(el, "textFieldStyle"),
            ListStyle: GetString(el, "listStyle"),
            TintHex: GetString(el, "tintHex"),
            BadgeText: GetString(el, "badgeText"),
            ImageName: GetString(el, "imageName"),
            ImageResizable: GetBool(el, "imageResizable") ?? false,
            ImageContentMode: GetString(el, "imageContentMode"),
            ImageResizing: TepImageResizing.Parse(el),
            ImageIsSharp: GetBool(el, "imageIsSharp") ?? false,
            IsTemplateImage: GetBool(el, "isTemplateImage") ?? false,
            Width: GetDouble(el, "width"),
            Height: GetDouble(el, "height"),
            MinWidth: GetDouble(el, "minWidth"),
            IdealWidth: GetDouble(el, "idealWidth"),
            MaxWidth: GetDouble(el, "maxWidth"),
            MinHeight: GetDouble(el, "minHeight"),
            IdealHeight: GetDouble(el, "idealHeight"),
            MaxHeight: GetDouble(el, "maxHeight"),
            FillMaxWidth: GetBool(el, "fillMaxWidth") ?? false,
            FillMaxHeight: GetBool(el, "fillMaxHeight") ?? false,
            TextAlignment: GetString(el, "textAlignment"),
            ScrollAxes: GetString(el, "scrollAxes"),
            ScrollAnchorX: GetDouble(el, "scrollAnchorX"),
            ScrollAnchorY: GetDouble(el, "scrollAnchorY"),
            ScrollSizeAnchorX: GetDouble(el, "scrollSizeAnchorX"),
            ScrollSizeAnchorY: GetDouble(el, "scrollSizeAnchorY"),
            ScrollAlignmentX: GetDouble(el, "scrollAlignmentX"),
            ScrollAlignmentY: GetDouble(el, "scrollAlignmentY"),
            FontSize: GetDouble(el, "fontSize"),
            IsFontSizeFixed: GetBool(el, "fontSizeIsFixed") ?? false,
            FluentFontWeight: GetString(el, "fluentFontWeight"),
            FluentFontFamily: GetString(el, "fluentFontFamily"),
            FluentFontStretch: GetString(el, "fluentFontStretch"),
            SmallCaps: GetString(el, "smallCaps"),
            IsMonospacedDigit: GetBool(el, "isMonospacedDigit") ?? false,
            IsItalic: GetBool(el, "isItalic") ?? false,
            LabelsHidden: GetBool(el, "labelsHidden") ?? false,
            LineLimit: GetInt(el, "lineLimit"),
            MinLines: GetInt(el, "minLines"),
            IsMultiline: GetBool(el, "isMultiline") ?? false,
            ReturnSubmits: GetBool(el, "returnSubmits") ?? false,
            MinimumScaleFactor: GetDouble(el, "minimumScaleFactor"),
            TruncationMode: GetString(el, "truncationMode"),
            LineSpacing: GetDouble(el, "lineSpacing"),
            Tracking: GetDouble(el, "tracking"),
            ForegroundHex: GetString(el, "foregroundHex"),
            BackgroundHex: GetString(el, "backgroundHex"),
            FillHex: GetString(el, "fillHex"),
            BorderHex: GetString(el, "borderHex"),
            BorderWidth: GetDouble(el, "borderWidth"),
            ShapeKind: GetString(el, "shapeKind"),
            StrokeHex: GetString(el, "strokeHex"),
            StrokeWidth: GetDouble(el, "strokeWidth"),
            CornerRadius: GetDouble(el, "cornerRadius"),
            Opacity: GetDouble(el, "opacity") ?? 1.0,
            IsDisabled: GetBool(el, "isDisabled") ?? false,
            IsTextSelectable: GetBool(el, "isTextSelectable") ?? false,
            ControlSize: GetString(el, "controlSize"),
            IsClipped: GetBool(el, "isClipped") ?? false,
            IsHeading: GetBool(el, "isHeading") ?? false,
            HeadingLevel: GetInt(el, "headingLevel"),
            LayoutDirection: GetString(el, "layoutDirection"),
            ControlName: GetString(el, "controlName"),
            PointerStyle: GetString(el, "pointerStyle"),
            CompactColumn: GetInt(el, "compactColumn"),
            ReadsOnlyItsLabel: GetBool(el, "readsOnlyItsLabel") ?? false,
            CombinesChildren: GetBool(el, "combinesChildren") ?? false,
            IsFocused: GetBool(el, "isFocused") ?? false,
            HasFocusState: GetBool(el, "isFocused") is not null,
            IsFocusable: GetBool(el, "isFocusable") ?? false,
            TakesFocusOnClick: GetBool(el, "takesFocusOnClick") ?? false,
            HidesFocusEffect: GetBool(el, "hidesFocusEffect") ?? false,
            TracksPresses: GetBool(el, "tracksPresses") ?? false,
            IsSelected: GetBool(el, "isSelected") ?? false,
            NavigationTitle: GetString(el, "navigationTitle"),
            TitleAlignment: GetString(el, "titleAlignment"),
            IsSearchMinimized: GetBool(el, "isSearchMinimized") == true,
            CanGoBack: GetBool(el, "canGoBack") ?? false,
            NavigationDepth: GetInt(el, "navigationDepth") ?? 0,
            GridColumnCount: GetInt(el, "gridColumnCount"),
            AcceleratorKey: GetString(el, "acceleratorKey"),
            AcceleratorModifiers: GetStringList(el, "acceleratorModifiers"),
            TooltipText: GetString(el, "tooltipText"),
            AutomationName: GetString(el, "automationName"),
            AccessibilityHint: GetString(el, "accessibilityHint"),
            AccessibilityIdentifier: GetString(el, "accessibilityIdentifier"),
            AccessibilityValue: GetString(el, "accessibilityValue"),
            AccessibilityHidden: GetBool(el, "accessibilityHidden") ?? false,
            AccessibilityActions: GetStringList(el, "accessibilityActions"),
            AccessibilitySortPriority: GetDouble(el, "accessibilitySortPriority"),
            AllowsHitTesting: GetBool(el, "allowsHitTesting") ?? true,
            ColumnTitles: GetStringList(el, "columnTitles"),
            GridColumnSpecs: GetStringList(el, "gridColumnSpecs"),
            GridHorizontalSpacing: GetDouble(el, "gridHorizontalSpacing"),
            SortColumnIndex: GetInt(el, "sortColumnIndex"),
            TableColumnWidths: GetList(el, "tableColumnWidths", v => v.ValueKind == JsonValueKind.Number ? v.GetDouble() : (double?)null),
            TableColumnMinWidths: GetList(el, "tableColumnMinWidths", v => v.ValueKind == JsonValueKind.Number ? v.GetDouble() : (double?)null),
            TableColumnIDs: GetStringList(el, "tableColumnIDs"),
            TableColumnTitles: GetStringList(el, "tableColumnTitles"),
            TableColumnShown: GetList(el, "tableColumnShown", v => v.ValueKind is JsonValueKind.True or JsonValueKind.False ? v.GetBoolean() : (bool?)null),
            TableSelectionMode: GetString(el, "tableSelectionMode"),
            TotalRowCount: GetInt(el, "totalRowCount"),
            VisibleRowStart: GetInt(el, "visibleRowStart"),
            VisibleRowEnd: GetInt(el, "visibleRowEnd"),
            SortAscending: GetBool(el, "sortAscending"),
            Options: GetStringList(el, "options"),
            TabGlyphs: GetStringList(el, "tabGlyphs"),
            TabFluentIcons: GetStringList(el, "tabFluentIcons"),
            TabViewStyle: GetString(el, "tabViewStyle"),
            TabBadges: GetStringList(el, "tabBadges"),
            TabSections: GetStringList(el, "tabSections"),
            TabParts: GetStringList(el, "tabParts"),
            PrefersTabSidebar: GetBool(el, "prefersTabSidebar") == true,
            PageDots: GetString(el, "pageDots"),
            // Radio buttons can show that nothing is selected yet.
            SelectedIndex: GetInt(el, "selectedIndex") ?? (GetString(el, "pickerStyle") == "inline" ? -1 : 0),
            IsPresented: GetBool(el, "isPresented") ?? false,
            CoversWindow: GetBool(el, "coversWindow") ?? false,
            ConfirmsDismissal: GetBool(el, "confirmsDismissal") ?? false,
            IsAboveSheets: GetBool(el, "isAboveSheets") ?? false,
            PreferredColorScheme: GetString(el, "preferredColorScheme"),
            AlertTitle: GetString(el, "alertTitle"),
            AlertMessage: GetString(el, "alertMessage"),
            GradientStops: gradientStops,
            TextRuns: textRuns,
            ShowsTextRuns: GetBool(el, "showsTextRuns") ?? false,
            TextSelection: el.TryGetProperty("textSelection", out var selectionEl) && selectionEl.ValueKind == JsonValueKind.Array
                ? selectionEl.EnumerateArray().Select(offset => offset.GetInt32()).ToList() : null,
            CanvasCommandsJson: canvasCommandsJson,
            CanvasColors: GetStringList(el, "canvasColors"),
            ImageDataBase64: GetString(el, "imageDataBase64"),
            ImagePixels: TepImagePixels.From(el),
            ImagePointWidth: GetDouble(el, "imagePointWidth"),
            ImagePointHeight: GetDouble(el, "imagePointHeight"),
            Children: existingChildren,
            ToggleStyle: GetString(el, "toggleStyle"),
            AspectRatio: GetDouble(el, "aspectRatio"),
            AspectRatioContentMode: GetString(el, "aspectRatioContentMode"),
            FixedSizeHorizontal: GetBool(el, "fixedSizeHorizontal") ?? false,
            FixedSizeVertical: GetBool(el, "fixedSizeVertical") ?? false,
            RotationDegrees: GetDouble(el, "rotationDegrees"),
            RotationX: GetDouble(el, "rotationX"),
            RotationY: GetDouble(el, "rotationY"),
            AnchorX: GetDouble(el, "anchorX"),
            AnchorY: GetDouble(el, "anchorY"),
            ScaleX: GetDouble(el, "scaleX"),
            ScaleY: GetDouble(el, "scaleY"),
            OffsetX: GetDouble(el, "offsetX"),
            OffsetY: GetDouble(el, "offsetY"),
            ShiftX: GetDouble(el, "shiftX"),
            ShiftY: GetDouble(el, "shiftY"),
            Collapses: GetString(el, "collapses"),
            Projection: GetList(el, "projection", v => v.ValueKind == JsonValueKind.Number ? v.GetDouble() : (double?)null),
            ColorMatrix: GetList(el, "colorMatrix", v => v.ValueKind == JsonValueKind.Number ? v.GetDouble() : (double?)null),
            ClipPathJson: el.TryGetProperty("clipPath", out var clipPath) && clipPath.ValueKind == JsonValueKind.Array ? clipPath.GetRawText() : null,
            BlendMode: GetString(el, "blendMode"),
            IsMask: GetBool(el, "isMask") ?? false,
            WebHTML: GetString(el, "webHTML"),
            WebBaseURL: GetString(el, "webBaseURL"),
            WebJavaScriptEnabled: GetBool(el, "webJavaScriptEnabled") ?? true,
            LayoutPriority: GetDouble(el, "layoutPriority"),
            IgnoresSafeArea: GetBool(el, "ignoresSafeArea") ?? false,
            IgnoresTopSafeArea: GetBool(el, "ignoresTopSafeArea") ?? false,
            HidesWindowToolbar: GetBool(el, "hidesWindowToolbar") ?? false,
            WindowTabs: TepWinUIWindowTabs.From(el),
            ProgressViewStyle: GetString(el, "progressViewStyle"),
            BlurRadius: GetDouble(el, "blurRadius"),
            GlassEffect: GetBool(el, "glassEffect") ?? false,
            ColumnVisibility: GetString(el, "columnVisibility"),
            RemovesSidebarToggle: GetBool(el, "removesSidebarToggle") ?? false,
            SidebarWidth: GetDouble(el, "sidebarWidth"),
            ListRowInsets: InsetsOf("listRowInsets"),
            GridCellColumns: Math.Max(1, (int)(GetDouble(el, "gridCellColumns") ?? 1)),
            GridColumnAlignment: GetString(el, "gridColumnAlignment"),
            GridCellAnchorX: GetDouble(el, "gridCellAnchorX"),
            GridCellAnchorY: GetDouble(el, "gridCellAnchorY"),
            GridCellUnsizedHorizontally: GetBool(el, "gridCellUnsizedHorizontally") ?? false,
            GridCellUnsizedVertically: GetBool(el, "gridCellUnsizedVertically") ?? false,
            ImageScale: GetDouble(el, "imageScale"),
            NavigationSubtitle: GetString(el, "navigationSubtitle"),
            HidesBackButton: GetBool(el, "hidesBackButton"),
            BarBackgroundHex: GetString(el, "barBackgroundHex"),
            BarColorScheme: GetString(el, "barColorScheme"),
            BarForegroundHex: GetString(el, "barForegroundHex"),
            HidesTabBar: GetBool(el, "hidesTabBar") ?? false,
            HidesBottomBar: GetBool(el, "hidesBottomBar") ?? false,
            ReportsSize: GetBool(el, "reportsSize") ?? false,
            ScrollShowsOverflow: GetBool(el, "scrollShowsOverflow") ?? false,
            KeepsMenuOpen: GetBool(el, "keepsMenuOpen") ?? false,
            AlignsByWriting: GetBool(el, "alignsByWriting") ?? false,
            BadgeProminence: GetString(el, "badgeProminence"),
            HasRadiosInRow: GetBool(el, "hasRadiosInRow") ?? false,
            ShowsCalendar: GetBool(el, "showsCalendar") ?? false,
            HidesScrollBackground: GetBool(el, "hidesScrollBackground") ?? false,
            SheetBackgroundHex: GetString(el, "sheetBackgroundHex"),
            SheetCornerRadius: GetDouble(el, "sheetCornerRadius"),
            SheetHeight: GetDouble(el, "sheetHeight"),
            SheetSize: GetString(el, "sheetSize"),
            InteractiveDismissDisabled: GetBool(el, "interactiveDismissDisabled") ?? false,
            ButtonBorderShape: GetString(el, "buttonBorderShape"),
            ListRowBackgroundHex: GetString(el, "listRowBackgroundHex"),
            AlternatesRows: GetBool(el, "alternatesRows") ?? false,
            MinListRowHeight: GetDouble(el, "minListRowHeight"),
            ListRowSpacing: GetDouble(el, "listRowSpacing"),
            ListSectionSpacing: GetDouble(el, "listSectionSpacing"),
            HidesColumnHeaders: GetBool(el, "hidesColumnHeaders") ?? false,
            IsBordered: GetBool(el, "isBordered") ?? false,
            SplitColumns: GetString(el, "splitColumns"),
            ContentColumnWidth: GetDouble(el, "contentColumnWidth"),
            StackSizedBy: GetString(el, "stackSizedBy"),
            WindowSceneID: GetString(el, "windowSceneID"),
            MatchedGeometryID: GetString(el, "matchedGeometryID"),
            ZoomSourceID: GetString(el, "zoomSourceID"),
            ZoomPageID: GetString(el, "zoomPageID")
        );
    }

    private static string? GetString(JsonElement el, string name) =>
        el.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.String ? v.GetString() : null;

    private static bool? GetBool(JsonElement el, string name) =>
        el.TryGetProperty(name, out var v) && (v.ValueKind == JsonValueKind.True || v.ValueKind == JsonValueKind.False)
            ? v.GetBoolean()
            : null;

    private static double? GetDouble(JsonElement el, string name) =>
        el.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.Number ? v.GetDouble() : null;

    private static int? GetInt(JsonElement el, string name) =>
        el.TryGetProperty(name, out var v) && v.ValueKind == JsonValueKind.Number ? v.GetInt32() : null;

    private static IReadOnlyList<T>? GetList<T>(JsonElement el, string name, Func<JsonElement, T?> read) where T : struct
    {
        if (!el.TryGetProperty(name, out var arr) || arr.ValueKind != JsonValueKind.Array) return null;
        var list = new List<T>();
        foreach (var item in arr.EnumerateArray())
        {
            if (read(item) is T value) list.Add(value);
        }
        return list;
    }

    private static IReadOnlyList<string>? GetStringList(JsonElement el, string name)
    {
        if (!el.TryGetProperty(name, out var arr) || arr.ValueKind != JsonValueKind.Array)
        {
            return null;
        }
        var list = new List<string>();
        foreach (var item in arr.EnumerateArray())
        {
            if (item.ValueKind == JsonValueKind.String && item.GetString() is string s)
            {
                list.Add(s);
            }
        }
        return list;
    }
}
