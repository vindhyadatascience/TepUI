package dev.tepui.android

import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.wrapContentHeight
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.shape.CornerSize
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.runtime.snapshots.SnapshotStateMap
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.RectangleShape
import androidx.compose.ui.layout.Layout
import androidx.compose.ui.layout.boundsInRoot
import androidx.compose.ui.layout.findRootCoordinates
import androidx.compose.ui.layout.layoutId
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.layout.positionInRoot
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalLayoutDirection
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import kotlin.math.ceil
import kotlin.math.roundToInt
import org.json.JSONArray

// A long `ForEach` builds only the rows near those that show; placeholders stand for the others (LazyRows.swift).
// The host leaves room for these and asks for them as they come near.

/** `LazyRowsSpan` in Swift: the rows a placeholder stands for, and those that are built. */
data class TepUnbuiltRows(
    val group: Long, val first: Int, val count: Int, val builtFirst: Int, val builtCount: Int, val builtWidgets: Int, val total: Int,
) {
    val builtEnd get() = builtFirst + builtCount

    /** Up to so many rows all are built as soon as the host asks for any (`_LazyRows.threshold` of `ComposeBackend.rowsBuiltFirst`). */
    val isShort get() = total <= 30

    /**
     * The rows to build while those from `first` to before `end` show, or null while the built ones reach half a page
     * beyond them. A page and a half is built each way.
     */
    fun needed(first: Int, end: Int): IntRange? {
        val page = end - first
        val isEnough = builtFirst <= maxOf(0, first - page / 2) && builtEnd >= minOf(total, end + page / 2)
        val margin = maxOf(page * 3 / 2, 10)
        if (page <= 0 || isEnough && builtCount <= 2 * (page + 2 * margin)) return null
        return maxOf(0, first - margin) until minOf(total, end + margin)
    }

    companion object {
        internal fun of(values: JSONArray?): TepUnbuiltRows? = values?.let {
            TepUnbuiltRows(it.getLong(0), it.getInt(1), it.getInt(2), it.getInt(3), it.getInt(4), it.getInt(5), it.getInt(6))
        }
    }
}

/** A long `ForEach` among the children of a container; its built widgets are those from `start` to before `end`. */
internal class TepLazyRun(val placeholder: Long, val rows: TepUnbuiltRows, val start: Int, val end: Int) {
    /** With the placeholders. */
    val children get() = (if (rows.builtFirst > 0) start - 1 else start) until (if (rows.builtEnd < rows.total) end + 1 else end)
}

internal fun tepLazyRuns(children: List<Long>, store: TepStore): List<TepLazyRun> {
    val runs = mutableListOf<TepLazyRun>()
    children.forEachIndexed { index, child ->
        val rows = store.nodes[child]?.unbuiltRows?.takeUnless { it.isShort } ?: return@forEachIndexed
        if (runs.lastOrNull()?.rows?.group == rows.group) return@forEachIndexed
        val start = if (rows.first < rows.builtFirst) index + 1 else index - rows.builtWidgets
        if (start >= 0 && start + rows.builtWidgets <= children.size) runs += TepLazyRun(child, rows, start, start + rows.builtWidgets)
    }
    return runs
}

/** Whether the view is scrolling to a row of these, or about to. Rows on the way aren't asked for, or that one would go. */
private fun TepLazyRun.isScrolledTo(siblings: List<Long>, store: TepStore): Boolean =
    store.scrollsTo?.let { target -> children.any { store.contains(siblings[it], target) } } == true

/** The rest of a short section, or rows in a container that isn't lazy here: all are built once this is composed. */
@Composable
internal fun TepRowsToCome(handle: Long, rows: TepUnbuiltRows, bridge: TepEventBridge) {
    LaunchedEffect(rows) { bridge.onRowsNeeded(handle, 0, rows.total) }
    Spacer(Modifier.height(48.dp * minOf(rows.count, 60)))
}

/** The views at the end of a long LazyHStack that aren't built yet, with room for them as the others need it. */
@Composable
internal fun TepColumnsToCome(handle: Long, rows: TepUnbuiltRows, spacing: Dp, bridge: TepEventBridge) {
    var each by remember(rows.group) { mutableFloatStateOf(0f) }
    val isFromRight = LocalLayoutDirection.current == LayoutDirection.Rtl
    // Compose doesn't lay out what is wider than 16 million pixels.
    val width = with(LocalDensity.current) { (each * rows.count - spacing.toPx()).coerceIn(0f, 10_000_000f).toDp() }
    Spacer(Modifier.width(width).onGloballyPositioned { own ->
        fun start(x: Float, room: Int) = if (isFromRight) room - x - own.size.width else x
        val row = own.parentLayoutCoordinates ?: return@onGloballyPositioned
        val page = own.findRootCoordinates().size.width
        val mean = start(own.positionInParent().x, row.size.width) / rows.builtCount
        if (mean <= 0f || page == 0) return@onGloballyPositioned
        if (each == 0f) each = mean
        val missing = page * 1.5f - start(own.positionInRoot().x, page)
        if (missing > 0) bridge.onRowsNeeded(handle, 0, minOf(rows.total, rows.builtEnd + maxOf(20, ceil(missing / mean).toInt())))
    })
}

// MARK: In a list

/** Items of a list that belong together: a child, the header or footer of a section, or all rows of a `ForEach`. */
internal class TepListPart(
    val start: Int,
    val count: Int,
    /** The child it is, or where its built rows are, among `siblings`. */
    val siblings: List<Long>,
    val index: Int,
    val run: TepLazyRun? = null,
    /** For a part of a section whose rows are items of the list. */
    val section: TepWidgetNode? = null,
    val isEdge: Boolean = false,
    /** How many rows of the list or section come before it. */
    val place: Int = 0,
) {
    /** The widget of the item `at` in this part; null if it isn't built. */
    fun widget(at: Int): Int? {
        if (run == null) return index
        val built = at - run.rows.builtFirst
        return if (built in 0 until run.rows.builtWidgets) run.start + built else null
    }

    fun key(at: Int): Any = if (index < 0) "top ${section?.handle}" else widget(at)?.let(siblings::get) ?: "${run?.rows?.group} $at"

    /** The row that the item `at` belongs to. */
    fun row(at: Int): Int = with(run!!.rows) {
        when {
            at < builtFirst -> at
            at < builtFirst + builtWidgets -> builtFirst + (at - builtFirst) * builtCount / builtWidgets
            else -> at - builtWidgets + builtCount
        }
    }
}

/** What the items of a list are. Each row of a long `ForEach` is one, built or not, so that the list keeps its place. */
internal class TepListItems(children: List<Long>, store: TepStore) {
    val parts = mutableListOf<TepListPart>()
    var count = 0
        private set

    /** Where the children and rows that are built are. */
    val places = mutableListOf<Pair<Long, Int>>()

    /** Whether rows of a section are items, which need other room between them than the sections. */
    val splitsSections get() = parts.any { it.section != null }

    init {
        addRows(children, 0, children.size, null, store)
    }

    private fun add(part: TepListPart) {
        parts += part
        count += part.count
    }

    private fun addRows(siblings: List<Long>, from: Int, to: Int, section: TepWidgetNode?, store: TepStore) {
        val runs = tepLazyRuns(siblings, store)
        var place = 0
        var index = from
        while (index < to) {
            val run = runs.firstOrNull { index in it.children }
            if (run != null) {
                val size = run.rows.total - run.rows.builtCount + run.rows.builtWidgets
                for (child in run.children) {
                    // The placeholders stand for the first and the last row.
                    places += siblings[child] to count + (run.rows.builtFirst + child - run.start).let { if (child < run.start) 0 else if (child < run.end) it else size - 1 }
                }
                add(TepListPart(count, size, siblings, run.start, run, section, place = place))
                place += size
                index = run.children.last + 1
                continue
            }
            val child = store.nodes[siblings[index]]
            if (section == null && child?.kind == "section" && tepLazyRuns(child.children, store).isNotEmpty()) {
                addSection(child, store)
            } else {
                places += siblings[index] to count
                add(TepListPart(count, 1, siblings, index, section = section, place = place))
            }
            place += 1
            index += 1
        }
    }

    private fun addSection(section: TepWidgetNode, store: TepStore) {
        val rows = section.children
        val hasHeader = section.sectionHasHeaderView
        val hasFooter = section.sectionHasFooterView
        places += section.handle to count
        if (hasHeader || !section.title.isNullOrEmpty()) add(TepListPart(count, 1, rows, -1, section = section, isEdge = true))
        addRows(rows, if (hasHeader) 1 else 0, if (hasFooter) rows.size - 1 else rows.size, section, store)
        if (hasFooter) places += rows.last() to count
        if (hasFooter) add(TepListPart(count, 1, rows, rows.size - 1, section = section, isEdge = true))
    }
}

/** How high rows that aren't built are taken to be, in pixels, by their `ForEach`. */
internal typealias TepRowHeights = SnapshotStateMap<Long, Int>

/** Asks for the rows that come near those that show. */
@Composable
internal fun TepAskForRows(state: LazyListState, items: TepListItems, heights: TepRowHeights, store: TepStore, bridge: TepEventBridge) {
    val current by rememberUpdatedState(items)
    LaunchedEffect(state) {
        snapshotFlow { Triple(current, state.layoutInfo, store.scrollsTo) }.collect { (items, layout) ->
            if (layout.totalItemsCount != items.count) return@collect
            for (part in items.parts) {
                val run = part.run ?: continue
                val shown = layout.visibleItemsInfo.filter { it.index in part.start until part.start + part.count }
                if (shown.isEmpty() || run.isScrolledTo(part.siblings, store)) continue
                val built = shown.filter { part.widget(it.index - part.start) != null }
                if (built.isNotEmpty()) heights.getOrPut(run.rows.group) { built.sumOf { it.size } / built.size }
                run.rows.needed(part.row(shown.first().index - part.start), part.row(shown.last().index - part.start) + 1)
                    ?.let { bridge.onRowsNeeded(run.placeholder, it.first, it.last + 1) }
            }
        }
    }
}

/** One item of a part. `spacing` is that between the children of the list. */
@Composable
internal fun TepListItem(
    part: TepListPart, at: Int, items: TepListItems, heights: TepRowHeights, spacing: Dp, isInsetCard: Boolean, listColor: Color,
    store: TepStore, bridge: TepEventBridge,
) {
    val section = part.section
    val widget = part.widget(at)
    val row: @Composable (Long?) -> Unit = { next ->
        val child = widget?.let(part.siblings::get)
        if (child != null) {
            TepListRow(child, next, part.place + at, isInsetCard, store, bridge)
        } else {
            val height = heights[part.run?.rows?.group]
            Spacer(Modifier.fillMaxWidth().height(if (height == null) 48.dp else with(LocalDensity.current) { height.toDp() }))
        }
    }
    val begun = section ?: widget?.let { store.nodes[part.siblings[it]] }?.takeIf { it.kind == "section" }
    val isBegin = part.start + at > 0 && (section == null || !part.isEdge && part.place + at == 0)
    if (!isInsetCard && isBegin && begun != null && begun.title.isNullOrEmpty() && !begun.sectionHasHeaderView) {
        // Nothing else tells where a section without a header begins.
        Column {
            HorizontalDivider(Modifier.padding(start = 16.dp, top = 4.dp, end = 16.dp, bottom = 8.dp))
            TepListItemBody(part, at, items, spacing, isInsetCard, listColor, store, bridge, row)
        }
    } else {
        TepListItemBody(part, at, items, spacing, isInsetCard, listColor, store, bridge, row)
    }
}

@Composable
private fun TepListItemBody(
    part: TepListPart, at: Int, items: TepListItems, spacing: Dp, isInsetCard: Boolean, listColor: Color,
    store: TepStore, bridge: TepEventBridge, row: @Composable (Long?) -> Unit,
) {
    val section = part.section
    val isLastOfList = part.start + at == items.count - 1
    val widget = part.widget(at)
    if (section == null) {
        val room = if (items.splitsSections && !isLastOfList) Modifier.padding(bottom = spacing) else Modifier
        val child = widget?.let(part.siblings::get)
        if (child != null && store.nodes[child]?.kind == "section") {
            Box(room) { TepRenderNode(child, store, bridge) }
        } else {
            val next = widget?.let { part.siblings.getOrNull(it + 1) }?.takeIf { store.nodes[it]?.kind != "section" }
            // Sections have cards of their own, so rows beside them do too.
            val isCard = isInsetCard && part.siblings.any { store.nodes[it]?.kind == "section" }
            Column(
                room.clip(if (isCard) MaterialTheme.shapes.medium else RectangleShape).background(if (isCard) listColor else Color.Transparent),
            ) { row(next) }
        }
        return
    }
    // The next item is of this section, or it isn't.
    val following = if (at + 1 < part.count) part else items.parts.getOrNull(items.parts.indexOf(part) + 1)?.takeIf { it.section === section }
    val afterSection = if (isLastOfList) 0.dp else spacing
    if (part.isEdge) {
        Column(
            // What is dropped into a section without rows.
            Modifier.fillMaxWidth().then(if (part.index < 0) tepDragAndDrop(section, section.handle, store, bridge) else Modifier)
                .padding(bottom = if (following != null) 4.dp else afterSection),
            verticalArrangement = Arrangement.spacedBy(4.dp),
        ) {
            if (part.index < 0) {
                TepSectionTitle(section, inList = true)
                if (section.sectionHasHeaderView) TepSectionEdge(section.children.first(), isHeader = true, store, bridge)
            } else {
                TepSectionEdge(part.siblings[part.index], isHeader = false, store, bridge)
            }
        }
        return
    }
    val isFirst = part.place + at == 0
    val isLast = following == null || following.isEdge
    val none = CornerSize(0.dp)
    val card = MaterialTheme.shapes.medium.let {
        it.copy(
            topStart = if (isFirst) it.topStart else none, topEnd = if (isFirst) it.topEnd else none,
            bottomStart = if (isLast) it.bottomStart else none, bottomEnd = if (isLast) it.bottomEnd else none,
        )
    }
    Column(
        Modifier.fillMaxWidth().padding(bottom = if (!isLast) 0.dp else if (following != null) 4.dp else afterSection)
            .then(if (isInsetCard) Modifier.clip(card).background(listColor) else Modifier)
            .padding(bottom = if (isLast) 0.dp else section.listRowSpacing?.dp ?: 0.dp),
    ) {
        // The placeholder counts as a next one; the footer doesn't.
        row(if (isLast) null else widget?.let { part.siblings.getOrNull(it + 1) })
    }
}

// MARK: In a stack

/** Where the rows of a long `ForEach` in a stack are. The heights of those that aren't built are guessed. */
internal class TepRowsPlace {
    var height = 0
        private set
    var tops = emptyList<Int>()
        private set

    /** How far the view has to scroll for the rows that show to stay where they were. */
    var excess = 0

    private var rowHeight = 0f
    private var first = 0
    private var end = 0
    private var top = 0
    private var bottom = 0
    private var topOfRow = emptyMap<Any, Int>()

    private fun topOf(row: Int): Float = if (row <= first) top.toFloat() * row / maxOf(1, first) else bottom + (row - end) * rowHeight

    /** The row at `y`, with a fraction for how far into it. */
    fun rowAt(y: Float): Float = when {
        y < top -> y / top * first
        y < bottom -> first + (y - top) / (bottom - top) * (end - first)
        else -> end + (y - bottom) / rowHeight
    }

    /** Places the built widgets with these ids and heights, spacing included. */
    fun settle(rows: TepUnbuiltRows, ids: List<Any>, heights: List<Int>, spacing: Int) {
        var y = 0
        val offsets = heights.map { height -> y.also { y += height } }
        // Compose doesn't lay out what is higher than 16 million pixels.
        if (rowHeight == 0f) rowHeight = (y.toFloat() / maxOf(1, rows.builtCount)).coerceIn(1f, maxOf(1f, 10_000_000f / rows.total))
        if (rows.builtFirst != first) {
            val stays = ids.indexOfFirst { it in topOfRow }
            val wanted = if (stays >= 0) topOfRow.getValue(ids[stays]) - offsets[stays] else topOf(rows.builtFirst).roundToInt()
            // The rows before need some room, or nobody could scroll to them.
            top = if (rows.builtFirst == 0) 0 else maxOf(wanted, (rows.builtFirst * rowHeight / 4).roundToInt())
            if (stays >= 0) excess += top - wanted
        }
        first = rows.builtFirst
        end = rows.builtEnd
        bottom = top + y
        tops = offsets.map { top + it }
        topOfRow = ids.zip(tops).toMap()
        height = maxOf(0, bottom + ((rows.total - end) * rowHeight).roundToInt() - spacing)
    }
}

/** The rows of a long `ForEach` in a stack that scrolls with others, in the place they have among all. */
@Composable
internal fun TepLazyRows(
    run: TepLazyRun, siblings: List<Long>, spacing: Dp, alignment: Alignment.Horizontal, store: TepStore, bridge: TepEventBridge,
    row: @Composable (Long) -> Unit,
) {
    val isOnItsWay = run.isScrolledTo(siblings, store)
    val place = remember(run.rows.group) { TepRowsPlace() }
    val scroll: ScrollState? = LocalTepPins.current?.scroll
    Layout(
        content = {
            siblings.subList(run.start, run.end).forEachKeyed { child -> Box(Modifier.layoutId(child)) { row(child) } }
            for (index in run.children) if (index < run.start || index >= run.end) store.nodes[siblings[index]]?.let {
                Spacer(Modifier.layoutId(index < run.start).tepScrollTarget(it, store))
            }
        },
        modifier = Modifier.wrapContentHeight(Alignment.Top, unbounded = true).onGloballyPositioned { own ->
            if (place.excess != 0) {
                scroll?.dispatchRawDelta(place.excess.toFloat())
                place.excess = 0
                return@onGloballyPositioned
            }
            val shown = own.boundsInRoot()
            if (shown.height <= 0f || isOnItsWay) return@onGloballyPositioned
            val y = own.positionInRoot().y
            val first = place.rowAt(shown.top - y).toInt().coerceIn(0, run.rows.total - 1)
            val end = ceil(place.rowAt(shown.bottom - y)).toInt().coerceIn(first + 1, run.rows.total)
            run.rows.needed(first, end)?.let { bridge.onRowsNeeded(run.placeholder, it.first, it.last + 1) }
        },
    ) { measurables, constraints ->
        val gap = spacing.roundToPx()
        val (ends, built) = measurables.partition { it.layoutId is Boolean }
        val rows = built.map { it.measure(constraints.copy(minWidth = 0, minHeight = 0)) }
        place.settle(run.rows, built.map { it.layoutId ?: it }, rows.map { it.height + gap }, gap)
        val width = maxOf(constraints.minWidth, rows.maxOfOrNull { it.width } ?: 0)
        layout(width, place.height) {
            rows.forEachIndexed { index, it -> it.place(alignment.align(it.width, width, layoutDirection), place.tops[index]) }
            for (end in ends) end.measure(Constraints()).place(0, if (end.layoutId == true) 0 else place.height)
        }
    }
}
