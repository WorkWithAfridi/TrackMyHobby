package com.workwithafridi.trackmyhobby

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.text.TextUtils
import java.util.Calendar
import java.util.Locale
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/**
 * Draws the widgets with Canvas so they match the in-app dot calendar exactly
 * (same colours, bundled Inter, circular days). All coordinates are in dp; the
 * canvas is scaled once, so layout code never deals with pixels.
 */
object WidgetRenderer {
    private const val MAX_PIXELS = 1_000_000f
    private val typefaces = HashMap<Int, Typeface>()

    private val weekdayLetters = listOf("M", "T", "W", "T", "F", "S", "S")

    private fun fontFor(context: Context, weight: Int): Typeface =
        typefaces.getOrPut(weight) {
            try {
                if (android.os.Build.VERSION.SDK_INT >= 26) {
                    Typeface.Builder(context.assets, "flutter_assets/assets/fonts/Inter.ttf")
                        .setFontVariationSettings("'wght' $weight")
                        .build() ?: Typeface.DEFAULT_BOLD
                } else {
                    Typeface.create(Typeface.DEFAULT, if (weight >= 600) Typeface.BOLD else Typeface.NORMAL)
                }
            } catch (_: Exception) {
                Typeface.DEFAULT_BOLD
            }
        }

    private fun text(
        context: Context,
        weight: Int,
        size: Float,
        color: Int,
        spacing: Float = 0f,
    ) = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = fontFor(context, weight)
        textSize = size
        this.color = color
        letterSpacing = spacing
    }

    private class Surface(val bitmap: Bitmap, val canvas: Canvas)

    private fun surface(context: Context, wDp: Float, hDp: Float, palette: Palette): Surface {
        val density = context.resources.displayMetrics.density
        val scale = min(density, sqrt(MAX_PIXELS / (wDp * hDp)))
        val bitmap = Bitmap.createBitmap(
            max(1, (wDp * scale).toInt()),
            max(1, (hDp * scale).toInt()),
            Bitmap.Config.ARGB_8888,
        )
        val canvas = Canvas(bitmap)
        canvas.scale(bitmap.width / wDp, bitmap.height / hDp)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val rect = RectF(0f, 0f, wDp, hDp)
        paint.color = palette.paper
        canvas.drawRoundRect(rect, 28f, 28f, paint)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = 1f
        paint.color = (palette.rule and 0x00FFFFFF) or (0x99 shl 24)
        rect.inset(0.5f, 0.5f)
        canvas.drawRoundRect(rect, 27.5f, 27.5f, paint)
        return Surface(bitmap, canvas)
    }

    private fun Canvas.drawCentered(value: String, cx: Float, cy: Float, paint: TextPaint) {
        paint.textAlign = Paint.Align.CENTER
        val metrics = paint.fontMetrics
        drawText(value, cx, cy - (metrics.ascent + metrics.descent) / 2f, paint)
    }

    private fun key(year: Int, month: Int, day: Int) =
        String.format(Locale.US, "%04d-%02d-%02d", year, month + 1, day)

    private fun fit(value: String, paint: TextPaint, width: Float): String =
        TextUtils.ellipsize(value, paint, max(0f, width), TextUtils.TruncateAt.END).toString()

    // ---------------------------------------------------------------- month

    fun month(
        context: Context,
        palette: Palette,
        hobby: HobbyData,
        wDp: Float,
        hDp: Float,
        now: Calendar = Calendar.getInstance(),
    ): Bitmap {
        val s = surface(context, wDp, hDp, palette)
        val c = s.canvas
        val pad = 16f
        val year = now.get(Calendar.YEAR)
        val month = now.get(Calendar.MONTH)
        val today = now.get(Calendar.DAY_OF_MONTH)

        val first = Calendar.getInstance().apply { set(year, month, 1) }
        val offset = (first.get(Calendar.DAY_OF_WEEK) - Calendar.MONDAY + 7) % 7
        val days = first.getActualMaximum(Calendar.DAY_OF_MONTH)
        val weeks = ceil((offset + days) / 7.0).toInt()
        val done = (1..days).count { hobby.done.contains(key(year, month, it)) }
        val monthName = first.getDisplayName(Calendar.MONTH, Calendar.LONG, Locale.getDefault())
            ?.uppercase(Locale.getDefault()) ?: ""

        var y = pad
        val tall = hDp >= 220f && wDp >= 200f
        if (tall) {
            val countPaint = text(context, 900, 30f, palette.ink).apply { textAlign = Paint.Align.RIGHT }
            val labelPaint = text(context, 600, 9f, palette.muted, 0.1f).apply { textAlign = Paint.Align.RIGHT }
            c.drawText("$done", wDp - pad, y + 26f, countPaint)
            c.drawText(if (done == 1) "SESSION" else "SESSIONS", wDp - pad, y + 38f, labelPaint)
            val right = max(countPaint.measureText("$done"), labelPaint.measureText("SESSIONS")) + 12f
            val name = text(context, 800, 17f, palette.ink)
            c.drawText(fit(hobby.name, name, wDp - pad * 2 - right), pad, y + 16f, name)
            val label = text(context, 600, 10.5f, palette.muted, 0.1f)
            c.drawText("$monthName $year", pad, y + 33f, label)
            y += 48f
        } else {
            val short = monthName.take(3)
            val trailing = text(context, 600, 11f, palette.muted, 0.06f).apply { textAlign = Paint.Align.RIGHT }
            val tail = "$done · $short"
            c.drawText(tail, wDp - pad, y + 12f, trailing)
            val name = text(context, 800, 14f, palette.ink)
            c.drawText(fit(hobby.name, name, wDp - pad * 2 - trailing.measureText(tail) - 8f), pad, y + 12f, name)
            y += 24f
        }

        val gridWidth = wDp - pad * 2
        val cellW = gridWidth / 7f
        val letters = text(context, 700, 10f, palette.muted)
        for (col in 0 until 7) {
            c.drawCentered(weekdayLetters[col], pad + cellW * (col + 0.5f), y + 6f, letters)
        }
        y += 16f

        val cellH = (hDp - pad - y) / weeks
        val d = max(8f, min(cellW, cellH) * 0.88f)
        val fill = Paint(Paint.ANTI_ALIAS_FLAG)
        val numbers = text(context, 700, (d * 0.42f).coerceIn(7f, 13f), palette.ink)
        for (day in 1..days) {
            val index = offset + day - 1
            val cx = pad + cellW * (index % 7 + 0.5f)
            val cy = y + cellH * (index / 7 + 0.5f)
            val completed = hobby.done.contains(key(year, month, day))
            val isToday = day == today
            val future = day > today
            val r = d / 2f
            fill.style = Paint.Style.FILL
            when {
                completed -> {
                    fill.color = palette.ink
                    c.drawCircle(cx, cy, r, fill)
                }
                future -> {
                    fill.style = Paint.Style.STROKE
                    fill.strokeWidth = 1f
                    fill.color = palette.rule
                    c.drawCircle(cx, cy, r - 0.5f, fill)
                }
                else -> {
                    fill.color = palette.rule
                    c.drawCircle(cx, cy, r, fill)
                }
            }
            if (isToday) {
                fill.style = Paint.Style.STROKE
                fill.strokeWidth = 2.4f
                fill.color = palette.accent
                c.drawCircle(cx, cy, r - 1.2f, fill)
            }
            if (d >= 17f) {
                numbers.color = when {
                    completed -> palette.paper
                    future -> palette.muted
                    else -> palette.ink
                }
                c.drawCentered("$day", cx, cy, numbers)
            }
        }
        return s.bitmap
    }

    // ------------------------------------------------------------- overview

    fun overview(
        context: Context,
        palette: Palette,
        hobbies: List<HobbyData>,
        wDp: Float,
        hDp: Float,
        now: Calendar = Calendar.getInstance(),
    ): Bitmap {
        val s = surface(context, wDp, hDp, palette)
        val c = s.canvas
        val pad = 16f
        val year = now.get(Calendar.YEAR)
        val month = now.get(Calendar.MONTH)
        val today = now.get(Calendar.DAY_OF_MONTH)
        val todayKey = key(year, month, today)
        val doneToday = hobbies.count { it.done.contains(todayKey) }
        val monthName = now.getDisplayName(Calendar.MONTH, Calendar.LONG, Locale.getDefault())
            ?.uppercase(Locale.getDefault()) ?: ""

        var y = pad
        val summary = "$doneToday of ${hobbies.size} done today"
        if (hDp >= 150f) {
            val day = text(context, 900, 36f, palette.ink, -0.04f)
            val dayText = today.toString().padStart(2, '0')
            c.drawText(dayText, pad, y + 31f, day)
            val x = pad + day.measureText(dayText) + 12f
            c.drawText("$monthName $year", x, y + 14f, text(context, 600, 10.5f, palette.muted, 0.1f))
            val sum = text(context, 700, 13f, palette.ink)
            c.drawText(fit(summary, sum, wDp - pad - x), x, y + 31f, sum)
            y += 46f
        } else {
            val sum = text(context, 800, 14f, palette.ink)
            c.drawText(fit(summary, sum, wDp - pad * 2), pad, y + 12f, sum)
            y += 24f
        }

        val rowH = 34f
        val capacity = max(0, ((hDp - pad - y) / rowH).toInt())
        val overflow = hobbies.size > capacity && capacity > 0
        val shown = if (overflow && capacity > 1) capacity - 1 else min(capacity, hobbies.size)
        val gridWidth = wDp - pad * 2
        val dot = 15f
        val gap = 5f
        val step = dot + gap
        val dots = ((gridWidth * 0.58f + gap) / step).toInt().coerceIn(5, 14)
        val nameWidth = gridWidth - dots * step - 8f
        val name = text(context, 700, 14f, palette.ink)
        val rule = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.rule
            strokeWidth = 1f
        }
        val fill = Paint(Paint.ANTI_ALIAS_FLAG)

        for (row in 0 until shown) {
            val hobby = hobbies[row]
            val top = y + row * rowH
            if (row > 0 || hDp >= 150f) c.drawLine(pad, top, wDp - pad, top, rule)
            val cy = top + rowH / 2f
            c.drawText(fit(hobby.name, name, nameWidth), pad, cy + 5f, name)
            for (i in 0 until dots) {
                val date = (now.clone() as Calendar).apply { add(Calendar.DAY_OF_YEAR, -(dots - 1 - i)) }
                val completed = hobby.done.contains(
                    key(date.get(Calendar.YEAR), date.get(Calendar.MONTH), date.get(Calendar.DAY_OF_MONTH)),
                )
                val cx = wDp - pad - dot / 2f - (dots - 1 - i) * step
                fill.style = Paint.Style.FILL
                fill.color = if (completed) palette.ink else palette.rule
                c.drawCircle(cx, cy, dot / 2f, fill)
                if (i == dots - 1) {
                    fill.style = Paint.Style.STROKE
                    fill.strokeWidth = 2.2f
                    fill.color = palette.accent
                    c.drawCircle(cx, cy, dot / 2f - 1.1f, fill)
                }
            }
        }
        if (overflow && shown < capacity) {
            val top = y + shown * rowH
            c.drawLine(pad, top, wDp - pad, top, rule)
            val more = text(context, 600, 12f, palette.muted)
            c.drawText("+${hobbies.size - shown} more", pad, top + rowH / 2f + 4f, more)
        }
        return s.bitmap
    }

    // -------------------------------------------------------------- message

    fun message(
        context: Context,
        palette: Palette,
        title: String,
        body: String,
        wDp: Float,
        hDp: Float,
    ): Bitmap {
        val s = surface(context, wDp, hDp, palette)
        val pad = 18f
        val titlePaint = text(context, 800, 17f, palette.ink)
        val bodyPaint = text(context, 500, 12.5f, palette.muted)
        val width = (wDp - pad * 2).toInt()
        val head = StaticLayout.Builder.obtain(title, 0, title.length, titlePaint, width)
            .setMaxLines(2).setEllipsize(TextUtils.TruncateAt.END).build()
        val rest = StaticLayout.Builder.obtain(body, 0, body.length, bodyPaint, width)
            .setMaxLines(4).setEllipsize(TextUtils.TruncateAt.END)
            .setAlignment(Layout.Alignment.ALIGN_NORMAL).build()
        val total = head.height + 8f + rest.height
        s.canvas.save()
        s.canvas.translate(pad, max(pad, (hDp - total) / 2f))
        head.draw(s.canvas)
        s.canvas.translate(0f, head.height + 8f)
        rest.draw(s.canvas)
        s.canvas.restore()
        return s.bitmap
    }
}
