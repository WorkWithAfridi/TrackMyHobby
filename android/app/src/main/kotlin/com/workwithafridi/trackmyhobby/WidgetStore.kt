package com.workwithafridi.trackmyhobby

import android.content.Context
import android.content.res.Configuration
import org.json.JSONObject

/** Colour tokens exported by the Flutter theme (ARGB ints). */
class Palette(
    val paper: Int,
    val ink: Int,
    val accent: Int,
    val muted: Int,
    val rule: Int,
    val card: Int,
) {
    companion object {
        fun from(json: JSONObject?, fallbackDark: Boolean): Palette {
            fun color(key: String, light: Long, dark: Long): Int =
                (json?.optLong(key, if (fallbackDark) dark else light)
                    ?: if (fallbackDark) dark else light).toInt()
            return Palette(
                paper = color("paper", 0xFFE9E6DD, 0xFF191916),
                ink = color("ink", 0xFF171715, 0xFFF0EDE5),
                accent = color("accent", 0xFFF45B20, 0xFFFF7A47),
                muted = color("muted", 0xFF66645D, 0xFFB8B5AB),
                rule = color("rule", 0xFFCCC9C0, 0xFF41413A),
                card = color("card", 0xFFF3F0E8, 0xFF242420),
            )
        }
    }
}

class HobbyData(val id: Int, val name: String, val done: Set<String>)

class WidgetData(
    private val themeMode: String,
    private val light: Palette,
    private val dark: Palette,
    val hobbies: List<HobbyData>,
) {
    fun palette(context: Context): Palette {
        val night = context.resources.configuration.uiMode and
            Configuration.UI_MODE_NIGHT_MASK == Configuration.UI_MODE_NIGHT_YES
        return when (themeMode) {
            "light" -> light
            "dark" -> dark
            else -> if (night) dark else light
        }
    }
}

/**
 * Persists the snapshot Flutter pushes (hobbies, completions, theme colours)
 * plus which hobby each month widget shows. The widgets render from this alone,
 * so they stay current without the Flutter engine running.
 */
object WidgetStore {
    private const val PREFS = "tmh_widgets"
    private const val DATA = "data"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun save(context: Context, json: String) {
        prefs(context).edit().putString(DATA, json).apply()
    }

    fun load(context: Context): WidgetData? {
        val raw = prefs(context).getString(DATA, null) ?: return null
        return try {
            val root = JSONObject(raw)
            val colors = root.optJSONObject("colors")
            val array = root.optJSONArray("hobbies")
            val hobbies = (0 until (array?.length() ?: 0)).mapNotNull { index ->
                val item = array?.optJSONObject(index) ?: return@mapNotNull null
                val done = item.optJSONArray("done")
                HobbyData(
                    id = item.getInt("id"),
                    name = item.optString("name"),
                    done = (0 until (done?.length() ?: 0)).map { done!!.getString(it) }.toHashSet(),
                )
            }
            WidgetData(
                themeMode = root.optString("themeMode", "system"),
                light = Palette.from(colors?.optJSONObject("light"), false),
                dark = Palette.from(colors?.optJSONObject("dark"), true),
                hobbies = hobbies,
            )
        } catch (_: Exception) {
            null
        }
    }

    fun hobbyFor(context: Context, widgetId: Int): Int? {
        val prefs = prefs(context)
        return if (prefs.contains("hobby_$widgetId")) prefs.getInt("hobby_$widgetId", -1) else null
    }

    fun setHobby(context: Context, widgetId: Int, hobbyId: Int) {
        prefs(context).edit().putInt("hobby_$widgetId", hobbyId).apply()
    }

    fun forget(context: Context, widgetIds: IntArray) {
        val edit = prefs(context).edit()
        widgetIds.forEach { edit.remove("hobby_$it") }
        edit.apply()
    }
}
