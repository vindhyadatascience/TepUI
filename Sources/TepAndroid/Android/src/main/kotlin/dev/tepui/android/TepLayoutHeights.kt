package dev.tepui.android

import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.IntrinsicMeasurable
import androidx.compose.ui.layout.IntrinsicMeasureScope
import androidx.compose.ui.layout.LayoutModifier
import androidx.compose.ui.layout.Measurable
import androidx.compose.ui.layout.MeasureResult
import androidx.compose.ui.layout.MeasureScope
import androidx.compose.ui.layout.layout
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.constrainHeight
import androidx.compose.ui.unit.dp
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.round
import org.json.JSONArray

// A custom `Layout` hears the height it is offered, and its views have the heights it gives them.

/** How high a layout is that asked for the height it is offered, in dp: `LayoutHeights` of the core. */
data class TepLayoutHeights(val least: Double, val ideal: Double, val most: Double, val offered: Double?, val answer: Double) {
    /** Until the layout has answered, what it would take at most. */
    fun at(offer: Double?): Double = when {
        offer == null -> ideal
        offered != null && abs(offered - offer) < 0.5 -> min(answer, offer)
        else -> min(max(offer, least), max(most, least))
    }
}

/** What the layout around a slot gives its view, and asks about it: a width, or null for none, and a height. */
data class TepSlotHeights(val placed: Double?, val asked: List<Pair<Double?, Double>>)

private fun JSONArray.doubles(): List<Double> = List(length()) { getDouble(it) }

internal fun tepLayoutHeights(sent: JSONArray): TepLayoutHeights =
    sent.doubles().let { TepLayoutHeights(it[0], it[1], it[2], it[3].takeIf { offered -> offered >= 0 }, it[4]) }

internal fun tepSlotHeights(placed: Double, asked: JSONArray?): TepSlotHeights? {
    val questions = asked?.doubles().orEmpty().chunked(2) { (width, height) -> width.takeIf { it >= 0 } to height }
    return if (placed.isNaN() && questions.isEmpty()) null else TepSlotHeights(placed.takeIf { !it.isNaN() }, questions)
}

private fun Density.dp(pixels: Int): Double = round(pixels / density).toDouble()
private fun Density.pixels(length: Double): Int = min(length, 100_000.0).dp.roundToPx()

/** What was told last. Each size is told at once: one that waits could be taken for that at the next width. */
private class TepToldSizes(val handle: Long, val bridge: TepEventBridge) {
    var own: Pair<Double, Double>? = null
        private set
    private var answers: List<TepSlotAnswer> = emptyList()

    fun tell(size: Pair<Double, Double>) {
        if (size == own) return
        own = size
        bridge.onSizeChanged(handle, size.first, size.second)
    }

    fun answer(all: List<TepSlotAnswer>) {
        if (all == answers) return
        answers = all
        all.forEach { bridge.onSizeAnswered(handle, it.width, it.height, it.size.first, it.size.second) }
    }
}

private data class TepOfferedHeight(val heights: TepLayoutHeights, val told: TepToldSizes) : LayoutModifier {
    override fun MeasureScope.measure(measurable: Measurable, constraints: Constraints): MeasureResult {
        val offer = if (constraints.hasBoundedHeight) dp(constraints.maxHeight) else null
        val height = constraints.constrainHeight(pixels(heights.at(offer)))
        val placeable = measurable.measure(constraints.copy(minHeight = height, maxHeight = height))
        told.tell(dp(placeable.width) to (offer ?: 0.0))
        return layout(placeable.width, placeable.height) { placeable.place(0, 0) }
    }

    override fun IntrinsicMeasureScope.minIntrinsicHeight(measurable: IntrinsicMeasurable, width: Int): Int = pixels(heights.least)
    override fun IntrinsicMeasureScope.maxIntrinsicHeight(measurable: IntrinsicMeasurable, width: Int): Int = pixels(heights.ideal)
}

/** The container of the views of a layout: tells the height it is offered, 0 if that is unlimited, in place of its own. */
@Composable
internal fun Modifier.tepOfferedHeight(handle: Long, heights: TepLayoutHeights, bridge: TepEventBridge): Modifier {
    val told = remember(handle, bridge) { TepToldSizes(handle, bridge) }
    return then(TepOfferedHeight(heights, told))
}

private data class TepSlotAnswer(val width: Double?, val height: Double, val size: Pair<Double, Double>)

/**
 * A slot: its view has the height that the layout gave it, and the slot tells the one that the view has by itself.
 * Compose measures a view once in a pass, but tells its least and ideal sizes as often as one likes.
 */
@Composable
internal fun Modifier.tepSlot(handle: Long, slot: TepSlotHeights?, fillsWidth: Boolean, fillsHeight: Boolean, bridge: TepEventBridge): Modifier {
    val told = remember(handle, bridge) { TepToldSizes(handle, bridge) }
    return layout { measurable, constraints ->
        // Some views, such as lazy ones, can't tell theirs. Lines of text and controls aren't cut: they reach past the height.
        fun ideal(width: Int): Int? = runCatching { measurable.maxIntrinsicHeight(width) }.getOrNull()
        fun least(width: Int): Int = runCatching { measurable.minIntrinsicHeight(width) }.getOrDefault(0)
        val wide = if (slot == null) 0 else runCatching { measurable.maxIntrinsicWidth(Constraints.Infinity) }.getOrDefault(constraints.maxWidth)
        val across = if (constraints.hasFixedWidth) constraints.maxWidth else min(wide, constraints.maxWidth)
        val limits = slot?.placed?.let { placed ->
            val height = max(pixels(placed), least(across))
            constraints.copy(minHeight = if (fillsHeight) height else 0, maxHeight = height)
        } ?: constraints
        val natural = if (slot?.placed == null) null else ideal(across)
        val answers = slot?.asked.orEmpty().map { (askedWidth, askedHeight) ->
            val room = askedWidth?.let { pixels(it) } ?: wide
            val high = pixels(askedHeight)
            val low = least(room)
            val size = if (fillsHeight) max(high, low) else (ideal(room) ?: high).let { min(max(high, low), max(it, low)) }
            // At this height: one of a fixed ratio is narrower in a lower room.
            val own = if (fillsWidth) room else min(runCatching { measurable.maxIntrinsicWidth(size) }.getOrDefault(wide), room)
            TepSlotAnswer(askedWidth, askedHeight, dp(own) to dp(size))
        }
        // The last: a view that is asked for a size after this is measured again, and that would have no end.
        val placeable = measurable.measure(limits)
        val height = if (slot?.placed == null) dp(placeable.height) else natural?.let { dp(it) } ?: told.own?.second ?: dp(placeable.height)
        told.tell(dp(placeable.width) to height)
        told.answer(answers)
        layout(placeable.width, placeable.height) { placeable.place(0, 0) }
    }
}
