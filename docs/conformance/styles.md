# Control styles, tint, badges and images (`styles.*`)

Platform-neutral cases using `TepStylesDemoView` (`Examples/TepNativeDemo`). The view
uses `Image("tepui-sample")`, which loads `Assets/tepui-sample.png` next to the app. The WinUI
harness generates that image: 160×80, red left half, blue right half.

| Case | SwiftUI source | Expectation | WinUI 3 | GTK4 (Linux) | Android |
| --- | --- | --- | --- | --- | --- |
| `styles.button-shapes` | `.buttonBorderShape` with `.roundedRectangle(radius:)`, `.capsule` and `.circle` (`PageLooksDemoView`) | The button has these corners. A capsule's are half its height, and a circle with an icon is as wide as high. A plain button has no shape. | harness `pagelooks` | not checked | not checked |
| `styles.background.moves` | `Text(…).background(…)` with `.offset`, `.scaleEffect`, `.opacity`, or placed by a custom `Layout` | The background moves, grows and fades with its text. | harness `moved` | not checked | not checked |
| `styles.picker-segmented` | `Picker(…).pickerStyle(.segmented)` | One row of mutually exclusive segments; choosing one updates the binding. | harness `styles` (`SelectorBar`) | harness `styles` (`GtkBox.linked` `GtkToggleButton`s) | verified on device (`FilterChip` row) |
| `styles.picker-segmented-picture` | `Picker(…) { Image(systemName: "tablecells").tag(true).accessibilityLabel("Table") … }.pickerStyle(.segmented)` | An option that is only a symbol shows it, and is called by its accessibility label, or by its tag without one. Other picker styles show that name as text. | harness `styles` (with a tooltip; the name where the symbol is unknown; the symbol and the name under "More") | test `pickerOfPictures` | test `segmentsShowPicturesCalledByTheirText` |
| `styles.picker-segmented-overflow` | the segmented picker in a space narrower than its options | Options that do not fit move to a More menu; the selected one is always shown, and all return when there is room. | harness `styles` (`SelectorBar` and `DropDownButton`) | not implemented | not implemented |
| `styles.picker-segmented-narrow` | the segmented picker in a space where not even one option fits beside the More menu | The selected option ends in an ellipsis; the others are under More. | harness `styles` (`SelectorBarItem`, `TextTrimming`) | not checked | not checked |
| `styles.picker-segmented-edge` | the segmented picker | Its first label, not the room before it, lines up with the views above and below. | harness `styles` | not applicable (segments have a border) | not applicable (segments have a border) |
| `styles.link-label` | `Link(destination: …) { HStack { Image(…); Text("Our site") } }` | The link shows its label, not its address, and is named by it. | harness `styles` (`HyperlinkButton`) | not checked | not checked |
| `styles.link-bordered` | `Link("Our terms", destination: …).buttonStyle(.bordered)` | The link is a push button, as high as the others. | harness `styles` (`Button`) | not checked | not checked |
| `styles.menu-prominent` | `Menu("Main") { … }.buttonStyle(.borderedProminent)` | The menu's button is filled with the accent color, as a prominent button is, and keeps its arrow. | harness `styles` (`DropDownButton`) | not checked | not checked |
| `styles.field-height` | `TextField(…).textFieldStyle(.roundedBorder)` | On Windows a one-line field is 32 high, like the buttons beside it. | harness `styles` | platform default | platform default |
| `styles.picker-inline` | `Picker("Flavor", …).pickerStyle(.inline)` | Every option is shown under the label, with the selected one marked; choosing one updates the binding. | harness `styles` (`RadioButtons`) | harness `styles` (grouped `GtkCheckButton` radios) | verified on device (`RadioButton` rows) |
| `styles.button-height` | Bordered buttons with an icon, small text or body text | On Windows every bordered button is at least 32 high, so a row of them lines up; a plain button hugs its label and a smaller `.frame(height:)` wins. | harness `styles` | platform default | platform default |
| `controls.button-symbol` | `Button("Title", systemImage:)` | The symbol is beside the title. With `.labelStyle(.iconOnly)` it is alone, and the title is what a screen reader says. | harness `textediting` | not checked | not checked |
| `styles.textfield` | `.textFieldStyle(.plain)`, `.textFieldStyle(.roundedBorder)` | A plain field has no box or border; a rounded-border field keeps its box. | harness `styles` | harness `styles` (`.flat` vs default `GtkEntry`) | verified on device (`BasicTextField` vs `OutlinedTextField`) |
| `styles.tint` | `Toggle(…).tint(.orange)` | The control's accent (the switch's on track) is the tint color. | harness `styles` (lightweight accent resources) | harness `styles` (scoped CSS `:checked` tint) | verified on device (`SwitchDefaults.colors` orange track) |
| `styles.list-inset` | `List { … }.listStyle(.inset)` | Rows sit on a rounded card inset from the edges. | harness `styles` | harness `styles` (`.boxed-list` `GtkListBox`) | verified on device (rounded tonal `Surface` card + dividers) |
| `styles.badge` | `Text("Inbox").badge(3)` in a List; `.tabItem { … }.badge(2)` | The row shows a 3 at its trailing edge, and the tab shows a 2. | harness `styles` (`InfoBadge`) | harness `styles` (label + tab badge) | verified on device (`Badge` trailing in List + `BadgedBox` on `NavigationBarItem`) |
| `styles.badge-text` | `NavigationLink { … } label: { … }.badge("Home")` and `Text("Three").badge(3)` in a `Form` | The word is written before the arrow, the link is a card as one without a badge, and the text of the row is at its start. | harness `everydayforms` | not checked | not checked |
| `styles.image-mode` | `Image("tepui-sample").resizable().aspectRatio(contentMode: .fit / .fill).frame(width: 80, height: 60)` | Named images load. With `.fit` the whole image fits inside the frame; with `.fill` it covers the frame, and without `.clipped()` it overflows. | harness `styles` (`Stretch.Uniform` / `UniformToFill`) | harness `styles` (`GtkPicture` `contain` / `cover`) | verified on device (Android `assets/` loader + `ContentScale.Fit` / `Crop`) |
| `styles.image-fit` | `Image(…).resizable().scaledToFit()`, `.scaledToFill()`, `.aspectRatio(2, contentMode: .fit)` | The same as `aspectRatio(contentMode:)`. With a ratio of the app's, the image is stretched to that. | harness `picturemodes` | not checked | not checked |
| `symbols.resizable` | `Image(systemName:).resizable().scaledToFit()` and `.scaledToFill()` in `.frame(width: 50, height: 30)` | The symbol is 30 high in the first, and 50 wide and cut in the second. | harness `textlayouts` | not checked | test `aResizableSymbolFillsItsFrame` |
| `styles.template-image` | `Image(…).renderingMode(.template)`, alone, with `.foregroundStyle`, tiled, an SVG file, in a prominent button | Its shape is drawn in the foreground color, which is that of the button in one, and changes with it. | harness `picturemodes` | not checked | not checked |
| `styles.svg-style-sheet` | `Image("tepui-styled")`, an SVG whose shapes take their fill from a `<style>` sheet by class | The shapes are drawn in their colors. | harness `vector`; `SvgStylesTests` | not checked | not checked |
| `styles.line-room` | `Text(…).lineLimit(2, reservesSpace: true)`, `.lineLimit(2...)` | A shorter text is as high as two lines of its font. | harness `growingfields` | `GTK4LiveLayoutTests` | Android device test |
| `styles.minimum-scale` | `Text(…).lineLimit(1).minimumScaleFactor(0.5)` in a narrow frame | The line gets smaller until it fits, but no smaller than its limit: past that it ends in an ellipsis. A line that fits keeps its size. | harness `styles` | unit test | unit test |
| `styles.control-group` | `ControlGroup("Edit") { … }.controlGroupStyle(.menu)`, or a `ControlGroupStyle` of the app's | A button with the label opens a menu of the controls; the app's style gets the label and the controls. In other styles the controls are in a row, without the label. | unit test | unit test | device: a control group can be a menu |
| `styles.text-editor` | `TextEditor(text:).textEditorStyle(.plain)`; `.scrollContentBackground(.hidden).background(.yellow)` | The editor has no border. `.textFieldStyle` doesn't change it. The second has neither border nor background of its own, and the yellow stays under the pointer and with the keyboard in it. | harness `pages` | frame removed, not checked | device: a plain text editor shows its text |
| `styles.page-dots` | `TabView { … }.tabViewStyle(.page(indexDisplayMode: .never))` | The pages have no dots, and can still be swiped; a `TabView` of pages needs neither a selection nor tab items. `.indexViewStyle(.page(backgroundDisplayMode: .always))` puts a background behind the dots. | harness `pages`; swiping was not checked | tabs instead, which stay: there is no swipe | device: pages without dots |
| `styles.arrangement` | `ArrangementView { … } secondary: { … }.arrangementViewStyle(.split / .overlay)` | The views share the longer side in halves, or as `splitArrangementLayoutRatio`, `…LayoutSize` and `…FixedLayoutSize` say; the secondary view's wish goes first. In two compact size classes, or if the style's axes don't allow the split, there is only the primary view. In an overlay the primary view is in front. A fold of an Android display that is partly open comes between the two in both styles. `layoutPriority` doesn't choose whose wish goes first yet. | not checked | `liveArrangements` | device: an arrangement puts its views next to each other |
| `styles.asset-catalog` | `Image("Harness Logo")`, `Color("Brand/Warm")` from `Harness.xcassets` next to the app | A picture has the size in points that its scale gives it, and its dark version in the dark. A folder with a namespace is part of the name. | harness `assetcatalog` | size in points (test) | dark version verified on device |
| `styles.bar-text` | `.toolbarBackground(blue, for: .navigationBar)` with `.toolbarColorScheme(.dark, for: .navigationBar)` or `.toolbarForegroundStyle(green, for: .navigationBar)` | The bar's title and buttons are light, or green. Without a color of the bar's own the scheme changes nothing, as in SwiftUI. | harness `barlooks` | `GTK4LiveBarsTests` | unit test, from the picture |
| `styles.hidden-tab-bar` | `.toolbar(.hidden, for: .tabBar)` on a page of a tab, also one that was pushed | The tab bar is gone while that page shows, and the page has its room. Tabs in a sidebar stay. | harness `barlooks`, with `.tabBarOnly` | `GTK4LiveBarsTests`, with `.tabBarOnly` | unit test |
| `styles.badge-prominence` | `.badge(7)`, `.badge("new")` with `.badgeProminence(.standard)`, `.increased`, `.decreased` | Three looks that differ in color only; an increased one is red. | harness `askedlooks` | not checked | red badge and plain text on a device |
| `toolbar.hidden-bottom` | `.toolbar(.hidden, for: .bottomBar)` on a page, set and taken back | The items at the bottom go with their room, and come back. | harness `askedlooks` | not checked | not checked |
| `scrolling.clip` | `.scrollClipDisabled()` on a scroll view whose content reaches beyond it | What is beyond the edges shows; without the modifier it is cut off. | harness `askedlooks` | `GTK4LiveLayoutTests` | not checked |
| `text.by-writing` | `.multilineTextAlignment(strategy: .writingDirectionBased)` on two lines of Hebrew | The shorter line is at the right; without the modifier at the left. WinUI goes by the start of the whole text, not of each paragraph. | harness `askedlooks` | not checked | not checked |
| `styles.radio-row` | `Picker(…).pickerStyle(.radioGroup).horizontalRadioGroupLayout()` | The choices are side by side. | harness `barlooks` | `GTK4LiveBarsTests` | unit test |

Accepted without effect outside Apple's platforms: `.presentedWindowStyle`, `.presentedWindowToolbarStyle`,
`.windowToolbarLabelStyle` and
`.navigationSplitViewStyle(.prominentDetail)`. Styles of tables, text editors and split views can only be
chosen, and not written: Apple gives them nothing to draw either.

Entry points: `tepui_demo_create_winui_styles_session`, `tepui_demo_create_android_styles_session`.

WinUI notes:
- `.pickerStyle(.menu)` / `automatic` stays a `ComboBox`.
- `.listStyle(.sidebar)` uses compact rows on the pane background; `plain` / `automatic` rows are flush with the edges.
- `.tint` sets the Fluent lightweight-styling accent keys (switch, slider, check box, radio, accent button, hyperlink, progress) on the view, so the controls inside it use the tint too.
- A non-numeric `.badge("New")` is written as secondary text at a row's end, because `InfoBadge` can't display text. On a tab it is a dot.
- `Image(_ name:)` looks for `Assets/<name>` with an image extension next to the app. `Image(filePath:)` and URL images load from that location.

Asset catalogs, everywhere: of an image set the file with the highest scale is used, in the size in points that the
scale gives it, and the one for the dark appearance in the dark (not for images inside a `Text` or a `Canvas`). A set
that Xcode renders as a template, or `.renderingMode(.template)`, is drawn in the foreground color
(on Windows not inside a `Text` or a `Canvas`).
PDF files aren't drawn: export them as SVG or PNG. Next to a catalog, `name@2x.png` and
`name@3x.png` count as in Xcode.
