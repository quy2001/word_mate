package com.example.word_mate

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.Calendar

/** Dữ liệu do app (home_widget_sync.dart) ghi sẵn cho widget. */
object WidgetStore {
    private const val ACTION_PREFIX = "word_mate.widget."

    fun directory(context: Context): File = File(context.filesDir, "home_widget").apply { mkdirs() }

    fun save(context: Context, json: String) {
        val temp = File(directory(context), "data.json.tmp")
        temp.writeText(json)
        check(temp.renameTo(File(directory(context), "data.json")))
    }

    fun load(context: Context): JSONObject? = try {
        JSONObject(File(directory(context), "data.json").readText())
    } catch (e: Exception) {
        null // chưa mở app lần nào
    }

    fun image(context: Context, name: String): Bitmap? =
        BitmapFactory.decodeFile(File(directory(context), name).path)

    /** Mục cuối cùng có mốc [key] không quá [value]; trước mốc đầu thì lấy [before]. */
    private fun pick(items: JSONArray, key: String, value: Long, before: Int): Int =
        (items.length() - 1 downTo 0).firstOrNull { items.getJSONObject(it).getLong(key) <= value } ?: before

    fun dayIndex(data: JSONObject, now: Long): Int = pick(data.getJSONArray("days"), "from", now / 1000, 0)

    fun look(data: JSONObject, now: Long): JSONObject {
        val hour = Calendar.getInstance().apply { timeInMillis = now }.get(Calendar.HOUR_OF_DAY)
        val looks = data.getJSONArray("looks")
        return looks.getJSONObject(pick(looks, "fromHour", hour.toLong(), looks.length() - 1))
    }

    fun word(data: JSONObject, now: Long): JSONObject? {
        val words = data.getJSONArray("words")
        if (words.length() == 0) return null
        return words.getJSONObject((now / 3_600_000 % words.length()).toInt())
    }

    fun color(look: JSONObject, key: String): Int = Color.parseColor(look.getString(key))

    fun intentAction(action: String) = ACTION_PREFIX + action

    fun actionOf(intent: Intent): String? =
        intent.action?.takeIf { it.startsWith(ACTION_PREFIX) }?.removePrefix(ACTION_PREFIX)
}
