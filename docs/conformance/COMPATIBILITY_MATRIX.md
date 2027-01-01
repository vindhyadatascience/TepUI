# What works where

<!-- Written by Tools/compatibility/scorecard.py from Tools/compatibility/evidence.txt and the code. Edit those, not this one. -->

This looks at 167 parts of SwiftUI. Each claim below names a check, and CI fails if that check didn't run or didn't pass.

- **✅ works**: a check uses it and sees the effect, such as a result, a measured place or a changed native control.
- **🟡 shown**: a check only sees that it appears. It may not behave as in SwiftUI.
- **untested**: no check covers it. Most of these are implemented; nothing here says that they work.
- **–**: the platform has nothing to show for it.

A ✅ means that the main use is checked, not every option. **Shared logic** is the Swift code that every platform uses, tested without a native toolkit. Apple platforms aren't listed, since apps use Apple's own SwiftUI there.

## Totals

| | ✅ works | 🟡 shown | untested |
| --- | ---: | ---: | ---: |
| Shared logic | 167 | 0 | 0 |
| Linux | 166 | 0 | 0 |
| Windows | 166 | 0 | 0 |
| Android | 165 | 0 | 0 |

On Android most parts are checked with a release app and the real Swift library on emulators (`device` in `evidence.txt`), the others with the real Compose toolkit and a stand-in for the Swift side.

## Known gaps

| | Where | What |
| --- | --- | --- |
| `@FocusedValue` | all | until a view has had the focus, the value of the last one built is there; Apple's is nil |
| `@FocusedBinding` | all | until a view has had the focus, the value of the last one built is there; Apple's is nil |
| `Grid` | Windows | .gridCellUnsizedAxes: a text still widens its column |
| `List` | Windows | .listRowSeparatorTint has no effect: rows have no line between them |
| `.toolbar` | Windows | .toolbarBackground colors only the title row of a NavigationStack, not its toolbar or a split view |
| `.sheet` | Windows | .presentationBackground and .presentationCornerRadius have no effect on popovers |
| `.presentationDetents` | Windows | .medium, .large and .fraction have no effect: a sheet can't be pulled to another height |
| `.blur / .blendMode / .mask` | Linux | .blendMode mixes with the views below in the same ZStack only, and .plusLighter is like .screen |
| `.blur / .blendMode / .mask` | Windows | .destinationOut and the other blend modes that erase what is below only work within a Canvas |
| `.accessibilityLabel / Hint / Value / Hidden` | Linux | .accessibilitySortPriority has no effect: Orca reads widgets in their order |
| `.accessibilityLabel / Hint / Value / Hidden` | all | .accessibilityRotor has no effect: TalkBack, Narrator and Orca have nothing like it |
| `.accessibilityLabel / Hint / Value / Hidden` | Linux | .accessibilityFocused has no effect: GTK can't move the screen reader's focus |

### Accepted, but ignored

So that code compiles. An app that uses one says so once in the console of a debug build. The names are read from the code, the reasons from `ignored.txt`.

**No equivalent**

| | Only | Where | Why |
| --- | --- | --- | --- |
| `.accessibilityActivationPoint` |  | all | Screen readers there press the view itself, not a point in it |
| `.accessibilityChartDescriptor` |  | all | No screen reader there plays or explores charts; the marks' labels are read |
| `.accessibilityDirectTouch` |  | all | Only the person can let touches through a screen reader there |
| `.accessibilityDragPoint` |  | all | Screen readers there have no drag and drop; `.accessibilityAction` does the same job |
| `.accessibilityDropPoint` |  | all | Screen readers there have no drag and drop; `.accessibilityAction` does the same job |
| `.accessibilityFocused` |  | Linux | GTK can't move the screen reader's focus |
| `.accessibilityIgnoresInvertColors` |  | all | Inverted colors there are the whole screen's, and an app can't leave a view out |
| `.accessibilityInputLabels(_:)` |  | all | Voice control there goes by a view's one label |
| `.accessibilityLabeledPair` |  | all | `LabeledContent` and controls with a label are told of as one. Elsewhere, `.accessibilityLabel` gives the control the words |
| `.accessibilityLinkedGroup` |  | all | Screen readers there have no jump between views that belong together |
| `.accessibilityRespondsToUserInteraction` | `false` | all | What a view does decides whether switches and keys stop at it |
| `.accessibilityRotor` |  | all | TalkBack, Narrator and Orca have nothing like it |
| `.accessibilityRotor(_:entries:entryID:entryLabel:)` |  | all | TalkBack, Narrator and Orca have nothing like it |
| `.accessibilityRotor(_:entries:entryLabel:)` |  | all | TalkBack, Narrator and Orca have nothing like it |
| `.accessibilityShowsLargeContentViewer` |  | all | It is for titles of bars, which stay small on an iPhone. There they grow with the person's text size |
| `.accessibilityTextContentType` |  | all | Screen readers there have no reading styles for kinds of text |
| `.allowsWindowActivationEvents` | `false` | all | The click that activates a window always reaches the view there |
| `.antialiased` |  | all | The hosts smooth the edges of all images |
| `.backgroundExtensionEffect` |  | all | Sidebars and inspectors there stand beside the content, not over it |
| `.backgroundTask` |  | all | It runs what Apple's BGTaskScheduler or a URLSession in the background started. Those exist only there |
| `.blendMode` | a style on a part of a text | all | A text is drawn as a whole. Views and shapes in such a style work |
| `.colorEffect(_:isEnabled:)` |  | all | The shader is written in Metal's language. `TepWebGPU` draws with shaders on every platform |
| `.contentMargins(for:edges:alignment:)` | an `alignment` | all | A view gets the room for its margins, so there is nothing to align |
| `.contentShape(_:_:eoFill:)` | shapes other than `Rectangle()` | all | Gestures there go by the bounds of a view, which is what `Rectangle()` asks for. With a round shape the corners count too |
| `.datePickerStyle` | `.wheel`, `.field` and `.stepperField` | all | The platform has one control for a date in a form, and a calendar |
| `.defaultSectionExpansion` | `.collapsed` | all | The sections of a sidebar stay open on these platforms: their lists have no arrow beside a title |
| `.defersSystemGestures` |  | Linux, Windows | Desktops have no gestures that begin at the edges of the screen |
| `.dialogPreventsAppTermination` |  | all | Only a Mac waits for dialogs before it quits an app |
| `.directTouchSystemGesturesDisabled` |  | all | Apps can't turn off a screen reader's gestures there |
| `.dismissalConfirmationDialog(_:shouldPresent:actions:message:)` | on a window | Android | On a sheet it asks; Android closes windows without asking the app |
| `.distortionEffect` |  | all | The shader is written in Metal's language. `TepWebGPU` draws with shaders on every platform |
| `.documentBrowserContextMenu` |  | all | The system's file dialogs take no menus from apps |
| `.dragPreviewsFormation` |  | all | The system draws one picture for a drag there |
| `.dropPreviewsFormation` |  | all | The system draws one picture for a drag there |
| `.exportsItemProviders` |  | all | It is for the Mac's Services and Continuity Camera |
| `.fileDialogBrowserOptions` | `.includeHiddenFiles` | all | The person chooses that in the dialog |
| `.fileDialogURLEnabled` |  | all | File dialogs there filter only by type |
| `.fileExporterFilenameLabel` |  | all | File dialogs there have words of their own beside the name |
| `.focusSection` |  | Linux, Windows | GTK and WinUI move the focus by where the views are |
| `.fontDesign` | `.rounded` | all | No system there has a rounded font; put one into the app and use `Font.custom` |
| `.fontWidth` | `.expanded` | Windows | The system's fonts have no wider letters; narrow ones are those of Bahnschrift |
| `.glassEffectID` |  | all | Glass there is a still material, which doesn't flow from one shape into another |
| `.glassEffectTransition` |  | all | Glass there is a still material, which doesn't flow from one shape into another |
| `.glassEffectUnion` |  | all | Glass there is a still material, which doesn't flow from one shape into another |
| `.handlesExternalEvents` |  | all | It chooses a window for Handoff, Spotlight and Siri. Links reach `.onOpenURL` |
| `.importsItemProviders` |  | all | It is for the Mac's Services and Continuity Camera |
| `.indexViewStyle` |  | Linux | Pages have tabs on Linux, not dots |
| `.keyboardShortcut` | on a `DocumentGroup` | all | Its commands have the shortcuts of the platform |
| `.layerEffect` |  | all | The shader is written in Metal's language. `TepWebGPU` draws with shaders on every platform |
| `.listRowSeparatorTint` |  | Windows | Lists on Windows have no lines between their rows |
| `.listSectionSeparator` | `.visible` | all | Lists there have no lines around sections |
| `.menuActionDismissBehavior` | `.disabled` | Linux | GNOME's menus close after a choice |
| `.navigationDocument` |  | all | Title bars there don't show the icon of a file, or share it |
| `.navigationSplitViewStyle` | `.prominentDetail` | all | As on a Mac, the sidebar is beside the detail in this style too |
| `.onContinueUserActivity` |  | all | It is for Handoff, Spotlight and Siri. Links reach `.onOpenURL` |
| `.paletteSelectionEffect` | other than `.automatic` | all | Palettes are shown as segments, which mark a choice their own way |
| `.presentationBackgroundInteraction` |  | Linux, Windows | As on a Mac, a sheet belongs to its window, which waits for it. On Android the page behind can be used |
| `.presentationCompactAdaptation` | `.fullScreenCover` | all | In a narrow window Android shows a popover as a sheet, or as a popover with `.none` or `.popover` |
| `.presentationContentInteraction` | `.scrolls` | Android | Material's sheets grow before their content scrolls |
| `.presentationDetents(_:selection:)` |  | Linux, Windows | Dialogs there have one height, not steps |
| `.presentationPlacement` | other than `.center` | all | The system places sheets there |
| `.presentationPreventsAppTermination` |  | all | Only a Mac waits for dialogs before it quits an app |
| `.presentedWindowStyle` | `.hiddenTitleBar` and `.plain` | Android | The system draws the bar of a window |
| `.presentedWindowToolbarStyle` |  | all | Title bars there have one look |
| `.sectionActions(content:)` | on other views than a `Section` | all | On a `Section` it works |
| `.speechAdjustedPitch` |  | all | The person sets up the voice of a screen reader |
| `.speechAlwaysIncludesPunctuation` |  | all | The person sets up how much punctuation a screen reader speaks |
| `.speechAnnouncementsQueued` |  | all | Screen readers there choose the order of what they announce |
| `.speechSpellsOutCharacters` |  | all | Letters with spaces between them in `.accessibilityLabel` are spelled out everywhere |
| `.symbolColorRenderingMode` |  | all | Symbols there come from fonts, which have no gradients |
| `.symbolRenderingMode` |  | all | Symbols there come from fonts, and have one layer with one color |
| `.symbolVariableValueMode` |  | all | Symbols there come from fonts, and have one layer |
| `.textVariant` |  | all | Texts have one form on these platforms, so there is no shorter one to choose |
| `.toolbarBackground(_:for:)` | an image as a style | all | Bars there have a color. Those of gradients and materials work |
| `.toolbarContainerBehavior` |  | all | It is about how Apple's floating bars share their glass |
| `.toolbarRole` |  | all | Bars there have one arrangement, that of the platform |
| `.toolbarVerticalBehavior` |  | all | It is about bars at the side of an iPhone held sideways |
| `.toolbarVerticalCompressionBehavior` |  | all | It is about bars at the side of an iPhone held sideways |
| `.typeSelectEquivalent(_:)` |  | all | Lists there don't select a row by typing |
| `.userActivity` |  | all | It is for Handoff, Spotlight and Siri |
| `.windowFullScreenBehavior` |  | Windows | A window there has no button for the full screen, only to maximize it, which `.windowResizeBehavior` is for |
| `.windowIdealPlacement` |  | all | The system decides where a zoomed window goes: it fills the screen |
| `.windowIdealSize` | `.fitToContent` | all | A zoomed window fills the screen |
| `.windowLevel` | `.desktop` | all | Apps can't put windows behind all others there |
| `.windowResizability(_:)` | on a view | all | On a scene, where SwiftUI has it, it works on Linux and Windows |
| `.windowResizeAnchor` |  | all | The system decides which edges stay in place |
| `.windowStyle` | `.hiddenTitleBar` and `.plain` | Android | The system draws the bar of a window |
| `.windowToolbarFullScreenVisibility` | `.onHover` | all | Bars stay in windows that fill the screen there |
| `.windowToolbarLabelStyle` |  | all | Only a Mac's toolbar lets people choose between icons and words |
| `.windowToolbarStyle` |  | all | Windows there have one kind of title bar, with the toolbar in it |
| `HelpLink` | with an `anchor` of a help book | all | Only a Mac has help books. One with a link or an action works |

## Do existing apps compile?

Unchanged source of 26 sample and open-source apps, compiled on Linux on 2027-01-01 (commit 6e51c4d). Compiling says nothing about how an app looks or behaves. Files that import something TepUI has no replacement for, such as another package, are left out, and count as not compiling. Other files use names from those; where that is all that is wrong with a file, it says nothing about TepUI, and the table counts it separately.

**For an app of your own, expect something like the last group.** The first has guided the work on TepUI, so it does better.

### Reference apps

Gaps found in these were fixed. 6 of 14 compile completely. 373 of 448 files have no errors, which is 83%, or 88% of the 420 that could be tried.

| App | Files without errors | Tried | Only miss a file left out | Left out, for importing |
| --- | ---: | ---: | ---: | --- |
| ComposingCustomLayouts (Apple) | 12 of 12 | 12 | 0 |  |
| FocusCookbook (Apple) | 20 of 20 | 20 | 0 |  |
| NavigationCookbook (Apple) | 19 of 21 | 21 | 0 |  |
| BuildingAGreatMacApp / GardenApp (Apple) | 22 of 22 | 22 | 0 |  |
| ManagingModelData (Apple) | 8 of 8 | 8 | 0 |  |
| FoodTruckKit (Apple) | 25 of 30 | 29 | 0 | `AuthenticationServices` |
| DestinationVideo (Apple) | 24 of 45 | 38 | 3 | `RealityKit`, `GroupActivities`, `AVFoundation`, `Studio` |
| Landmarks Liquid Glass (Apple) | 35 of 37 | 37 | 0 |  |
| TodoListMVVM (SwiftfulThinking) | 7 of 7 | 7 | 0 |  |
| HackerNews (matteom) | 5 of 5 | 5 | 0 |  |
| NavMultiplatform (tunds) | 29 of 32 | 30 | 0 | `UserNotifications`, `FirebaseCore`, `FirebaseMessaging` |
| GithubUsers (meetAhmed) | 18 of 19 | 19 | 0 |  |
| Basic-Car-Maintenance (mikaelacaron) | 13 of 47 | 31 | 6 | `FirebaseFirestore`, `FirebaseAuth`, `PDFKit`, `AuthenticationServices`, `FirebaseAnalytics`, `FirebaseCore`, `WidgetKit`, `CryptoKit` … |
| NativeAppTemplate-Free-iOS | 136 of 143 | 141 | 3 | `Security`, `Network` |

### New apps used to find gaps

Chosen by a rule in `corpus-manifest.json`, before any was compiled. When they were first compiled, 524 files had no errors. 0 of 6 compile completely. 579 of 1426 files have no errors, which is 40%, or 57% of the 1013 that could be tried.

| App | Files without errors | Tried | Only miss a file left out | Left out, for importing |
| --- | ---: | ---: | ---: | --- |
| CodeEdit | 307 of 630 | 513 | 69 | `LanguageServerProtocol`, `CodeEditSourceEditor`, `CodeEditTextView`, `CodeEditSymbols`, `SwiftTerm`, `WelcomeWindow`, `CodeEditLanguages`, `CodeEditKit` … |
| Queryable (mazzzystar) | 4 of 31 | 12 | 5 | `Photos`, `CoreML`, `Accelerate`, `CoreImage`, `MetalPerformanceShadersGraph`, `MetalPerformanceShaders`, `Metal`, `AVFoundation` … |
| swift-paperless (paulgessinger) | 2 of 78 | 2 | 0 | `AppShared`, `AppViews`, `DataModel`, `Networking`, `Persistence`, `Common`, `Nuke`, `MarkdownUI` … |
| Harbour (rrroyal) | 34 of 183 | 65 | 16 | `PortainerKit`, `CommonHaptics`, `CommonFoundation`, `CommonOSLog`, `CoreSpotlight`, `IndicatorsKit`, `AppIntents`, `UserNotifications` … |
| legado-ios (Aminark) | 1 of 77 | 37 | 0 | `LegadoCore`, `AVFoundation`, `ImageIO`, `WebKit`, `CryptoKit`, `MediaPlayer`, `Photos`, `ReadiumShared` … |
| Grocy-SwiftUI (supergeorg) | 231 of 427 | 384 | 17 | `AppIntents`, `Vision`, `WebKit`, `AVFoundation`, `FoundationModels`, `ImageIO`, `Translation`, `WidgetKit` … |

### New apps that are only measured

Chosen by the same rule. Their errors aren't looked at, so this is the fairest number. When they were first compiled, 114 files had no errors. 0 of 6 compile completely. 123 of 416 files have no errors, which is 29%, or 49% of the 248 that could be tried.

| App | Files without errors | Tried | Only miss a file left out | Left out, for importing |
| --- | ---: | ---: | ---: | --- |
| CountriesSwiftUI (nalexn) | 24 of 36 | 32 | 2 | `EnvironmentOverrides`, `UserNotifications` |
| Edhita (tnantoka) | 10 of 20 | 15 | 1 | `GoogleMobileAds`, `AppTrackingTransparency`, `UserMessagingPlatform`, `Introspect`, `Ink`, `WebKit`, `SafariServices` |
| macai (Renset) | 14 of 86 | 40 | 9 | `CoreData`, `AttributedText`, `Highlightr`, `PDFKit`, `Sparkle`, `CloudKit`, `UserNotifications`, `SQLite3` … |
| V2exOS (isaced) | 4 of 20 | 8 | 0 | `V2exAPI`, `Kingfisher`, `MarkdownUI`, `KeychainAccess`, `SwiftUIIntrospect`, `RichText` |
| Hacker News (IronsideXXVI) | 10 of 21 | 16 | 2 | `Sparkle`, `WebKit`, `Security` |
| Cronica (eggerco) | 61 of 233 | 137 | 13 | `CronicaCore`, `NukeUI`, `CoreData`, `AppIntents`, `WidgetKit`, `CoreSpotlight`, `ActivityKit`, `EventKit` … |

## Everything

### App & Scenes

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `App` | ✅ works | ✅ works | ✅ works | ✅ works |
| `WindowGroup` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Settings` | ✅ works | ✅ works | ✅ works | ✅ works |
| `DocumentGroup` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Window` | ✅ works | ✅ works | ✅ works | ✅ works |
| `MenuBarExtra` | ✅ works | ✅ works | ✅ works | – |
| `Commands` | ✅ works | ✅ works | ✅ works | ✅ works |
| `CommandMenu` | ✅ works | ✅ works | ✅ works | ✅ works |
| `CommandGroup` | ✅ works | ✅ works | ✅ works | ✅ works |
| `SidebarCommands` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ScenePhase` | ✅ works | ✅ works | ✅ works | ✅ works |
| `#Preview` | ✅ works | – | – | – |

### State & Data Flow

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `@State` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@Binding` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@Environment` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@Observable / @Bindable` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@StateObject` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@ObservedObject` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@EnvironmentObject` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@AppStorage` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@SceneStorage` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@FocusState` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@FocusedValue` | ✅ works (gap) | ✅ works (gap) | ✅ works (gap) | ✅ works (gap) |
| `@FocusedBinding` | ✅ works (gap) | ✅ works (gap) | ✅ works (gap) | ✅ works (gap) |
| `@Namespace` | ✅ works | ✅ works | ✅ works | ✅ works |
| `PreferenceKey` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.task` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onAppear` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onDisappear` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onChange` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onReceive` | ✅ works | ✅ works | ✅ works | ✅ works |

### Layout & Geometry

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `VStack` | ✅ works | ✅ works | ✅ works | ✅ works |
| `HStack` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ZStack` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Spacer` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Divider` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Grid` | ✅ works | ✅ works | ✅ works (gap) | ✅ works |
| `GridRow` | ✅ works | ✅ works | ✅ works | ✅ works |
| `LazyVGrid` | ✅ works | ✅ works | ✅ works | ✅ works |
| `LazyHGrid` | ✅ works | ✅ works | ✅ works | ✅ works |
| `LazyVStack` | ✅ works | ✅ works | ✅ works | ✅ works |
| `LazyHStack` | ✅ works | ✅ works | ✅ works | ✅ works |
| `GeometryReader` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Layout` | ✅ works | ✅ works | ✅ works | ✅ works |
| `AnyLayout` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ViewThatFits` | ✅ works | ✅ works | ✅ works | ✅ works |
| `CGAffineTransform` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.frame` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.padding` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.overlay` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.background` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.aspectRatio` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.fixedSize` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.layoutPriority` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.ignoresSafeArea` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.containerRelativeFrame` | ✅ works | ✅ works | ✅ works | ✅ works |

### Structural Containers

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `List` | ✅ works | ✅ works | ✅ works (gap) | ✅ works |
| `ForEach` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ScrollView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ScrollViewReader` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Form` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Section` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Group` | ✅ works | ✅ works | ✅ works | ✅ works |
| `GroupBox` | ✅ works | ✅ works | ✅ works | ✅ works |
| `DisclosureGroup` | ✅ works | ✅ works | ✅ works | ✅ works |
| `OutlineGroup` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Table` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ContentUnavailableView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `HSplitView / VSplitView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `EditButton / .onDelete / .onMove` | ✅ works | ✅ works | ✅ works | ✅ works |

### Navigation & Chrome

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `NavigationStack` | ✅ works | ✅ works | ✅ works | ✅ works |
| `NavigationSplitView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `NavigationView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `NavigationLink` | ✅ works | ✅ works | ✅ works | ✅ works |
| `NavigationPath` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.navigationDestination` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.navigationTitle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `TabView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Tab / TabSection` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.toolbar` | ✅ works | ✅ works | ✅ works (gap) | ✅ works |
| `ToolbarItem` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.searchable` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.inspector` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.refreshable` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.swipeActions` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.badge` | ✅ works | ✅ works | ✅ works | ✅ works |

### Presentations & Menus

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `.sheet` | ✅ works | ✅ works | ✅ works (gap) | ✅ works |
| `.presentationDetents` | ✅ works | ✅ works | ✅ works (gap) | ✅ works |
| `.fullScreenCover` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.popover` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.alert` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.confirmationDialog` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.contextMenu` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Menu` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.fileImporter / .fileExporter` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ShareLink` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@Environment(\.dismiss)` | ✅ works | ✅ works | ✅ works | ✅ works |

### Controls & Inputs

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `Text` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Label` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Button` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Toggle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `TextField` | ✅ works | ✅ works | ✅ works | ✅ works |
| `SecureField` | ✅ works | ✅ works | ✅ works | ✅ works |
| `TextEditor` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Picker` | ✅ works | ✅ works | ✅ works | ✅ works |
| `DatePicker` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ColorPicker` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Slider` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Stepper` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ProgressView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Gauge` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Link` | ✅ works | ✅ works | ✅ works | ✅ works |
| `MultiDatePicker` | ✅ works | ✅ works | ✅ works | ✅ works |
| `PasteButton` | ✅ works | ✅ works | ✅ works | ✅ works |
| `RenameButton` | ✅ works | ✅ works | ✅ works | ✅ works |

### Drawing, Media & Animation

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `Image` | ✅ works | ✅ works | ✅ works | ✅ works |
| `AsyncImage` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Color` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Shape (Rect/Circle/Capsule/RoundedRect)` | ✅ works | ✅ works | ✅ works | ✅ works |
| `LinearGradient` | ✅ works | ✅ works | ✅ works | ✅ works |
| `RadialGradient` | ✅ works | ✅ works | ✅ works | ✅ works |
| `AngularGradient` | ✅ works | ✅ works | ✅ works | ✅ works |
| `MeshGradient` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Canvas / GraphicsContext / Path` | ✅ works | ✅ works | ✅ works | ✅ works |
| `TimelineView` | ✅ works | ✅ works | ✅ works | ✅ works |
| `withAnimation / .animation` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.transition / AnyTransition` | ✅ works | ✅ works | ✅ works | ✅ works |
| `PhaseAnimator / KeyframeAnimator` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.matchedGeometryEffect` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.visualEffect / .scrollTransition` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ImageRenderer` | ✅ works | ✅ works | ✅ works | ✅ works |

### Styling & Modifiers

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `.font / Font` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.lineLimit` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.foregroundStyle / .foregroundColor` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.tint` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.opacity` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.clipShape / .cornerRadius` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.border` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.shadow` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.buttonStyle / ButtonStyle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.pickerStyle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.textFieldStyle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.listStyle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.toggleStyle / ToggleStyle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.progressViewStyle / ProgressViewStyle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.tabViewStyle` | ✅ works | ✅ works | ✅ works | ✅ works |
| `ViewModifier` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Material (.ultraThinMaterial, etc.)` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.scaleEffect / .rotationEffect / .offset` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.blur / .blendMode / .mask` | ✅ works | ✅ works (gap) | ✅ works (gap) | ✅ works |
| `.glassEffect (Liquid Glass)` | ✅ works | ✅ works | ✅ works | ✅ works |

### Accessibility, Input & Services

| | Shared logic | Linux | Windows | Android |
| --- | --- | --- | --- | --- |
| `.accessibilityLabel / Hint / Value / Hidden` | ✅ works (gap) | ✅ works (gap) | ✅ works (gap) | ✅ works (gap) |
| `.onTapGesture` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onLongPressGesture` | ✅ works | ✅ works | ✅ works | ✅ works |
| `DragGesture / MagnificationGesture` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onHover` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onKeyPress / KeyPress` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.keyboardShortcut` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.draggable / .dropDestination` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.help (Tooltip)` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.disabled` | ✅ works | ✅ works | ✅ works | ✅ works |
| `.onSubmit` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@Environment(\.openURL)` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@Environment(\.colorScheme)` | ✅ works | ✅ works | ✅ works | ✅ works |
| `@Environment(\.layoutDirection)` | ✅ works | ✅ works | ✅ works | ✅ works |
| `Asset Catalog (.xcassets)` | ✅ works | ✅ works | ✅ works | ✅ works |
| `NativeRepresentable Escape Hatch` | ✅ works | ✅ works | ✅ works | ✅ works |

## Changing this

Add a check, name it in `Tools/compatibility/evidence.txt`, then run `python3 Tools/compatibility/scorecard.py render`. The comment at the top of `evidence.txt` explains the format.
