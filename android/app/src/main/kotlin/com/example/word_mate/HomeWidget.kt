package com.example.word_mate

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/** Phần chung của các widget: đọc dữ liệu, tô màu theo giao diện và hẹn giờ vẽ lại. */
abstract class HomeWidget : AppWidgetProvider() {
    protected abstract val wideLayout: Int
    protected abstract val smallLayout: Int

    /** Điền nội dung, trả về việc cần làm khi chạm vào widget. */
    protected abstract fun fill(context: Context, views: RemoteViews, data: JSONObject, look: JSONObject, now: Long, wide: Boolean): String

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { render(context, manager, it) }
        if (ids.isNotEmpty()) scheduleNextHour(context)
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) =
        render(context, manager, id)

    override fun onDisabled(context: Context) {
        context.getSystemService(AlarmManager::class.java).cancel(updateIntent(context, javaClass, intArrayOf()))
    }

    private fun render(context: Context, manager: AppWidgetManager, id: Int) {
        val width = manager.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
        val wide = width == 0 || width >= WIDE_DP
        val views = RemoteViews(context.packageName, if (wide) wideLayout else smallLayout)
        var action = "home"
        val data = WidgetStore.load(context)
        if (data != null) {
            try {
                val now = System.currentTimeMillis()
                val look = WidgetStore.look(data, now)
                views.setInt(R.id.surface, "setColorFilter", WidgetStore.color(look, "surface"))
                action = fill(context, views, data, look, now, wide)
            } catch (e: Exception) {
                Log.w("HomeWidget", "render failed", e)
            }
        }
        val open = Intent(context, MainActivity::class.java)
            .setAction(WidgetStore.intentAction(action))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        views.setOnClickPendingIntent(
            android.R.id.background,
            PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE),
        )
        manager.updateAppWidget(id, views)
    }

    protected fun showContent(views: RemoteViews) {
        views.setViewVisibility(R.id.content, View.VISIBLE)
        views.setViewVisibility(R.id.empty, View.GONE)
    }

    protected fun showMessage(views: RemoteViews, look: JSONObject, message: String) {
        views.setTextViewText(R.id.empty, message)
        views.setTextColor(R.id.empty, WidgetStore.color(look, "ink"))
    }

    protected fun setText(views: RemoteViews, id: Int, text: String, look: JSONObject, color: String = "ink") {
        views.setTextViewText(id, text)
        views.setTextColor(id, WidgetStore.color(look, color))
        views.setViewVisibility(id, if (text.isEmpty()) View.GONE else View.VISIBLE)
    }

    protected fun setArt(context: Context, views: RemoteViews, name: String) {
        WidgetStore.image(context, name)?.let { views.setImageViewBitmap(R.id.art, it) }
    }

    /**
     * Sang giờ mới thì đổi từ, đổi giao diện theo buổi và sang ngày mới. Không
     * đánh thức máy: đang tắt màn hình thì vẽ lại khi máy được mở.
     */
    private fun scheduleNextHour(context: Context) {
        val ids = AppWidgetManager.getInstance(context).getAppWidgetIds(ComponentName(context, javaClass))
        val next = (System.currentTimeMillis() / HOUR_MS + 1) * HOUR_MS
        context.getSystemService(AlarmManager::class.java)
            .setWindow(AlarmManager.RTC, next + 1000, WINDOW_MS, updateIntent(context, javaClass, ids))
    }

    companion object {
        private const val WIDE_DP = 220
        private const val HOUR_MS = 3_600_000L
        private const val WINDOW_MS = 600_000L // mức trễ nhỏ nhất Android cho phép
        private val providers = mapOf("today" to TodayWidget::class.java, "word" to WordWidget::class.java)

        private fun updateIntent(context: Context, type: Class<*>, ids: IntArray): PendingIntent =
            PendingIntent.getBroadcast(
                context,
                0,
                Intent(context, type)
                    .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            for (type in providers.values) {
                val ids = manager.getAppWidgetIds(ComponentName(context, type))
                if (ids.isNotEmpty()) type.getDeclaredConstructor().newInstance().onUpdate(context, manager, ids)
            }
        }

        fun canPin(context: Context): Boolean =
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                AppWidgetManager.getInstance(context)?.isRequestPinAppWidgetSupported == true

        fun pin(context: Context, name: String) {
            if (!canPin(context) || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            AppWidgetManager.getInstance(context)
                .requestPinAppWidget(ComponentName(context, providers.getValue(name)), null, null)
        }
    }
}

/** Số từ đã học hôm nay, từ cần ôn và chuỗi ngày. */
class TodayWidget : HomeWidget() {
    override val wideLayout = R.layout.widget_today
    override val smallLayout = R.layout.widget_today_small

    override fun fill(context: Context, views: RemoteViews, data: JSONObject, look: JSONObject, now: Long, wide: Boolean): String {
        val index = WidgetStore.dayIndex(data, now)
        val day = data.getJSONArray("days").getJSONObject(index)
        showContent(views)
        setArt(context, views, look.getString(if (index == 0) "wide" else "wideEmpty"))
        setText(views, R.id.progress, day.getString("progress"), look)
        setText(views, R.id.due, day.getString("due"), look, "accent")
        if (wide) {
            setText(views, R.id.label, day.getString("label"), look)
            setText(views, R.id.streak, day.getString("streakLabel"), look)
        }
        return day.getString("action")
    }
}

/** Mỗi giờ một từ trong sổ của người dùng. */
class WordWidget : HomeWidget() {
    override val wideLayout = R.layout.widget_word
    override val smallLayout = R.layout.widget_word_small

    override fun fill(context: Context, views: RemoteViews, data: JSONObject, look: JSONObject, now: Long, wide: Boolean): String {
        val word = WidgetStore.word(data, now)
        if (word == null) {
            showMessage(views, look, data.getString("noWords"))
            return "home"
        }
        showContent(views)
        if (wide) {
            setArt(context, views, look.getString(if (WidgetStore.dayIndex(data, now) == 0) "tall" else "tallEmpty"))
            setText(views, R.id.title, listOf(data.getString("wordTitle"), word.getString("type")).filter { it.isNotEmpty() }.joinToString(" · "), look)
        }
        setText(views, R.id.word, word.getString("word"), look)
        setText(views, R.id.ipa, word.getString("ipa"), look, "accent")
        setText(views, R.id.meaning, word.getString("meaning"), look)
        return "word:${word.getInt("id")}"
    }
}
