# Layout evaluation cases (`layout.*`)

Platform-neutral cases for SwiftUI stack layout along the main axis: `Spacer`, flexible views
and compression. Each case states what SwiftUI renders. Every backend is scored against the
same expectation. All cases live in one view, `TepSpacerDemoView`
(`Examples/TepNativeDemo/TepNativeDemo.swift`):

| Target | Session export | How to run |
| --- | --- | --- |
| WinUI 3 (desktop) | `tepui_demo_create_winui_spacer_session` | `TepWinUI.Harness --scenario spacer` (automated; measures positions) |
| Linux GTK4 (desktop) | `TepSpacerDemoView` (`TepApp`) | `GTK4Harness --scenario spacer` (automated; measures `gtk_widget_compute_bounds`) |
| Android phone / tablet / desktop | `tepui_demo_create_android_spacer_session` | `Examples/AndroidDemo`: `TepJniBridge.createSession("tepui_demo_create_android_spacer_session")` |

Every case sits inside `VStack(alignment: .leading, spacing: 16) { ... }.padding(16)`. A
"row" below is that VStack's content width.

| Case | SwiftUI source | Expected (all form factors) |
| --- | --- | --- |
| `layout.spacer.push-trailing` | `HStack { Text("Leading"); Spacer(); Text("Trailing") }` | "Leading" starts at the row's leading edge, "Trailing" ends at its trailing edge. |
| `layout.spacer.center-between` | `HStack { Spacer(); Text("Centered by spacers"); Spacer() }` | The text is centered in the row: the two Spacers split the free space equally. |
| `layout.page-height` | `VStack { Text("Above"); Spacer(); Text("Below") }` as the page of a `TabView`, and one like it pushed on a `NavigationStack` | The Spacer stretches: one text is at the top of the page and the other at its bottom. |
| `layout.text-line` | `HStack(alignment: .firstTextBaseline)`, `.lastTextBaseline`, `Grid(alignment: .leadingFirstTextBaseline)` with texts of several sizes and lines, a button, a symbol, a color and a stack | They stand on one line of text. A view without text stands on it with its lower edge. |
| `text.truncation` | `.lineLimit(1).truncationMode(.head)`, `.middle` | The end stays, or the start and the end, with an ellipsis for what is missing. A screen reader says the whole text. |
| `layout.flexible.textfield-fills-row` | `HStack { Text("Name"); TextField("Flexible field", text:) }` | The field starts after the label and fills the rest of the row. |
| `layout.flexible.equal-max-width` | `HStack { Button("Half A"){}.frame(maxWidth: .infinity); Button("Half B"){}.frame(maxWidth: .infinity) }` | The two frames have equal widths that together fill the row (minus spacing). Each button keeps its own size in the middle of its frame (measured on macOS 27; `.buttonSizing(.flexible)` is what widens one). |
| `layout.flexible.framed-controls` | Every kind of control with `.frame(maxWidth: .infinity, maxHeight: .infinity)`, four in a row and four such rows in a `VStack`; a button in `.frame(width: 200, height: 80, alignment: .bottomTrailing)` | The rooms are equal. Each control keeps its height in the middle of its room; buttons, menus, links, pickers, a switch without its label and a spinner keep their width too. The frame's alignment places a control elsewhere. What is drawn around the frame doesn't replace the control's own look. |
| `layout.spacer.min-length` | `HStack(spacing: 0) { Text("Cramped label that is wide"); Spacer(minLength: 40); Text("B") }.frame(width: 160)` | The row stays within 160pt. There's a gap of at least 40pt before "B", and the long label wraps onto more lines instead of pushing "B" out. |
| `layout.spacer.push-footer` | `VStack { Text("Top"); Spacer(); Text("Footer") }.frame(height: 160)` | "Footer" sits at the bottom of the 160pt box, so its bottom is 160pt below the top of "Top". |
| `layout.frame.center` | `Text("Framed center").padding(8).frame(width: 220, height: 60)` | The frame is 220×60 with the padding inside it, and the text is centered in it. |
| `layout.frame.alignment` | `Text("Framed leading").frame(width: 220, height: 40, alignment: .leading)` | The text starts at the frame's leading edge and is centered vertically. |
| `layout.frame.minimum` | `Text("7").frame(minWidth: 60, minHeight: 34)` | The frame is 60×34 and the text is centered in it, or at its `alignment:`. A longer text makes the frame wider. |
| `layout.frame.padding` | `VStack { … }.padding(.leading, 30).frame(width: 150)` | 150 wide with the padding in it: the content has 120. The same for colors, controls and `minWidth`. Padding after the frame is around it: `.frame(width: 40).padding(2).background(…)` is 44 wide. |
| `layout.frame.chain` | `Color.blue.frame(width: 40, height: 50).padding(20).background(.white)`, and with `.padding(-10)` | 80×90, with the color only in the middle. Negative padding makes the background smaller than the view: 20×30. |
| `layout.frame.stack` | `VStack(alignment: .leading) { … }.frame(width: 200)` with narrower children | The children line up with each other, and the frame's alignment places them as one block: centered here. The same for `maxWidth: .infinity` and for an `HStack` in a higher frame. |
| `layout.frame.layers` | `Text(…).background(shape).frame(maxWidth: .infinity, alignment: .trailing)`, the same with an `.overlay`, and a `ZStack` in a larger frame | The view with its background or overlay, or the layers of the `ZStack`, sit at the frame's alignment as one block; the layers keep their places to each other. |
| `layout.fixed-size.stack` | `HStack { Text(…); buttons.fixedSize(horizontal: true, vertical: false) }` in a narrow frame | The buttons keep their natural width and the text gives way. |
| `layout.spacer.priority` | `VStack(spacing: 0) { Color.red; Spacer(minLength: 20) }.frame(width: 40, height: 100)` | The color is 80 tall: a Spacer gets only what the other views leave, and at least its minimum. Two colors share those 80. A view with a maximum width leaves the rest to the Spacer. Measured on macOS 15.8.2, apart from the maximum. |
| `layout.aspect-ratio.spacer` | `VStack { Canvas { … }.aspectRatio(1, contentMode: .fit); Spacer() }.frame(width: 120, height: 200)` | The canvas is 120×120 and the Spacer has the rest. The same in an HStack, and around a GeometryReader or a container of such a view. |
| `layout.aspect-ratio.share` | `VStack { Color.green.aspectRatio(1, contentMode: .fit); Color.orange }.frame(width: 120, height: 200)` | The first view fits its half: 100×100. |
| `layout.aspect-ratio.frame` | `Color.red.aspectRatio(1, contentMode: .fit).frame(width: 120, height: 60)` | 60×60, centered in the frame. |
| `layout.aspect-ratio.scroll` | `ScrollView { Canvas { … }.aspectRatio(2, contentMode: .fit) }` | As wide as the ScrollView and half as high. |
| `layout.overlay.fits` | `Canvas { … }.aspectRatio(1, contentMode: .fit).overlay(alignment: .leading) { Meter() }` | The view alone decides the size. A meter that takes all the height on offer is as tall as the view, also after the view gets smaller. |
| `layout.overlay.larger` | `Color.red.frame(width: 40, height: 20).overlay { Color.green.frame(width: 60, height: 60) }` | The overlay is drawn whole, past the view's edges by its alignment, and moves nothing. |
| `layout.overlay.text` | `Color.red.frame(width: 80, height: 60).overlay { Text("Several words here") }` | The text wraps at the view's width. A background behind a text is as large as the text. |

Also implied by the cases above, and checked on WinUI:
- A stack containing a `Spacer` takes all the length offered **along its axis only**. An HStack
  with a Spacer is full-width but not full-height.
- A window centers content that isn't greedy. A screen whose root VStack has a Spacer fills the
  window's height.

## Scorecard

| Case | WinUI 3 | GTK4 (Linux) | Android phone | Android tablet | Android desktop |
| --- | --- | --- | --- | --- | --- |
| `layout.spacer.push-trailing` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.spacer.center-between` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.flexible.textfield-fills-row` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.flexible.equal-max-width` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.flexible.framed-controls` | pass (harness, `framedcontrols`) | not checked (some of the controls: `GTK4LiveLayoutTests`) | not checked | not checked | not checked |
| `layout.spacer.min-length` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.spacer.push-footer` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.frame.center` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.frame.alignment` | pass | pass (`GTK4Harness --scenario spacer`) | pass (device + Robolectric `w360dp`) | pass (Robolectric `w860dp`) | pass (Robolectric `w1280dp`) |
| `layout.frame.minimum` | pass (`TepWinUI.Harness --scenario spacer`) | not checked | not checked | not checked | not checked |
| `layout.spacer.priority` | pass (`TepWinUI.Harness --scenario spacerpriority`) | not checked | not checked | not checked | not checked |
| `geometry.position.reader` (`GeometryProxy.frame(in:)` in the window and in a `.coordinateSpace`, also after a move) | pass (`TepWinUI.Harness --scenario positions`) | not checked | not checked | not checked | not checked |
| `geometry.position.guide` (an `AlignmentID` guide in a stack, a Layout stack, an overlay, a background or a frame) | pass (`TepWinUI.Harness --scenario positions`) | not checked | not checked | not checked | not checked |
| `geometry.position.placed` (`.position` centers a view on a point, with its own `.offset`, also once it or its size changed by itself) | pass (`TepWinUI.Harness --scenario positions`) | pass (`GTK4LiveLayoutTests/livePlacedViewGrows`) | pass (device test `positions`) | not checked | pass (Robolectric `aViewStaysCenteredOnItsPositionWhateverItsSize`) |
| `geometry.position.shift` (a move by a share of the view's own size, as `.move(edge:)` does in an own transition, follows the size at once) | pass (`TepWinUI.Harness --scenario positions`) | not checked | not checked | not checked | not checked |
| `geometry.position.scroll` (a position follows the scroll view around it) | pass (`TepWinUI.Harness --scenario positions`) | not checked | not checked | not checked | not checked |
| `layout.aspect-ratio.*` | pass (`TepWinUI.Harness --scenario aspectratio`) | pass (`GTK4LiveBackendTests`, `aspectRatios`) | pass (device, screen `ratios`) | not checked | not checked |
| `layout.overlay.*` | pass (`TepWinUI.Harness --scenario overlaysizes`) | pass (`GTK4LiveBackendTests`, `liveLayoutCases`) | pass (device, screen `layoutCases`) | not checked | not checked |
| `layout.frame.padding` | pass (`TepWinUI.Harness --scenario paddedframes`) | pass (`GTK4LiveBackendTests`, `liveLayoutCases`) | pass (device, screen `layoutCases`) | not checked | not checked |
| `layout.frame.chain` | pass (`TepWinUI.Harness --scenario chains`) | positive padding: pass (`GTK4LiveLayoutTests`, `livePaddingAroundFrames`) | not checked | not checked | not checked |
| `layout.frame.stack` | pass (`TepWinUI.Harness --scenario stackframes`) | pass (`GTK4LiveBackendTests`, `liveLayoutCases`) | pass (device, screen `layoutCases`) | not checked | not checked |
| `layout.frame.layers` | pass (`TepWinUI.Harness --scenario stackframes`) | not checked | not checked | not checked | not checked |
| `layout.fixed-size.stack` | pass (`TepWinUI.Harness --scenario fixedsize`) | pass (`GTK4LiveBackendTests`, `liveLayoutCases`) | pass (device, screen `layoutCases`) | not checked | not checked |
| `layout.place-anchor` | A custom `Layout` that proposes the whole width to a `Text` and places it with `anchor: .top` | The text's middle stands at the point, however narrow it is, and doesn't move on its own. A layout that measures at two widths and picks the place by the answer settles at once. WinUI: harness `layoutplace`. |
| `layout.heights` | A custom `Layout` that takes the height it is offered and shares it out between a view that fills and a `Text`, under a text in a box lower than the window, and in a `ScrollView`; one as high as its view, but no higher than three quarters of what it is offered, between two texts; one that places each view with the height it measured, with a view that grows by itself; and one that asks its view, a text over a square, for its height at a height of 0 and at the one it can have, and puts a text under it | In the box the layout has the room under the text, and its row ends the box, also after the box has changed. In the `ScrollView` it is offered no height and has its own ideal one. The one with a greatest height has it where there is room, and three quarters of the room where there is less, without getting lower and lower. The view that grows is shown whole, and the one after it moves down. The square is as large as the texts leave room for, and the text under it is in the box, also with a gauge over the square whose `GeometryReader` drew it for a larger one. It isn't shown before it has its size. A new height alone evaluates no view. `LayoutHeightTests`; WinUI: harness `layoutheights`. Linux: `GTK4LiveBackendTests`, `layoutHeights`. Android: device, screen `heights`. |
| `layout.stack-lines` | A `VStack` of texts, buttons and a nested stack in a `.frame(height:)` too low for them; one with a text of several lines, one with a `Color` that has a `.frame(height:)` of its own; an `HStack` in a frame too narrow; two buttons whose labels have a `frame(maxWidth: .infinity)` in a `ScrollView(.horizontal)`; a `Menu` with `.buttonStyle(.plain)` | No line of text and no button is cut: they keep their height and order. They reach past the frame at the ends that its alignment leaves, both with the usual `.center`, only the bottom with `.top`, and can still be clicked there. The `Color` keeps its height. The text of several lines gives way first, to no less than one line. The row still shortens its text. In the row that scrolls each button is as wide as its label needs, and the menu is no wider than its label (both checked on Windows only). WinUI: harness `tightstack`. Android: test `aStackThatIsTooLowCutsNothing`, seen on a phone. Linux: test `liveTextGivesLines`; only a `.frame(height:)` makes a text give up lines there, not a window that is too low. |
| `layout.fits-height` | `ViewThatFits(in: .vertical) { ….frame(height: 300); ….frame(height: 100) }` as the overlay of a box, in a higher window | A box of 200 shows the second view and one of 400 the first, also after the box has changed. In one of 60 the second view reaches past the box evenly. In a stack or scroll view that offers no limit, the window's height decides. WinUI: harness `fitsheight`. Linux: `GTK4LiveBackendTests`, `fitsHeight`. Android: device, screen `layout`. |
| `layout.fits-buttons` | `ViewThatFits(in: .vertical) { VStack(spacing: 4) { three buttons }; Text(…) }.controlSize(…)` for each size | In a box as high as three buttons and their spacing they are shown at their own height; in one 2 points lower the text is. WinUI: harness `fitsbuttons`. |
| `layout.fits-padding` | `ViewThatFits(in: .horizontal) { a view 100 wide; a short text }.padding(.horizontal, 16)` in boxes 132 and 124 wide | The padding is no room for the views: the wide one is shown in the first box, the short one in the second. `ViewThatFitsProposalTests`; WinUI: harness `fitsbuttons`. |
| `layout.fits-ideal` | `ViewThatFits(in: .horizontal) { Text(a long line).frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity); Text("short") }`, and with an `idealWidth` or `idealHeight` larger than the room | A frame counts with its ideal size, not with that of what is in it, and with no less than its smallest one: the long line is shown and wraps, the frame that wants more room than there is isn't. `FrameRoomTests`. |
| `layout.fits-custom-layout` | `ViewThatFits(in: .horizontal) { EqualColumns { two buttons }; VStack { two buttons } }`, where the `Layout` gives both columns the width of the widest button | It is asked for its ideal size, so in 340 points the buttons stand side by side, each half as wide; in 180 they stand one under the other. `FrameRoomTests`; WinUI: harness `fitsbuttons`. |
| `layout.fits-late-width` | The same in a box 420 wide, with a `frame(maxWidth:)` of 264 that is only known once the box has been laid out | The buttons fill the 264 points and stand in the middle of the box, not beside it. `MeasuredLayoutTests`; WinUI: harness `fitsbuttons`. |
| `layout.layout-in-row` | `LayoutInRowDemoView`: `HStack { Side { Text; Text("two") }; Color }` in a box 400 wide, where the `Layout` places its texts beside one another and the first text grows and shrinks | The `Layout` is as wide as its texts, which stay on one line, and the color has the rest of the row |
| `layout.measured` | `TepArrangementsDemoView`: `LazyHGrid`, `LazyHStack`, `OutlineGroup`, `HSplitView` and `VSplitView`, `AsyncImage`, `.border`, a `Circle()` in a room that isn't square, a `ViewModifier`, `AnyLayout`, `transformEffect`, `.layoutPriority`, `.containerRelativeFrame`, a size through a `PreferenceKey`, `Gauge` | Each is where SwiftUI puts it: a border lies inside the edge and takes no room, the padding before it is inside it, splits share their room, a circle is as wide as the shorter side, the text of higher priority stays whole, and two of a scroll view's width are half of it. `WindowSizeTests`, `NestedPaddingTests`; Windows harness `arrangements` |
| `layout.direction` | `DirectionsDemoView`: `.environment(\.layoutDirection, .rightToLeft)` on part of an app; an app in a language written that way is so as a whole | Rows, alignments, paddings, offsets, `.position`, grids, switches and sliders start at the right. A place in a view counts from its left: that of a tap or a drag, how far a drag has moved, and `GeometryProxy.frame(in:)` (measured on a Mac). Shapes that don't say otherwise (`layoutDirectionBehavior`) and gradients are mirrored, and so are `.rotationEffect`, `.transformEffect` and `.rotation3DEffect` with the way they turn and their corner or anchor (measured on iOS 27); pictures, text, angular gradients and what a `Canvas` draws are not. `chevron.forward` points to the left, `chevron.right` does not. A sheet goes the way of the view that opens it. An offset is mirrored and a drag isn't, so a view that follows the pointer needs the other sign. WinUI: harness `directions`; the window keeps its buttons at the right |

For the overlay cases, Linux and Android check only the center alignment of a larger overlay, not a
meter in a view that gets smaller, nor the size of a background behind a text.

WinUI results come from the live harness on Windows 11 (`TepStackLayoutPanel`). GTK4 results come
from `GTK4Harness --scenario spacer` and `--scenario layout` under `G_DEBUG=fatal-criticals xvfb-run`
measuring allocated pixel bounds via `gtk_widget_compute_bounds` (alongside `GTK4LiveBackendTests`).
Android phone, tablet (`w860dp-h800dp`), and desktop (`w1280dp-h800dp`) results are verified in CI
by `TepComposeConformanceTest` (Robolectric + Compose UI Test) and live on Galaxy A17.
