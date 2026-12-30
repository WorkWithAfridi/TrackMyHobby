package com.workwithafridi.trackmyhobby

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Typeface
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView

/** Lets the user pick which hobby a month widget shows. */
class MonthWidgetConfigActivity : Activity() {
    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)
        widgetId = intent?.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        val provider = AppWidgetManager.getInstance(this).getAppWidgetInfo(widgetId)?.provider
        if (provider?.packageName != packageName || provider.className != MonthWidgetProvider::class.java.name) {
            finish()
            return
        }

        val data = WidgetStore.load(this)
        val night = resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK ==
            Configuration.UI_MODE_NIGHT_YES
        val palette = data?.palette(this) ?: Palette.from(null, night)
        window.statusBarColor = palette.paper
        window.navigationBarColor = palette.paper
        if (Build.VERSION.SDK_INT >= 23 && !night) {
            window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR
        }

        val bold = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        val list = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

        list.addView(TextView(this).apply {
            text = "Choose a hobby"
            setTextColor(palette.ink)
            typeface = bold
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 32f)
            setPadding(dp(24), dp(32), dp(24), dp(4))
        })
        list.addView(TextView(this).apply {
            text = "This calendar will show its days this month."
            setTextColor(palette.muted)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            setPadding(dp(24), 0, dp(24), dp(24))
        })

        val hobbies = data?.hobbies.orEmpty()
        if (hobbies.isEmpty()) {
            list.addView(TextView(this).apply {
                text = "No hobbies yet. Open Track My Hobby, add one, then come back."
                setTextColor(palette.muted)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
                setPadding(dp(24), dp(16), dp(24), dp(16))
            })
        }
        val ripple = TypedValue().also { theme.resolveAttribute(android.R.attr.selectableItemBackground, it, true) }
        hobbies.forEach { hobby ->
            list.addView(View(this).apply {
                setBackgroundColor(palette.rule)
                layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 1)
                    .apply { setMargins(dp(24), 0, dp(24), 0) }
            })
            list.addView(TextView(this).apply {
                text = hobby.name
                setTextColor(palette.ink)
                typeface = bold
                gravity = Gravity.CENTER_VERTICAL
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 20f)
                minHeight = dp(64)
                setPadding(dp(24), 0, dp(24), 0)
                setBackgroundResource(ripple.resourceId)
                setOnClickListener { choose(hobby.id) }
            })
        }

        setContentView(ScrollView(this).apply {
            setBackgroundColor(palette.paper)
            fitsSystemWindows = true
            addView(list)
        })
    }

    private fun choose(hobbyId: Int) {
        WidgetStore.setHobby(this, widgetId, hobbyId)
        WidgetUpdater.update(this, AppWidgetManager.getInstance(this), widgetId)
        setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
        finish()
    }
}
