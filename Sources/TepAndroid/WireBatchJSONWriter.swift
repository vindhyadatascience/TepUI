import Foundation
import TepCore

/// Writes what the Kotlin host gets, straight as JSON: a widget has more than 200 fields and says few of them.
///
/// `WireMutationBatch` and what is in it say what each field means. Tests read the JSON with them.
@MainActor
struct WireBatchJSONWriter {
    private var bytes: [UInt8]
    private let fallbackEncoder: JSONEncoder

    init(capacity: Int, fallbackEncoder: JSONEncoder) {
        self.bytes = []
        self.bytes.reserveCapacity(capacity)
        self.fallbackEncoder = fallbackEncoder
    }

    mutating func encodeBatch(
        abiVersion: UInt32,
        mutations: [ComposeMutation],
        sentPictures: inout [WidgetHandle: Data],
        animationName: String?,
        wantsFrames: Bool?
    ) throws -> Data {
        bytes.append(UInt8(ascii: "{"))
        appendRaw("\"abiVersion\":")
        appendUInt64(UInt64(abiVersion))
        if let animationName {
            appendRaw(",\"animationName\":")
            appendQuotedString(animationName)
        }
        if let wantsFrames {
            appendRaw(",\"wantsFrames\":")
            appendBool(wantsFrames)
        }
        appendRaw(",\"mutations\":[")
        for (index, mutation) in mutations.enumerated() {
            if index > 0 { bytes.append(UInt8(ascii: ",")) }
            try appendMutation(mutation, sentPictures: &sentPictures)
        }
        appendRaw("]}")
        return Data(bytes)
    }

    // MARK: - Mutation Encoding

    private mutating func appendMutation(
        _ mutation: ComposeMutation,
        sentPictures: inout [WidgetHandle: Data]
    ) throws {
        bytes.append(UInt8(ascii: "{"))
        switch mutation {
        case .create(let handle, let descriptor):
            sentPictures[handle] = descriptor.properties.imageData
            appendRaw("\"op\":\"create\",\"handle\":")
            appendUInt64(handle.rawValue)
            appendRaw(",\"widget\":")
            try appendWidget(descriptor, omitImageData: false)

        case .update(let handle, let descriptor):
            let omitImage: Bool
            if let picture = descriptor.properties.imageData, picture == sentPictures[handle] {
                omitImage = true
            } else {
                omitImage = false
                sentPictures[handle] = descriptor.properties.imageData
            }
            appendRaw("\"op\":\"update\",\"handle\":")
            appendUInt64(handle.rawValue)
            if omitImage {
                appendRaw(",\"boolValue\":true")
            }
            appendRaw(",\"widget\":")
            try appendWidget(descriptor, omitImageData: omitImage)

        case .destroy(let handle):
            sentPictures[handle] = nil
            appendRaw("\"op\":\"destroy\",\"handle\":")
            appendUInt64(handle.rawValue)

        case .setChildren(let parent, let children):
            appendRaw("\"op\":\"setChildren\",\"handle\":")
            appendUInt64(parent.rawValue)
            appendRaw(",\"children\":[")
            for (i, child) in children.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                appendUInt64(child.rawValue)
            }
            bytes.append(UInt8(ascii: "]"))

        case .setRoot(let handle):
            appendRaw("\"op\":\"setRoot\"")
            if let handle {
                appendRaw(",\"handle\":")
                appendUInt64(handle.rawValue)
            }

        case .scrollIntoView(let handle, let anchor, let onlyClosest):
            appendRaw("\"op\":\"scrollIntoView\",\"handle\":")
            appendUInt64(handle.rawValue)
            if onlyClosest { appendRaw(",\"onlyClosest\":true") }
            if let anchor {
                appendDoubleField("anchorX", Double(anchor.x))
                appendDoubleField("anchorY", Double(anchor.y))
            }

        case .stopScroll(let handle, let place):
            appendRaw("\"op\":\"stopScroll\",\"handle\":")
            appendUInt64(handle.rawValue)
            appendDoubleField("anchorX", Double(place.x))
            appendDoubleField("anchorY", Double(place.y))

        case .openURL(let text):
            appendRaw("\"op\":\"openURL\",\"text\":")
            appendQuotedString(text)

        case .share(let text, let files):
            appendRaw("\"op\":\"share\",\"text\":")
            appendQuotedString(text)
            if !files.isEmpty {
                appendStringArrayField("shared", files)
            }

        case .sceneState(let text):
            appendRaw("\"op\":\"sceneState\",\"text\":")
            appendQuotedString(text)

        case .copyText(let text, let imageFile):
            appendRaw("\"op\":\"copyText\",\"text\":")
            appendQuotedString(text)
            if let imageFile { appendStringField("payload", imageFile) }

        case .copyLocalText(let text):
            appendRaw("\"op\":\"copyLocalText\",\"text\":")
            appendQuotedString(text)

        case .expireClipboard(let milliseconds):
            appendRaw("\"op\":\"expireClipboard\",\"text\":\"")
            appendInt(milliseconds)
            bytes.append(UInt8(ascii: "\""))

        case .keyHandled:
            appendRaw("\"op\":\"keyHandled\"")

        case .dragBegins(let text, let picture):
            appendRaw("\"op\":\"dragBegins\"")
            if let text { appendStringField("text", text) }
            if let picture { try appendEncodableField("dragPicture", picture) }

        case .requestFiles(let request):
            appendRaw("\"op\":\"requestFiles\"")
            try appendEncodableField("files", request)

        case .openWindow(let sceneID, let payload, let isNew):
            appendRaw("\"op\":\"openWindow\",\"text\":")
            appendQuotedString(sceneID)
            if let payload { appendStringField("payload", payload) }
            if isNew { appendRaw(",\"boolValue\":true") }

        case .sound(let request):
            appendRaw("\"op\":\"sound\"")
            try appendEncodableField("sound", WireSound(request))

        case .notification(let command):
            appendRaw("\"op\":\"notification\"")
            try appendEncodableField("notification", command)

        case .location(let command):
            appendRaw("\"op\":\"location\"")
            try appendEncodableField("location", command)

        case .announce(let text):
            appendRaw("\"op\":\"announce\",\"text\":")
            appendQuotedString(text)

        case .haptic(let kind):
            appendRaw("\"op\":\"haptic\",\"text\":")
            appendQuotedString(kind)

        case .finish:
            appendRaw("\"op\":\"finish\"")

        case .present:
            appendRaw("\"op\":\"present\"")

        case .preferredColorScheme(let scheme):
            appendRaw("\"op\":\"preferredColorScheme\"")
            if let scheme { appendStringField("text", scheme.rawValue) }

        case .pageTitle(let title):
            appendRaw("\"op\":\"pageTitle\"")
            if let title { appendStringField("text", title) }

        case .rightToLeft:
            appendRaw("\"op\":\"rightToLeft\"")

        case .setFullscreen(let enabled):
            appendRaw("\"op\":\"setFullscreen\",\"boolValue\":")
            appendBool(enabled)

        case .keepScreenOn(let enabled):
            appendRaw("\"op\":\"keepScreenOn\",\"boolValue\":")
            appendBool(enabled)
        }
        bytes.append(UInt8(ascii: "}"))
    }

    // MARK: - Widget Payload Encoding

    private mutating func appendWidget(_ descriptor: WidgetDescriptor, omitImageData: Bool) throws {
        bytes.append(UInt8(ascii: "{"))
        appendRaw("\"kind\":")
        appendQuotedString(descriptor.kind.rawValue)

        let p = descriptor.properties.values
        if let v = p.text { appendStringField("text", v) }
        if let runs = p.textRuns { try appendTextRunsField("textRuns", runs) }
        if let v = p.title { appendStringField("title", v) }
        if let v = p.placeholder { appendStringField("placeholder", v) }
        if let v = p.subtitle { appendStringField("subtitle", v) }
        if let v = p.systemImage { appendStringField("materialIcon", SemanticSymbol.lookup(v).materialIconSpec) }
        if let v = p.isOn { appendBoolField("isOn", v) }
        if let v = p.doubleValue {
            appendRaw(",\"hasDoubleValue\":true")
            appendDoubleField("doubleValue", v)
        }
        if let v = p.rangeLower { appendDoubleField("rangeLower", v) }
        if let v = p.rangeUpper { appendDoubleField("rangeUpper", v) }
        if let v = p.stepValue { appendDoubleField("stepValue", v) }
        if let v = p.sliderDetails { try appendEncodableField("sliderDetails", v) }
        if let v = p.urlString { appendStringField("urlString", v) }
        if let v = p.isExpanded { appendBoolField("isExpanded", v) }
        if let v = p.buttonRole { appendStringField("buttonRole", v) }
        if let v = p.buttonStyleName { appendStringField("buttonStyle", v) }
        if let v = p.minimumScaleFactor, v > 0 && v < 1 { appendDoubleField("minimumScaleFactor", v) }
        if let v = p.submitLabel { appendStringField("submitLabel", v.rawValue) }
        if let v = p.isTextSelectable { appendBoolField("isTextSelectable", v) }
        if let v = p.interactiveDismissDisabled { appendBoolField("interactiveDismissDisabled", v) }
        if let v = p.scrollDismissesKeyboard { appendStringField("scrollDismissesKeyboard", v.rawValue) }
        if let v = p.scrollDisabled { appendBoolField("scrollDisabled", v) }
        if let v = p.textContentType { appendStringField("textContentType", v) }
        if let v = p.listRowBackground { appendRGBAField("listRowBackground", v) }
        if let v = p.listRowInsets { appendInsetsField("listRowInsets", v) }
        if let v = p.listRowIndex { appendIntField("listRowIndex", v) }
        if let v = p.listRowIsSelected { appendBoolField("listRowIsSelected", v) }
        if let v = p.navigationBarHidden { appendBoolField("navigationBarHidden", v) }
        if let v = p.hidesWindowToolbar { appendBoolField("hidesWindowToolbar", v) }
        if let v = p.hidesBackButton { appendBoolField("hidesBackButton", v) }
        if let v = p.hidesColumnHeaders { appendBoolField("hidesColumnHeaders", v) }
        if let v = p.listSectionSpacing { appendDoubleField("listSectionSpacing", v) }
        if let v = p.minListRowHeight { appendDoubleField("minListRowHeight", v) }
        if let v = p.alternatesRows { appendBoolField("alternatesRows", v) }
        if let v = p.isBordered { appendBoolField("isBordered", v) }
        if let v = p.hasLargeTitle { appendBoolField("hasLargeTitle", v) }
        if let v = p.sensoryFeedback {
            appendStringField("sensoryFeedback", "\(WireWidgetPayload.feedbackName(v.kind))#\(v.number)")
        }
        if let v = p.sectionHasHeaderView { appendBoolField("sectionHasHeaderView", v) }
        if let v = p.sectionHasFooterView { appendBoolField("sectionHasFooterView", v) }
        if let v = p.sectionPart { appendStringField("sectionPart", v.rawValue) }
        if p.positionSources != nil { appendRaw(",\"reportsPosition\":true") }
        if let v = p.controlSize { appendStringField("controlSize", v.rawValue) }
        if let v = p.toggleStyleName { appendStringField("toggleStyle", v) }
        if let v = p.pickerStyleName { appendStringField("pickerStyle", v) }
        if let v = p.hasRadiosInRow { appendBoolField("hasRadiosInRow", v) }
        if let v = p.keepsMenuOpen { appendBoolField("keepsMenuOpen", v) }
        if let v = p.showsCalendar { appendBoolField("showsCalendar", v) }
        if let v = p.textFieldStyleName { appendStringField("textFieldStyle", v) }
        if let v = p.listStyleName { appendStringField("listStyle", v) }
        if let v = p.tabViewStyleName { appendStringField("tabViewStyle", v) }
        if let v = p.pageDots { appendStringField("pageDots", v) }
        if let v = p.tabSections { appendStringArrayField("tabSections", v) }
        if let v = p.tabParts { appendStringArrayField("tabParts", v) }
        if let v = p.prefersTabSidebar { appendBoolField("prefersTabSidebar", v) }
        if let v = p.tabBarMinimizes { appendStringField("tabBarMinimizes", v) }
        if let v = p.barMinimizes { appendStringField("barMinimizes", v) }
        if let v = p.bottomBarMinimizes { appendStringField("bottomBarMinimizes", v) }
        if let v = p.scrollShowsOverflow { appendBoolField("scrollShowsOverflow", v) }
        if let v = p.titleAlignment { appendStringField("titleAlignment", v) }
        if let v = p.hidesTabBar { appendBoolField("hidesTabBar", v) }
        if let v = p.hidesBottomBar { appendBoolField("hidesBottomBar", v) }
        if let v = p.isSearchMinimized { appendBoolField("isSearchMinimized", v) }
        if let v = p.gestureKind { appendStringField("gestureKind", v) }
        if let v = p.fillsWhenOpened { appendBoolField("fillsWhenOpened", v) }
        if let v = p.gestureGoesFirst { appendBoolField("gestureGoesFirst", v) }
        if let v = p.foregroundPaint { try appendEncodableField("foregroundPaint", v) }
        if let v = p.nativeViewType { appendStringField("nativeViewType", v) }
        if let v = p.nativeViewData { appendStringDictionaryField("nativeViewData", v) }
        if let v = p.spacing { appendDoubleField("spacing", v) }
        if let v = p.minLength, v.isFinite { appendDoubleField("minLength", v) }
        if let v = p.padding { appendInsetsField("padding", v) }
        if let v = p.paddingInsideBackground { appendBoolField("paddingInsideBackground", v) }
        if let v = p.paddingInsideFrame { appendBoolField("paddingInsideFrame", v) }
        if let frame = p.frame {
            appendStringField("frameHorizontalAlignment", WireWidgetPayload.wireAlignment(frame.alignment.horizontal))
            appendStringField("frameVerticalAlignment", WireWidgetPayload.wireAlignment(frame.alignment.vertical))
            if let v = frame.width, v.isFinite { appendDoubleField("width", v) }
            if let v = frame.height, v.isFinite { appendDoubleField("height", v) }
            if let v = frame.minWidth, v.isFinite { appendDoubleField("minWidth", v) }
            if let v = frame.maxWidth {
                if v.isFinite {
                    appendDoubleField("maxWidth", v)
                } else if v == .infinity {
                    appendRaw(",\"fillMaxWidth\":true")
                }
            }
            if let v = frame.minHeight, v.isFinite { appendDoubleField("minHeight", v) }
            if let v = frame.maxHeight {
                if v.isFinite {
                    appendDoubleField("maxHeight", v)
                } else if v == .infinity {
                    appendRaw(",\"fillMaxHeight\":true")
                }
            }
        }
        if let v = p.toolbarPlacement { appendStringField("toolbarPlacement", v) }
        if let v = p.horizontalAlignment { appendStringField("horizontalAlignment", v.rawValue) }
        if let v = p.verticalAlignment { appendStringField("verticalAlignment", v.rawValue) }
        if let v = p.alignment { appendStringField("alignment", "\(v.vertical.rawValue)_\(v.horizontal.rawValue)") }
        if let v = p.textAlignment { appendStringField("textAlignment", v.rawValue) }
        if let v = p.scrollAnchor {
            appendDoubleField("scrollAnchorX", Double(v.x))
            appendDoubleField("scrollAnchorY", Double(v.y))
        }
        if let v = p.scrollSizeAnchor {
            appendDoubleField("scrollSizeAnchorX", Double(v.x))
            appendDoubleField("scrollSizeAnchorY", Double(v.y))
        }
        if let v = p.scrollAlignment {
            appendDoubleField("scrollAlignmentX", Double(v.x))
            appendDoubleField("scrollAlignmentY", Double(v.y))
        }
        if let axes = p.scrollAxes {
            if axes.contains(.horizontal) && axes.contains(.vertical) {
                appendStringField("scrollAxes", "both")
            } else if axes.contains(.horizontal) {
                appendStringField("scrollAxes", "horizontal")
            } else {
                appendStringField("scrollAxes", "vertical")
            }
        }
        if let font = p.font {
            if font.isFixedSize { appendRaw(",\"fontSizeIsFixed\":true") }
            appendDoubleField("fontSize", font.pointSize)
            if let v = font.style { appendStringField("fontTextStyle", v.rawValue) }
            appendStringField("fontWeight", font.fontWeight.rawValue)
            appendBoolField("isMonospaced", font.design == .monospaced)
            if font.design == .serif { appendRaw(",\"isSerif\":true") }
            if let v = font.fontWidth { appendDoubleField("fontWidth", Double(v.value)) }
            if let v = font.capitals { appendStringField("smallCaps", v.rawValue) }
            if let v = font.face { try appendEncodableField("fontFace", v) }
        }
        if let v = p.isMonospacedDigit { appendBoolField("isMonospacedDigit", v) }
        if let v = p.isBold { appendBoolField("isBold", v) }
        if p.isItalic == true || p.font?.isItalic == true { appendRaw(",\"isItalic\":true") }
        if let v = p.lineLimit { appendIntField("lineLimit", v) }
        if let v = p.minLines { appendIntField("minLines", v) }
        if let v = p.extraLineSpacing { appendDoubleField("lineSpacing", v) }
        if let v = p.tracking { appendDoubleField("tracking", v) }
        if let fg = p.foregroundColor, !(fg.semantic == .primary && fg.opacity >= 0.999) {
            appendRGBAField("foreground", fg)
        }
        if let v = p.backgroundColor { appendRGBAField("background", v) }
        if let v = p.color { appendRGBAField("fillColor", v) }
        if let v = p.tintColor { appendRGBAField("tint", v) }
        if let v = p.borderColor { appendRGBAField("borderColor", v) }
        if let v = p.borderWidth { appendDoubleField("borderWidth", v) }
        if let v = p.shapeKind { appendStringField("shapeKind", v) }
        if let v = p.strokeColor { appendRGBAField("strokeColor", v) }
        if let v = p.strokeWidth { appendDoubleField("strokeWidth", v) }
        if let v = p.cornerRadius { appendDoubleField("cornerRadius", v) }
        if let v = p.shadowColor { appendRGBAField("shadowColor", v) }
        if let v = p.shadowRadius { appendDoubleField("shadowRadius", v) }
        if let v = p.shadowX { appendDoubleField("shadowX", v) }
        if let v = p.shadowY { appendDoubleField("shadowY", v) }
        if let v = p.opacity { appendDoubleField("opacity", v) }
        if let v = p.isDisabled { appendBoolField("isDisabled", v) }
        if let v = p.isFocused { appendBoolField("isFocused", v) }
        if let v = p.takesFocusOnClick { appendBoolField("takesFocusOnClick", v) }
        if let v = p.tracksPresses { appendBoolField("tracksPresses", v) }
        if let v = p.isSelected { appendBoolField("isSelected", v) }
        if let v = p.accessibilityLabel { appendStringField("accessibilityLabel", v) }
        if let v = p.accessibilityHint { appendStringField("accessibilityHint", v) }
        if let v = p.accessibilityValue { appendStringField("accessibilityValue", v) }
        if let v = p.accessibilityHidden { appendBoolField("accessibilityHidden", v) }
        if let v = p.accessibilityIdentifier { appendStringField("accessibilityIdentifier", v) }
        if let v = p.helpText { appendStringField("helpText", v) }
        if let v = p.pointerStyle { appendStringField("pointerStyle", v) }
        if let v = p.badgeProminence { appendStringField("badgeProminence", v) }
        if let v = p.navigationTitle { appendStringField("navigationTitle", v) }
        if let v = p.canGoBack { appendBoolField("canGoBack", v) }
        if let v = p.navigationDepth { appendIntField("navigationDepth", v) }
        if let v = p.gridColumnCount { appendIntField("gridColumnCount", v) }
        if let v = p.gridColumnSpecs { appendStringArrayField("gridColumnSpecs", v) }
        if let v = p.gridHorizontalSpacing { appendDoubleField("gridHorizontalSpacing", v) }
        if let v = p.columnTitles { appendStringArrayField("columnTitles", v) }
        if let v = p.sortColumnIndex { appendIntField("sortColumnIndex", v) }
        if let v = p.sortAscending { appendBoolField("sortAscending", v) }
        if let v = p.tableColumnWidths { appendDoubleArrayField("tableColumnWidths", v) }
        if let v = p.tableColumnMinWidths { appendDoubleArrayField("tableColumnMinWidths", v) }
        if let states = p.tableColumnStates {
            appendRaw(",\"tableColumnIDs\":[")
            for (i, s) in states.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                appendQuotedString(s.id)
            }
            appendRaw("],\"tableColumnTitles\":[")
            for (i, s) in states.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                appendQuotedString(s.title)
            }
            appendRaw("],\"tableColumnShown\":[")
            for (i, s) in states.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                appendBool(s.isVisible)
            }
            bytes.append(UInt8(ascii: "]"))
        }
        if let v = p.tableSelectionMode { appendStringField("tableSelectionMode", v) }
        if let v = p.totalRowCount { appendIntField("totalRowCount", v) }
        if let v = p.visibleRowStart { appendIntField("visibleRowStart", v) }
        if let v = p.visibleRowEnd { appendIntField("visibleRowEnd", v) }
        if let v = p.options { appendStringArrayField("options", v) }
        if let icons = p.tabIcons {
            appendRaw(",\"tabIcons\":[")
            for (i, icon) in icons.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                appendQuotedString(icon.isEmpty ? "" : SemanticSymbol.lookup(icon).materialIconSpec)
            }
            bytes.append(UInt8(ascii: "]"))
        }
        if let v = p.tabBadges { appendStringArrayField("tabBadges", v) }
        if let v = p.selectedIndex { appendIntField("selectedIndex", v) }
        if let v = p.isPresented { appendBoolField("isPresented", v) }
        if let v = p.coversWindow { appendBoolField("coversWindow", v) }
        if let v = p.confirmsDismissal { appendBoolField("confirmsDismissal", v) }
        if let v = p.preferredColorScheme { appendStringField("preferredColorScheme", v) }
        if let v = p.alertTitle { appendStringField("alertTitle", v) }
        if let v = p.alertMessage { appendStringField("alertMessage", v) }
        if let v = p.searchText { appendStringField("searchText", v) }
        if let v = p.searchPrompt { appendStringField("searchPrompt", v) }
        if let v = p.badgeText { appendStringField("badgeText", v) }
        if let stops = p.gradientStops {
            appendRaw(",\"gradientStops\":[")
            for (i, stop) in stops.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                appendRaw("{\"color\":")
                appendRGBA(stop.color)
                appendDoubleField("location", stop.location)
                bytes.append(UInt8(ascii: "}"))
            }
            bytes.append(UInt8(ascii: "]"))
        }
        if let v = p.gradientStart {
            appendDoubleField("gradientStartX", v.x)
            appendDoubleField("gradientStartY", v.y)
        }
        if let v = p.gradientEnd {
            appendDoubleField("gradientEndX", v.x)
            appendDoubleField("gradientEndY", v.y)
        }
        if let v = p.canvasCommands { try appendEncodableField("canvasCommands", v) }
        if let v = p.lazyRows {
            appendIntArrayField("lazyRows", [Int(v.group), v.first, v.count, v.builtFirst, v.builtCount, v.builtWidgets, v.total])
        }
        if !omitImageData, let v = p.imageData {
            appendStringField("imageDataBase64", v.base64EncodedString())
        }
        if let source = p.imageSource {
            switch source {
            case .named(let name): appendStringField("imageName", name)
            case .filePath(let path): appendStringField("imageName", path)
            default: break
            }
            appendBoolField("imageResizable", p.isOn ?? false)
        }
        if let v = p.imageContentMode { appendStringField("imageContentMode", v) }
        if let v = p.imagePointWidth { appendDoubleField("imagePointWidth", v) }
        if let v = p.imagePointHeight { appendDoubleField("imagePointHeight", v) }
        if let v = p.imageInterpolation { appendStringField("imageInterpolation", v) }
        if let v = p.imageResizing { try appendEncodableField("imageResizing", v) }
        if let v = p.isTemplateImage { appendBoolField("isTemplateImage", v) }
        if let v = p.animationName { appendStringField("animationName", v) }
        if let v = p.transitionName { appendStringField("transitionName", v) }
        if let v = p.dragPayload { appendStringField("dragPayload", v) }
        if let v = p.acceptsDrop { appendBoolField("acceptsDrop", v) }
        if p.movableRow != nil || p.rowDrop != nil { appendRaw(",\"isMovable\":true") }
        if p.hostsCommandMenus == true {
            appendRaw(",\"commandMenuRole\":\"bar\"")
        } else if p.isCommandMenu == true {
            appendRaw(",\"commandMenuRole\":\"menu\"")
        }
        if let v = p.windowTabs { try appendEncodableField("windowTabs", v) }
        if let shortcut = p.keyboardShortcut {
            appendStringField("acceleratorKey", shortcut.key)
            appendStringArrayField("acceleratorModifiers", WireWidgetPayload.androidAcceleratorModifiers(from: shortcut.modifiers))
        }
        if let v = p.keyboardType { appendStringField("keyboardType", v) }
        if let v = p.autocapitalization { appendStringField("autocapitalization", v) }
        if let v = p.isMultiline { appendBoolField("isMultiline", v) }
        if let v = p.rotationDegrees { appendDoubleField("rotationDegrees", v) }
        if let v = p.scaleX { appendDoubleField("scaleX", v) }
        if let v = p.scaleY { appendDoubleField("scaleY", v) }
        if let v = p.transformAnchor {
            appendDoubleField("anchorX", Double(v.x))
            appendDoubleField("anchorY", Double(v.y))
        }
        if let detents = p.presentationDetents {
            appendDoubleArrayField("detentFractions", detents.compactMap(\.screenFraction).sorted())
            appendDoubleArrayField("detentHeights", detents.compactMap(\.fixedHeight).sorted())
        }
        if let v = p.hidesSeparatorAbove { appendBoolField("hidesSeparatorAbove", v) }
        if let v = p.hidesSeparatorBelow { appendBoolField("hidesSeparatorBelow", v) }
        if let v = p.separatorTintAbove { appendRGBAField("separatorTintAbove", v) }
        if let v = p.separatorTintBelow { appendRGBAField("separatorTintBelow", v) }
        if let v = p.sectionIndexLabel { appendStringField("sectionIndexLabel", v) }
        if let v = p.hidesSectionIndex { appendBoolField("hidesSectionIndex", v) }
        if let v = p.listRowSpacing { appendDoubleField("listRowSpacing", v) }
        if let v = p.accessibilitySortPriority { appendDoubleField("accessibilitySortPriority", v) }
        if let v = p.nativeControl { appendStringField("nativeControl", v) }
        if let v = p.layoutDirection { appendStringField("layoutDirection", v.rawValue) }
        if let traits = p.accessibilityTraits {
            appendRaw(",\"accessibilityTraits\":[")
            var first = true
            if traits.contains(.isHeader) { appendRaw("\"header\""); first = false }
            if traits.contains(.isButton) { if !first { bytes.append(UInt8(ascii: ",")) }; appendRaw("\"button\""); first = false }
            if traits.contains(.isImage) { if !first { bytes.append(UInt8(ascii: ",")) }; appendRaw("\"image\""); first = false }
            if traits.contains(.isSelected) { if !first { bytes.append(UInt8(ascii: ",")) }; appendRaw("\"selected\"") }
            bytes.append(UInt8(ascii: "]"))
        }
        if let v = p.textSelection { appendIntArrayField("textSelection", v.offsets) }
        if let actions = p.accessibilityActions {
            appendRaw(",\"accessibilityActions\":[")
            for (i, action) in actions.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                if action.kind == .named || action.kind == .focus {
                    appendQuotedString("\(action.kind.rawValue):\(action.name)")
                } else {
                    appendQuotedString(action.kind.rawValue)
                }
            }
            bytes.append(UInt8(ascii: "]"))
        }
        if let v = p.accessibilityChildren { appendStringField("accessibilityChildren", v.rawValue) }
        if let v = p.allowsHitTesting { appendBoolField("allowsHitTesting", v) }
        if let v = p.isClipped { appendBoolField("isClipped", v) }
        if let v = p.clipPath { try appendEncodableField("clipPath", v) }
        if let v = p.colorEffects { appendDoubleArrayField("colorMatrix", _ColorEffect.matrix(of: v)) }
        if let v = p.imageScale { appendDoubleField("imageScale", v) }
        if let v = p.blendMode { appendStringField("blendMode", v) }
        if let v = p.scrollSnap { appendStringField("scrollSnap", v) }
        if let v = p.scrollSnapAnchor {
            appendDoubleField("scrollSnapX", Double(v.x))
            appendDoubleField("scrollSnapY", Double(v.y))
        }
        if let v = p.scrollSnapsByOne { appendBoolField("scrollSnapsByOne", v) }
        if let v = p.scrollBarFlashes { appendIntField("scrollBarFlashes", v) }
        if let v = p.scrollLocksAxis { appendBoolField("scrollLocksAxis", v) }
        if let v = p.isScrollTargetLayout { appendBoolField("isScrollTargetLayout", v) }
        if let v = p.navigationSubtitle { appendStringField("navigationSubtitle", v) }
        if let v = p.barBackground { appendRGBAField("barBackground", v) }
        if let v = p.barForeground { appendRGBAField("barForeground", v) }
        if let v = p.barColorScheme { appendStringField("barColorScheme", v) }
        if let v = p.sheetBackground { appendRGBAField("sheetBackground", v) }
        if let v = p.sheetCornerRadius { appendDoubleField("sheetCornerRadius", v) }
        if p.keepsPopover == true { appendRaw(",\"keepsPopover\":true") }
        if let v = p.sheetOpenThrough { appendDoubleField("sheetOpenThrough", v) }
        if let v = p.sheetDetent { appendDoubleField("sheetDetent", v) }
        if let v = p.hidesSheetHandle { appendBoolField("hidesSheetHandle", v) }
        if let v = p.hiddenSystemBars { appendIntField("hiddenSystemBars", v) }
        if let v = p.hidesScrollBackground { appendBoolField("hidesScrollBackground", v) }
        if let v = p.rotationX { appendDoubleField("rotationX", v) }
        if let v = p.projection { appendDoubleArrayField("projection", v.parts) }
        if let v = p.rotationY { appendDoubleField("rotationY", v) }
        if let v = p.buttonBorderShape { appendStringField("buttonBorderShape", v) }
        if let v = p.gridCellColumns { appendIntField("gridCellColumns", v) }
        if let v = p.gridColumnAlignment { appendStringField("gridColumnAlignment", v.rawValue) }
        if let v = p.gridCellAnchor {
            appendDoubleField("gridCellAnchorX", v.x)
            appendDoubleField("gridCellAnchorY", v.y)
        }
        if let axes = p.gridCellUnsizedAxes {
            if axes.contains(.horizontal) { appendRaw(",\"gridCellUnsizedHorizontally\":true") }
            if axes.contains(.vertical) { appendRaw(",\"gridCellUnsizedVertically\":true") }
        }
        if let v = p.shiftX { appendDoubleField("shiftX", v) }
        if let v = p.shiftY { appendDoubleField("shiftY", v) }
        if let v = p.collapses { appendStringField("collapses", v) }
        if let v = p.autocorrectionDisabled { appendBoolField("autocorrectionDisabled", v) }
        if let v = p.offsetX { appendDoubleField("offsetX", v) }
        if let v = p.offsetY { appendDoubleField("offsetY", v) }
        if let v = p.aspectRatio { appendDoubleField("aspectRatio", v) }
        if let v = p.aspectRatioContentMode { appendStringField("aspectRatioContentMode", v) }
        if let v = p.measuresIdealHeight { appendBoolField("measuresIdealHeight", v) }
        if let v = p.placedHeight { appendDoubleField("placedHeight", v) }
        if let v = p.askedSizes {
            appendRaw(",\"askedSizes\":[")
            for (i, asked) in v.enumerated() {
                if i > 0 { bytes.append(UInt8(ascii: ",")) }
                appendDoubleOrZero(asked.width ?? -1)
                bytes.append(UInt8(ascii: ","))
                appendDoubleOrZero(asked.height)
            }
            bytes.append(UInt8(ascii: "]"))
        }
        if let v = p.layoutHeights {
            appendDoubleArrayField("layoutHeights", [v.least, v.ideal, v.most, v.offered ?? -1, v.answer].map { min($0, 1e6) })
        }
        if let v = p.fixedSizeHorizontal { appendBoolField("fixedSizeHorizontal", v) }
        if let v = p.fixedSizeVertical { appendBoolField("fixedSizeVertical", v) }
        if let v = p.webHTML { appendStringField("webHTML", v) }
        if let v = p.webBaseURL { appendStringField("webBaseURL", v) }
        if let v = p.webJavaScriptEnabled { appendBoolField("webJavaScriptEnabled", v) }
        if let v = p.layoutPriority { appendDoubleField("layoutPriority", v) }
        if let v = p.ignoresSafeArea { appendBoolField("ignoresSafeArea", v) }
        if let v = p.safeAreaEdges { appendIntField("safeAreaEdges", v) }
        if let v = p.progressViewStyleName { appendStringField("progressViewStyle", v) }
        if let v = p.blurRadius { appendDoubleField("blurRadius", v) }
        if let v = p.glassEffect { appendBoolField("glassEffect", v) }
        if let v = p.columnVisibility { appendStringField("columnVisibility", v) }
        if let v = p.removesSidebarToggle { appendBoolField("removesSidebarToggle", v) }
        if let v = p.compactColumn { appendIntField("compactColumn", v) }
        if let v = p.sidebarWidth { appendDoubleField("sidebarWidth", v) }
        if let v = p.stackSizedBy { appendStringField("stackSizedBy", v) }
        if let v = p.isMask { appendBoolField("isMask", v) }
        if let v = p.windowSceneID { appendStringField("windowSceneID", v) }
        if let v = p.matchedGeometryID { appendStringField("matchedGeometryID", v) }
        if let v = p.zoomPageID ?? p.zoomSourceID { appendStringField("zoomID", v) }
        if let v = p.keepsSideGestures { appendBoolField("keepsSideGestures", v) }
        if let v = p.isDrawnAsOne { appendBoolField("isDrawnAsOne", v) }
        if let v = p.truncationMode, v != .tail { appendStringField("truncationMode", v.rawValue) }
        if let v = p.isFocusSection { appendBoolField("isFocusSection", v) }
        if let v = p.alignsByWriting { appendBoolField("alignsByWriting", v) }
        if let sizing = p.presentationSizing {
            appendDoubleField("sheetWidth", sizing.width ?? 0)
            appendDoubleField("sheetHeight", sizing.height ?? 0)
        }
        if let v = p.hidesFocusEffect { appendBoolField("hidesFocusEffect", v) }

        bytes.append(UInt8(ascii: "}"))
    }

    // MARK: - Composite Field Helpers

    private mutating func appendTextRunsField(_ key: StaticString, _ runs: [TextRun]) throws {
        appendFieldPrefix(key)
        bytes.append(UInt8(ascii: "["))
        for (i, run) in runs.enumerated() {
            if i > 0 { bytes.append(UInt8(ascii: ",")) }
            bytes.append(UInt8(ascii: "{"))
            appendRaw("\"text\":")
            appendQuotedString(run.text)
            if let v = run.textStyle { appendStringField("fontTextStyle", v.rawValue) }
            if let v = run.pointSize { appendDoubleField("fontSize", v) }
            if let v = run.isFixedSize { appendBoolField("fontSizeIsFixed", v) }
            if let v = run.weight { appendStringField("fontWeight", v.rawValue) }
            if let v = run.isItalic { appendBoolField("isItalic", v) }
            if let v = run.isMonospaced { appendBoolField("isMonospaced", v) }
            if let v = run.isSerif { appendBoolField("isSerif", v) }
            if let v = run.fontWidth { appendDoubleField("fontWidth", Double(v.value)) }
            if let v = run.smallCaps { appendStringField("smallCaps", v.rawValue) }
            if let v = run.face { try appendEncodableField("fontFace", v) }
            if let v = run.foregroundColor { appendRGBAField("foreground", v) }
            if let v = run.paint { try appendEncodableField("paint", v) }
            if let v = run.backgroundColor { appendRGBAField("background", v) }
            if let v = run.isUnderlined { appendBoolField("isUnderlined", v) }
            if let v = run.isStruckThrough { appendBoolField("isStruckThrough", v) }
            if let v = run.tracking { appendDoubleField("tracking", v) }
            if let v = run.baselineOffset { appendDoubleField("baselineOffset", v) }
            if let v = run.link { appendStringField("link", v) }
            if let v = run.language { appendStringField("language", v) }
            switch run.image {
            case .systemSymbol(let name):
                appendStringField("materialIcon", SemanticSymbol.lookup(name).materialIconSpec)
            case .named(let name), .filePath(let name):
                appendStringField("imageName", name)
            case .url, .data, nil:
                break
            }
            if let size = run.imageSize {
                appendDoubleField("imageWidth", size.width)
                appendDoubleField("imageHeight", size.height)
            }
            bytes.append(UInt8(ascii: "}"))
        }
        bytes.append(UInt8(ascii: "]"))
    }

    private mutating func appendRGBAField(_ key: StaticString, _ color: _ColorValue) {
        appendFieldPrefix(key)
        appendRGBA(color)
    }

    private mutating func appendRGBA(_ color: _ColorValue) {
        bytes.append(UInt8(ascii: "{"))
        var hasField = false
        if color.red.isFinite {
            appendRaw("\"r\":")
            appendFiniteDouble(color.red)
            hasField = true
        }
        if color.green.isFinite {
            if hasField { bytes.append(UInt8(ascii: ",")) }
            appendRaw("\"g\":")
            appendFiniteDouble(color.green)
            hasField = true
        }
        if color.blue.isFinite {
            if hasField { bytes.append(UInt8(ascii: ",")) }
            appendRaw("\"b\":")
            appendFiniteDouble(color.blue)
            hasField = true
        }
        if color.opacity.isFinite {
            if hasField { bytes.append(UInt8(ascii: ",")) }
            appendRaw("\"a\":")
            appendFiniteDouble(color.opacity)
            hasField = true
        }
        if let semantic = WireRGBA.themeSemanticName(color.semantic) {
            if hasField { bytes.append(UInt8(ascii: ",")) }
            appendRaw("\"semantic\":")
            appendQuotedString(semantic)
        }
        bytes.append(UInt8(ascii: "}"))
    }

    private mutating func appendInsetsField(_ key: StaticString, _ insets: EdgeInsets) {
        appendFieldPrefix(key)
        bytes.append(UInt8(ascii: "{"))
        var hasField = false
        let top = Double(insets.top)
        let leading = Double(insets.leading)
        let bottom = Double(insets.bottom)
        let trailing = Double(insets.trailing)
        if top.isFinite {
            appendRaw("\"top\":")
            appendFiniteDouble(top)
            hasField = true
        }
        if leading.isFinite {
            if hasField { bytes.append(UInt8(ascii: ",")) }
            appendRaw("\"leading\":")
            appendFiniteDouble(leading)
            hasField = true
        }
        if bottom.isFinite {
            if hasField { bytes.append(UInt8(ascii: ",")) }
            appendRaw("\"bottom\":")
            appendFiniteDouble(bottom)
            hasField = true
        }
        if trailing.isFinite {
            if hasField { bytes.append(UInt8(ascii: ",")) }
            appendRaw("\"trailing\":")
            appendFiniteDouble(trailing)
        }
        bytes.append(UInt8(ascii: "}"))
    }

    // MARK: - Primitive JSON Primitives

    @inline(__always)
    private mutating func appendRaw(_ ascii: StaticString) {
        ascii.withUTF8Buffer { bytes.append(contentsOf: $0) }
    }

    @inline(__always)
    private mutating func appendFieldPrefix(_ key: StaticString) {
        bytes.append(UInt8(ascii: ","))
        bytes.append(UInt8(ascii: "\""))
        key.withUTF8Buffer { bytes.append(contentsOf: $0) }
        bytes.append(UInt8(ascii: "\""))
        bytes.append(UInt8(ascii: ":"))
    }

    @inline(__always)
    private mutating func appendStringField(_ key: StaticString, _ value: String) {
        appendFieldPrefix(key)
        appendQuotedString(value)
    }

    @inline(__always)
    private mutating func appendBoolField(_ key: StaticString, _ value: Bool) {
        appendFieldPrefix(key)
        appendBool(value)
    }

    @inline(__always)
    private mutating func appendBool(_ value: Bool) {
        if value { appendRaw("true") } else { appendRaw("false") }
    }

    @inline(__always)
    private mutating func appendIntField(_ key: StaticString, _ value: Int) {
        appendFieldPrefix(key)
        appendInt(value)
    }

    @inline(__always)
    private mutating func appendDoubleField(_ key: StaticString, _ value: Double) {
        guard value.isFinite else { return }
        appendFieldPrefix(key)
        appendFiniteDouble(value)
    }

    @inline(__always)
    private mutating func appendDoubleOrZero(_ value: Double) {
        if value.isFinite {
            appendFiniteDouble(value)
        } else {
            bytes.append(UInt8(ascii: "0"))
        }
    }

    @inline(__always)
    private mutating func appendFiniteDouble(_ value: Double) {
        let normalized = value == 0 ? 0.0 : value
        bytes.append(contentsOf: String(normalized).utf8)
    }

    private mutating func appendInt(_ value: Int) {
        if value < 0 {
            bytes.append(UInt8(ascii: "-"))
            appendUInt64(UInt64(value.magnitude))
        } else {
            appendUInt64(UInt64(value))
        }
    }

    private mutating func appendUInt64(_ value: UInt64) {
        if value < 10 {
            bytes.append(UInt8(ascii: "0") + UInt8(value))
            return
        }
        var digits: (
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
            UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8
        ) = (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
        var n = value
        var count = 0
        withUnsafeMutableBytes(of: &digits) { raw in
            let ptr = raw.bindMemory(to: UInt8.self)
            while n > 0 {
                ptr[count] = UInt8(ascii: "0") + UInt8(n % 10)
                n /= 10
                count += 1
            }
            var i = count - 1
            while i >= 0 {
                bytes.append(ptr[i])
                i -= 1
            }
        }
    }

    private mutating func appendStringArrayField(_ key: StaticString, _ values: [String]) {
        appendFieldPrefix(key)
        bytes.append(UInt8(ascii: "["))
        for (i, item) in values.enumerated() {
            if i > 0 { bytes.append(UInt8(ascii: ",")) }
            appendQuotedString(item)
        }
        bytes.append(UInt8(ascii: "]"))
    }

    private mutating func appendIntArrayField(_ key: StaticString, _ values: [Int]) {
        appendFieldPrefix(key)
        bytes.append(UInt8(ascii: "["))
        for (i, item) in values.enumerated() {
            if i > 0 { bytes.append(UInt8(ascii: ",")) }
            appendInt(item)
        }
        bytes.append(UInt8(ascii: "]"))
    }

    private mutating func appendDoubleArrayField(_ key: StaticString, _ values: [Double]) {
        appendFieldPrefix(key)
        bytes.append(UInt8(ascii: "["))
        for (i, item) in values.enumerated() {
            if i > 0 { bytes.append(UInt8(ascii: ",")) }
            appendDoubleOrZero(item)
        }
        bytes.append(UInt8(ascii: "]"))
    }

    private mutating func appendStringDictionaryField(_ key: StaticString, _ dict: [String: String]) {
        appendFieldPrefix(key)
        bytes.append(UInt8(ascii: "{"))
        var first = true
        for (k, v) in dict {
            if !first { bytes.append(UInt8(ascii: ",")) }
            first = false
            appendQuotedString(k)
            bytes.append(UInt8(ascii: ":"))
            appendQuotedString(v)
        }
        bytes.append(UInt8(ascii: "}"))
    }

    private mutating func appendEncodableField<T: Encodable>(_ key: StaticString, _ value: T) throws {
        let encoded = try WireJSON.encode(value, using: fallbackEncoder)
        appendFieldPrefix(key)
        bytes.append(contentsOf: encoded)
    }

    private mutating func appendQuotedString(_ string: String) {
        bytes.append(UInt8(ascii: "\""))
        var utf8 = string
        utf8.withUTF8 { buffer in
            var chunkStart = 0
            let count = buffer.count
            var i = 0
            while i < count {
                let b = buffer[i]
                if b >= 0x20 && b != UInt8(ascii: "\"") && b != UInt8(ascii: "\\") {
                    i += 1
                    continue
                }
                if i > chunkStart {
                    bytes.append(contentsOf: buffer[chunkStart..<i])
                }
                switch b {
                case UInt8(ascii: "\""):
                    bytes.append(UInt8(ascii: "\\"))
                    bytes.append(UInt8(ascii: "\""))
                case UInt8(ascii: "\\"):
                    bytes.append(UInt8(ascii: "\\"))
                    bytes.append(UInt8(ascii: "\\"))
                case 0x08:
                    bytes.append(UInt8(ascii: "\\"))
                    bytes.append(UInt8(ascii: "b"))
                case 0x0C:
                    bytes.append(UInt8(ascii: "\\"))
                    bytes.append(UInt8(ascii: "f"))
                case 0x0A:
                    bytes.append(UInt8(ascii: "\\"))
                    bytes.append(UInt8(ascii: "n"))
                case 0x0D:
                    bytes.append(UInt8(ascii: "\\"))
                    bytes.append(UInt8(ascii: "r"))
                case 0x09:
                    bytes.append(UInt8(ascii: "\\"))
                    bytes.append(UInt8(ascii: "t"))
                default:
                    let hex: StaticString = "0123456789abcdef"
                    hex.withUTF8Buffer { h in
                        bytes.append(UInt8(ascii: "\\"))
                        bytes.append(UInt8(ascii: "u"))
                        bytes.append(UInt8(ascii: "0"))
                        bytes.append(UInt8(ascii: "0"))
                        bytes.append(h[Int(b >> 4)])
                        bytes.append(h[Int(b & 0x0F)])
                    }
                }
                i += 1
                chunkStart = i
            }
            if chunkStart < count {
                bytes.append(contentsOf: buffer[chunkStart..<count])
            }
        }
        bytes.append(UInt8(ascii: "\""))
    }
}
