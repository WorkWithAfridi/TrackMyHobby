package com.workwithafridi.trackmyhobby

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.util.Log
import android.widget.RemoteViews

/** Draws and pushes widget images. Everything renders from [WidgetStore]. */
object WidgetUpdater {
    private const val TAG = "TrackMyHobbyWidgets"

    fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        for (provider in listOf(MonthWidgetProvider::class.java, OverviewWidgetProvider::class.java)) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            ids.forEach { update(context, manager, it) }
        }
    }

    fun update(context: Context, manager: AppWidgetManager, id: Int) {
        try {
            val info = manager.getAppWidgetInfo(id) ?: return
            val isMonth = info.provider.className == MonthWidgetProvider::class.java.name
            val (width, height) = size(context, manager, id)
            val data = WidgetStore.load(context)
            val palette = data?.palette(context) ?: Palette.from(
                null,
                context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK ==
                    Configuration.UI_MODE_NIGHT_YES,
            )

            var description: String
            var tap: PendingIntent = openApp(context, id)
            val bitmap = when {
                data == null -> {
                    description = "Track My Hobby. Open the app to set up this widget."
                    WidgetRenderer.message(
                        context, palette, "Open Track My Hobby",
                        "Open the app once and your calendar will appear here.", width, height,
                    )
                }
                isMonth -> {
                    val hobby = WidgetStore.hobbyFor(context, id)?.let { chosen ->
                        data.hobbies.firstOrNull { it.id == chosen }
                    }
                    if (hobby == null) {
                        description = "Choose a hobby for this widget."
                        tap = configure(context, id)
                        WidgetRenderer.message(
                            context, palette, "Choose a hobby",
                            if (data.hobbies.isEmpty()) "Add a hobby in the app first."
                            else "Tap to pick the hobby this calendar shows.",
                            width, height,
                        )
                    } else {
                        val now = java.util.Calendar.getInstance()
                        val monthPrefix = String.format(java.util.Locale.US, "%04d-%02d-",
                            now.get(java.util.Calendar.YEAR), now.get(java.util.Calendar.MONTH) + 1)
                        val done = hobby.done.count { it.startsWith(monthPrefix) }
                        description = "${hobby.name} calendar. Sessions this month: $done. Opens Track My Hobby."
                        WidgetRenderer.month(context, palette, hobby, width, height)
                    }
                }
                data.hobbies.isEmpty() -> {
                    description = "No hobbies yet. Opens Track My Hobby."
                    WidgetRenderer.message(
                        context, palette, "No hobbies yet",
                        "Add a hobby in the app and its recent days will show here.", width, height,
                    )
                }
                else -> {
                    description = "Recent days for ${data.hobbies.size} hobbies. Opens Track My Hobby."
                    WidgetRenderer.overview(context, palette, data.hobbies, width, height)
                }
            }
            val views = RemoteViews(context.packageName, R.layout.widget_image)
            views.setImageViewBitmap(R.id.widget_image, bitmap)
            views.setContentDescription(R.id.widget_image, description)
            views.setOnClickPendingIntent(R.id.widget_image, tap)
            manager.updateAppWidget(id, views)
        } catch (error: Exception) {
            Log.e(TAG, "Could not update widget $id", error)
        }
    }

    private fun size(context: Context, manager: AppWidgetManager, id: Int): Pair<Float, Float> {
        val options = manager.getAppWidgetOptions(id)
        val landscape = context.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val width = options.getInt(
            if (landscape) AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0,
        )
        val height = options.getInt(
            if (landscape) AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0,
        )
        return if (width > 0 && height > 0) Pair(width.toFloat(), height.toFloat()) else Pair(250f, 250f)
    }

    private fun openApp(context: Context, id: Int): PendingIntent =
        PendingIntent.getActivity(
            context, id, Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun configure(context: Context, id: Int): PendingIntent =
        PendingIntent.getActivity(
            context, id,
            Intent(context, MonthWidgetConfigActivity::class.java)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
}

abstract class BaseWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { WidgetUpdater.update(context, manager, it) }
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: android.os.Bundle) {
        WidgetUpdater.update(context, manager, id)
    }

    override fun onDeleted(context: Context, ids: IntArray) {
        WidgetStore.forget(context, ids)
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_DATE_CHANGED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_LOCALE_CHANGED -> WidgetUpdater.updateAll(context)
            else -> super.onReceive(context, intent)
        }
    }
}

/** One hobby as a month dot calendar. */
class MonthWidgetProvider : BaseWidgetProvider()

/** Every hobby with its most recent days. */
class OverviewWidgetProvider : BaseWidgetProvider()
