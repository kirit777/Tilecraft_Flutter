package com.tilecraft.tilecraft

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.provider.AlarmClock
import android.provider.MediaStore
import org.json.JSONArray
import java.util.Calendar
import kotlin.math.max
import kotlin.math.min

object TilecraftWidgetUpdater {

    fun updateSingleWidget(context: Context, appWidgetId: Int, explicitOptions: Bundle? = null) {
        if (appWidgetId <= 0) return
        val manager = AppWidgetManager.getInstance(context)
        val info = manager.getAppWidgetInfo(appWidgetId)
        val size = when (info?.provider?.className) {
            TilecraftSmallWidgetProvider::class.java.name -> "small2x2"
            TilecraftLargeWidgetProvider::class.java.name -> "large4x4"
            else -> "medium4x2"
        }

        val cfg = TilecraftStore.getWidgetConfig(context, appWidgetId)
            ?: TilecraftStore.getLastConfigForSize(context, size, appWidgetId).also {
                TilecraftStore.saveWidgetConfig(context, it)
            }

        val opts = explicitOptions ?: manager.getAppWidgetOptions(appWidgetId)
        val isLandscape = context.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val widthDp = opts.getInt(if (isLandscape) AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
        val heightDp = opts.getInt(if (isLandscape) AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)

        val views = TilecraftWidgetRenderer.buildRemoteViews(context, cfg, widthDp, heightDp, attachClickIntent = true)
        manager.updateAppWidget(appWidgetId, views)
    }

    fun updateAllWidgets(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val providers = listOf(
            TilecraftSmallWidgetProvider::class.java,
            TilecraftMediumWidgetProvider::class.java,
            TilecraftLargeWidgetProvider::class.java
        )
        var anyActive = false
        for (cls in providers) {
            val ids = manager.getAppWidgetIds(ComponentName(context, cls))
            for (id in ids) {
                anyActive = true
                updateSingleWidget(context, id)
            }
        }
        if (anyActive) schedulePeriodicRefresh(context) else cancelPeriodicRefresh(context)
    }

    fun schedulePeriodicRefresh(context: Context) {
        try {
            val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            am.setInexactRepeating(AlarmManager.RTC, System.currentTimeMillis() + 60_000L, 60_000L, refreshPendingIntent(context))
        } catch (_: Throwable) {}
    }

    fun cancelPeriodicRefresh(context: Context) {
        try {
            val am = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            am.cancel(refreshPendingIntent(context))
        } catch (_: Throwable) {}
    }

    private fun refreshPendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, TilecraftRefreshReceiver::class.java).apply {
            action = "com.tilecraft.ACTION_REFRESH_WIDGETS"
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
            (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
        return PendingIntent.getBroadcast(context, 9001, intent, flags)
    }
}

abstract class TilecraftBaseWidgetProvider(private val sizeKey: String) : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        TilecraftStore.pollStepSensorOnce(context) {
            for (id in appWidgetIds) TilecraftWidgetUpdater.updateSingleWidget(context, id)
        }
        TilecraftStore.refreshRealWeatherAsync(context)
        for (id in appWidgetIds) {
            if (TilecraftStore.getWidgetConfig(context, id) == null) {
                TilecraftStore.saveWidgetConfig(context, TilecraftStore.getLastConfigForSize(context, sizeKey, id))
            }
            TilecraftWidgetUpdater.updateSingleWidget(context, id)
        }
        TilecraftWidgetUpdater.schedulePeriodicRefresh(context)
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        TilecraftWidgetUpdater.updateSingleWidget(context, appWidgetId, newOptions)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        for (id in appWidgetIds) TilecraftStore.deleteWidgetConfig(context, id)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        TilecraftWidgetUpdater.updateAllWidgets(context)
    }
}

class TilecraftSmallWidgetProvider : TilecraftBaseWidgetProvider("small2x2")
class TilecraftMediumWidgetProvider : TilecraftBaseWidgetProvider("medium4x2")
class TilecraftLargeWidgetProvider : TilecraftBaseWidgetProvider("large4x4")

class TilecraftPinReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val appWidgetId = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) return
        val bound = TilecraftStore.consumePendingPin(context, appWidgetId)
        TilecraftWidgetUpdater.updateSingleWidget(context, appWidgetId)
        TilecraftWidgetUpdater.schedulePeriodicRefresh(context)
        if (bound != null) MainActivity.notifyWidgetPinned(bound)
    }
}

class TilecraftRefreshReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        TilecraftStore.pollStepSensorOnce(context) { TilecraftWidgetUpdater.updateAllWidgets(context) }
        TilecraftStore.refreshRealWeatherAsync(context)
        TilecraftWidgetUpdater.updateAllWidgets(context)
    }
}

class TilecraftActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val act = intent.getStringExtra("btn_action") ?: return
        val nowMs = System.currentTimeMillis()

        when (act) {
            "media_play_pause" -> { TilecraftMediaHelper.dispatchMediaAction(context, "play_pause"); return }
            "media_next" -> { TilecraftMediaHelper.dispatchMediaAction(context, "next"); return }
            "media_prev" -> { TilecraftMediaHelper.dispatchMediaAction(context, "prev"); return }
            "vol_up" -> { TilecraftMediaHelper.adjustMediaVolume(context, 1); return }
            "vol_down" -> { TilecraftMediaHelper.adjustMediaVolume(context, -1); return }
            "refresh_weather" -> { TilecraftStore.refreshRealWeatherAsync(context, force = true); return }
            "open_alarm" -> {
                try {
                    val i = Intent(AlarmClock.ACTION_SHOW_ALARMS).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK }
                    context.startActivity(i)
                } catch (_: Throwable) {}
                return
            }
            "open_camera" -> {
                TilecraftStore.mutateUserData(context) { u ->
                    u.put("analogRollLeft", max(0, u.optInt("analogRollLeft", 24) - 1))
                }
                try {
                    val i = Intent(MediaStore.INTENT_ACTION_STILL_IMAGE_CAMERA).apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK }
                    context.startActivity(i)
                } catch (_: Throwable) {}
            }
            "pomo_toggle" -> TilecraftStore.mutateUserData(context) { u ->
                val running = u.optBoolean("pomoRunning", false)
                if (running) {
                    u.put("pomoRemainingSec", TilecraftStore.currentPomodoroSec(u))
                    u.put("pomoRunning", false)
                    u.put("pomoEndMs", 0L)
                } else {
                    val rem = u.optInt("pomoRemainingSec", 25 * 60).let { if (it <= 0) u.optInt("pomoDurationSec", 25 * 60) else it }
                    u.put("pomoRunning", true)
                    u.put("pomoEndMs", nowMs + rem * 1000L)
                }
            }
            "pomo_reset" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("pomoRunning", false)
                u.put("pomoEndMs", 0L)
                u.put("pomoRemainingSec", u.optInt("pomoDurationSec", 25 * 60))
            }
            "chrono_toggle" -> TilecraftStore.mutateUserData(context) { u ->
                val running = u.optBoolean("chronoRunning", false)
                if (running) {
                    u.put("chronoAccumSec", TilecraftStore.currentChronoSec(u))
                    u.put("chronoRunning", false)
                    u.put("chronoStartMs", 0L)
                } else {
                    u.put("chronoRunning", true)
                    u.put("chronoStartMs", nowMs)
                }
            }
            "chrono_reset" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("chronoRunning", false); u.put("chronoStartMs", 0L); u.put("chronoAccumSec", 0)
            }
            "break_toggle" -> TilecraftStore.mutateUserData(context) { u ->
                val running = u.optBoolean("breakRunning", false)
                if (running) {
                    u.put("breakRemainingSec", TilecraftStore.currentBreakSec(u))
                    u.put("breakRunning", false); u.put("breakEndMs", 0L)
                } else {
                    val rem = u.optInt("breakRemainingSec", 15 * 60).let { if (it <= 0) 15 * 60 else it }
                    u.put("breakRunning", true); u.put("breakEndMs", nowMs + rem * 1000L)
                }
            }
            "break_reset" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("breakRunning", false); u.put("breakEndMs", 0L); u.put("breakRemainingSec", u.optInt("breakDurationSec", 15 * 60))
            }
            "dual_toggle" -> TilecraftStore.mutateUserData(context) { u ->
                val running = u.optBoolean("dual1Running", false)
                if (running) {
                    val rem = max(0L, (u.optLong("dual1EndMs", 0L) - nowMs) / 1000L).toInt()
                    u.put("dual1RemainSec", rem); u.put("dual1Running", false); u.put("dual1EndMs", 0L)
                } else {
                    val rem = u.optInt("dual1RemainSec", 225).let { if (it <= 0) 225 else it }
                    u.put("dual1Running", true); u.put("dual1EndMs", nowMs + rem * 1000L)
                }
            }
            "dual_reset" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("dual1Running", false); u.put("dual1EndMs", 0L); u.put("dual1RemainSec", 225)
            }
            "fasting_toggle" -> TilecraftStore.mutateUserData(context) { u ->
                val running = u.optBoolean("fastingRunning", false)
                u.put("fastingRunning", !running)
                u.put("fastingStartMs", if (!running) nowMs else 0L)
            }
            "water_add" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("waterLiters", min(6.0, Math.round((u.optDouble("waterLiters", 1.2) + 0.2) * 10.0) / 10.0))
            }
            "water_sub" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("waterLiters", max(0.0, Math.round((u.optDouble("waterLiters", 1.2) - 0.2) * 10.0) / 10.0))
            }
            "caffeine_add" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("caffeineMg", u.optInt("caffeineMg", 60) + 60)
            }
            "caffeine_sub" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("caffeineMg", max(0, u.optInt("caffeineMg", 60) - 60))
            }
            "protein_add" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("proteinGrams", u.optInt("proteinGrams", 75) + 10)
            }
            "protein_sub" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("proteinGrams", max(0, u.optInt("proteinGrams", 75) - 10))
            }
            "vitamins_toggle" -> TilecraftStore.mutateUserData(context) { u ->
                val tot = max(1, u.optInt("vitaminsTotal", 2))
                val cur = u.optInt("vitaminsTaken", 0)
                u.put("vitaminsTaken", if (cur >= tot) 0 else cur + 1)
            }
            "stand_add" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("standHours", min(24, u.optInt("standHours", 6) + 1))
            }
            "book_add" -> TilecraftStore.mutateUserData(context) { u ->
                val tot = max(1, u.optInt("bookTotalPages", 320))
                u.put("bookPage", min(tot, u.optInt("bookPage", 120) + 5))
            }
            "sprint_add" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("sprintsToday", u.optInt("sprintsToday", 2) + 1)
            }
            "commit_add" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("commitsThisWeek", u.optInt("commitsThisWeek", 12) + 1)
            }
            "spend_add" -> TilecraftStore.mutateUserData(context) { u ->
                u.put("weeklySpend", u.optDouble("weeklySpend", 85.0) + 10.0)
            }
            "task_toggle_next" -> TilecraftStore.mutateUserData(context) { u ->
                val arr = u.optJSONArray("tasks") ?: JSONArray()
                var toggled = false
                for (i in 0 until arr.length()) {
                    val obj = arr.optJSONObject(i) ?: continue
                    if (!obj.optBoolean("done", false)) {
                        obj.put("done", true); toggled = true; break
                    }
                }
                if (!toggled && arr.length() > 0) {
                    for (i in 0 until arr.length()) arr.optJSONObject(i)?.put("done", false)
                }
                u.put("tasks", arr)
            }
            "habit_toggle_today" -> TilecraftStore.mutateUserData(context) { u ->
                val arr = u.optJSONArray("habitDays") ?: JSONArray("[false,false,false,false,false,false,false]")
                val calDay = Calendar.getInstance().get(Calendar.DAY_OF_WEEK)
                val idx = if (calDay == Calendar.SUNDAY) 6 else (calDay - 2).coerceIn(0, 6)
                arr.put(idx, !arr.optBoolean(idx, false))
                u.put("habitDays", arr)
            }
        }

        TilecraftWidgetUpdater.updateAllWidgets(context)
        MainActivity.notifyLiveDataChanged(context)
    }
}
