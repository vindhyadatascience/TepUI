package dev.tepui.android

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.Layout
import androidx.compose.ui.layout.AlignmentLine
import androidx.compose.ui.layout.FirstBaseline
import androidx.compose.ui.layout.HorizontalAlignmentLine
import androidx.compose.ui.layout.LastBaseline
import androidx.compose.ui.layout.Measured
import androidx.compose.ui.layout.Placeable
import androidx.compose.ui.layout.layout
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.constrainHeight
import androidx.compose.ui.unit.dp
import kotlin.math.max

/**
 * An `HStack` with a `Spacer` or a `.layoutPriority`: the views get their widths first, and the spacers share what is left. The weights of a
 * `Row` can't do that, since a view that uses less than its share leaves a gap. Of several texts the longest gives way.
 * A view of higher priority leaves the others the least width that they can have.
 */
@Composable
internal fun TepSpacedRow(node: TepWidgetNode, store: TepStore, bridge: TepEventBridge, modifier: Modifier, alignment: Alignment.Vertical) {
    val views = node.children.map { store.nodes[it] }
    val lengths = node.children.map { textLength(it, store) }
    fun priority(index: Int) = views[index]?.layoutPriority ?: 0f
    val order = views.indices.filter { views[it]?.kind != "spacer" }.sortedWith(compareBy({ -priority(it) }, { lengths[it] }))
    Layout(
        content = {
            node.children.forEachIndexedKeyed { index, child ->
                if (views[index]?.kind == "spacer") {
                    Spacer(Modifier)
                } else {
                    val height = if (tepFills(child, store, horizontal = false)) Modifier.fillMaxHeight() else Modifier
                    Box(height, propagateMinConstraints = true) { TepRenderNode(child, store, bridge) }
                }
            }
        },
        modifier = modifier,
    ) { measurables, constraints ->
        val gap = node.spacingDp.dp.roundToPx()
        val widths = views.map { if (it?.kind == "spacer") (it.widthDp ?: it.minLengthDp ?: 0f).dp.roundToPx() else 0 }.toIntArray()
        var left = constraints.maxWidth - gap * (views.size - 1) - widths.sum()
        val placeables = arrayOfNulls<Placeable>(views.size)
        val least = IntArray(views.size)
        if (constraints.hasBoundedWidth) for (index in order) if (order.any { priority(it) > priority(index) }) {
            // Some views, such as lazy ones, can't tell theirs.
            val its = runCatching { measurables[index].minIntrinsicWidth(constraints.maxHeight) }.getOrDefault(0)
            // A text can be as short as an ellipsis.
            least[index] = if (views[index]?.kind == "text") minOf(its, 16.dp.roundToPx()) else its
        }
        order.forEachIndexed { place, index ->
            val sharing = if (lengths[index] == 0) 1 else order.drop(place).count { priority(it) == priority(index) }
            val kept = order.drop(place).filter { priority(it) < priority(index) }.sumOf { least[it] }
            val most = if (constraints.hasBoundedWidth) max(left - kept, 0) / sharing else Constraints.Infinity
            val placeable = measurables[index].measure(Constraints(maxWidth = most, maxHeight = constraints.maxHeight))
            placeables[index] = placeable
            widths[index] = placeable.width
            left -= placeable.width
        }
        if (constraints.hasBoundedWidth) {
            var spacers = views.count { it?.kind == "spacer" && it.widthDp == null }
            views.forEachIndexed { index, view ->
                if (view?.kind != "spacer" || view.widthDp != null) return@forEachIndexed
                val more = max(left, 0) / spacers--
                widths[index] += more
                left -= more
            }
        }
        val width = (widths.sum() + gap * (views.size - 1)).coerceIn(constraints.minWidth, constraints.maxWidth)
        val line = tepBaseline(node)
        val above = if (line == null) 0 else placeables.maxOfOrNull { it?.tepHeightAbove(line) ?: 0 } ?: 0
        val height = (placeables.maxOfOrNull { if (it == null) 0 else if (line == null) it.height else above + it.height - it.tepHeightAbove(line) } ?: 0).coerceIn(constraints.minHeight, constraints.maxHeight)
        layout(width, height) {
            var x = 0
            widths.forEachIndexed { index, wide ->
                placeables[index]?.run { placeRelative(x, if (line == null) alignment.align(this.height, height) else above - tepHeightAbove(line)) }
                x += wide + gap
            }
        }
    }
}

/** The line of text by which a row aligns its views, if it does. */
internal fun tepBaseline(row: TepWidgetNode): HorizontalAlignmentLine? = when (row.verticalAlignment) {
    "firstTextBaseline" -> FirstBaseline
    "lastTextBaseline" -> LastBaseline
    else -> null
}

/** A view without text stands on the line. */
internal fun Measured.tepHeightAbove(line: HorizontalAlignmentLine): Int = get(line).takeIf { it != AlignmentLine.Unspecified } ?: measuredHeight

/** Gives what is in it the height that it wants. Some views, such as lazy ones, can't tell theirs; they get what there is. */
internal fun Modifier.tepIdealHeight() = layout { measurable, constraints ->
    val ideal = runCatching { measurable.maxIntrinsicHeight(constraints.maxWidth) }.getOrNull()?.let(constraints::constrainHeight)
    val placeable = measurable.measure(if (ideal == null) constraints else constraints.copy(minHeight = ideal, maxHeight = ideal))
    layout(placeable.width, placeable.height) { placeable.place(0, 0) }
}
