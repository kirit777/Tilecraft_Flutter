package com.tilecraft.tilecraft

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.*
import android.os.Build
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.SimpleDateFormat
import java.util.*
import kotlin.math.*

private data class Palette(
    val bg: Int,
    val fg: Int,
    val subFg: Int,
    val accent: Int,
    val innerBg: Int,
    val border: Int
)

private data class WidgetActionBtn(
    val label: String,
    val action: String
)

object TilecraftWidgetRenderer {

    private fun paletteFor(theme: String, hasPhoto: Boolean): Palette {
        val base = when (theme) {
            "citrus" -> Palette(
                bg = Color.parseColor("#A3F145"),
                fg = Color.parseColor("#162B04"),
                subFg = Color.parseColor("#33590E"),
                accent = Color.parseColor("#1E3E05"),
                innerBg = Color.parseColor("#93DF37"),
                border = Color.parseColor("#94E039")
            )
            "white" -> Palette(
                bg = Color.parseColor("#FFFFFF"),
                fg = Color.parseColor("#0E1726"),
                subFg = Color.parseColor("#647285"),
                accent = Color.parseColor("#65A30D"),
                innerBg = Color.parseColor("#F1F5F9"),
                border = Color.parseColor("#E2E8F0")
            )
            "mist" -> Palette(
                bg = Color.parseColor("#ECF1F5"),
                fg = Color.parseColor("#0E1726"),
                subFg = Color.parseColor("#647285"),
                accent = Color.parseColor("#0B1524"),
                innerBg = Color.parseColor("#DCE5EE"),
                border = Color.parseColor("#D5DFE9")
            )
            else -> Palette(
                bg = Color.parseColor("#0B1524"),
                fg = Color.parseColor("#FFFFFF"),
                subFg = Color.parseColor("#93A4BA"),
                accent = Color.parseColor("#A3F145"),
                innerBg = Color.parseColor("#1A2940"),
                border = Color.parseColor("#1D2E48")
            )
        }
        return if (hasPhoto) {
            base.copy(
                fg = Color.WHITE,
                subFg = Color.argb(215, 255, 255, 255),
                accent = Color.parseColor("#A3F145"),
                innerBg = Color.argb(125, 0, 0, 0)
            )
        } else base
    }

    private fun defaultDpForSize(size: String): Pair<Int, Int> = when (size) {
        "small2x2" -> 160 to 160
        "large4x4" -> 332 to 332
        else -> 332 to 160
    }

    private fun computeCanvasPixels(widthDp: Int, heightDp: Int): Pair<Int, Int> {
        val safeW = widthDp.coerceIn(100, 600).toFloat()
        val safeH = heightDp.coerceIn(100, 600).toFloat()
        val aspect = safeW / safeH
        val maxPixels = 155_000.0
        val targetH = sqrt(maxPixels / aspect).roundToInt().coerceIn(200, 520)
        val targetW = (targetH * aspect).roundToInt().coerceIn(200, 620)
        return targetW to targetH
    }

    private fun actionsForTile(tileId: String, snap: Map<String, Any?>, u: JSONObject): List<WidgetActionBtn> {
        val playing = snap["isAudioActive"] as? Boolean ?: false
        return when (tileId) {
            "now_playing", "sunday_mixtape", "podcast_player", "solaris_ep",
            "audiobook_chapter", "live_lyrics", "rainforest_sound" -> listOf(
                WidgetActionBtn("⏮", "media_prev"),
                WidgetActionBtn(if (playing) "⏸" else "▶", "media_play_pause"),
                WidgetActionBtn("⏭", "media_next")
            )
            "media_vol", "audio_equalizer" -> listOf(
                WidgetActionBtn("−", "vol_down"),
                WidgetActionBtn(if (playing) "⏸" else "▶", "media_play_pause"),
                WidgetActionBtn("+", "vol_up")
            )
            "pomodoro" -> listOf(
                WidgetActionBtn("↺", "pomo_reset"),
                WidgetActionBtn(if (u.optBoolean("pomoRunning")) "⏸" else "▶", "pomo_toggle")
            )
            "chronograph" -> listOf(
                WidgetActionBtn("↺", "chrono_reset"),
                WidgetActionBtn(if (u.optBoolean("chronoRunning")) "⏸" else "▶", "chrono_toggle")
            )
            "quick_break" -> listOf(
                WidgetActionBtn("↺", "break_reset"),
                WidgetActionBtn(if (u.optBoolean("breakRunning")) "⏸" else "▶", "break_toggle")
            )
            "dual_timers" -> listOf(
                WidgetActionBtn("↺", "dual_reset"),
                WidgetActionBtn(if (u.optBoolean("dual1Running")) "⏸" else "▶", "dual_toggle")
            )
            "fasting_window" -> listOf(
                WidgetActionBtn(if (u.optBoolean("fastingRunning")) "Stop" else "Start", "fasting_toggle")
            )
            "hydration" -> listOf(
                WidgetActionBtn("−", "water_sub"),
                WidgetActionBtn("+", "water_add")
            )
            "caffeine" -> listOf(
                WidgetActionBtn("−", "caffeine_sub"),
                WidgetActionBtn("+", "caffeine_add")
            )
            "macro_pulse" -> listOf(
                WidgetActionBtn("−", "protein_sub"),
                WidgetActionBtn("+", "protein_add")
            )
            "vitamins" -> listOf(
                WidgetActionBtn("✓", "vitamins_toggle")
            )
            "stand_hours" -> listOf(
                WidgetActionBtn("+", "stand_add")
            )
            "book_progress" -> listOf(
                WidgetActionBtn("+5", "book_add")
            )
            "sprints_today" -> listOf(
                WidgetActionBtn("+", "sprint_add")
            )
            "code_commit_pulse" -> listOf(
                WidgetActionBtn("+", "commit_add")
            )
            "weekly_spend" -> listOf(
                WidgetActionBtn("+$", "spend_add")
            )
            "todays_agenda" -> listOf(
                WidgetActionBtn("✓", "task_toggle_next")
            )
            "habit_streak_grid" -> listOf(
                WidgetActionBtn("✓", "habit_toggle_today")
            )
            "morning_alarm" -> listOf(
                WidgetActionBtn("⏰", "open_alarm")
            )
            "analog_roll" -> listOf(
                WidgetActionBtn("📷", "open_camera")
            )
            "sf_weather", "air_quality", "uv_index", "five_day_outlook", "rain_radar_pulse" -> listOf(
                WidgetActionBtn("↻", "refresh_weather")
            )
            else -> emptyList()
        }
    }

    fun buildRemoteViews(
        context: Context,
        cfg: PlacedWidgetConfig,
        widthDp: Int = 0,
        heightDp: Int = 0,
        attachClickIntent: Boolean = true
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.tilecraft_widget_layout)

        val (defW, defH) = defaultDpForSize(cfg.size)
        val slotW = if (widthDp > 40) widthDp else defW
        val slotH = if (heightDp > 40) heightDp else defH
        val (bmpW, bmpH) = computeCanvasPixels(slotW, slotH)

        val usesNativeLiveClock =
            cfg.tileId == "minimal_flip_clock" || cfg.tileId == "nixie_glow_bar"

        val hasPhoto = !cfg.photoPath.isNullOrEmpty() && File(cfg.photoPath).exists()
        val pal = paletteFor(cfg.theme, hasPhoto)
        val snap = TilecraftStore.getLiveSnapshot(context)
        val uData = TilecraftStore.getUserDataJson(context)

        val bmp = drawTileBitmap(context, cfg, pal, hasPhoto, usesNativeLiveClock, bmpW, bmpH, snap, uData)
        views.setImageViewBitmap(R.id.widget_image, bmp)

        // Live native TextClock for digital clocks
        if (usesNativeLiveClock) {
            views.setViewVisibility(R.id.live_clock_overlay, View.VISIBLE)
            val mainFmt = if (cfg.use24HourClock) "HH:mm" else "hh:mm"
            views.setCharSequence(R.id.live_clock_main, "setFormat12Hour", mainFmt)
            views.setCharSequence(R.id.live_clock_main, "setFormat24Hour", mainFmt)
            views.setTextColor(
                R.id.live_clock_main,
                if (cfg.tileId == "nixie_glow_bar") Color.parseColor("#A3F145") else pal.fg
            )
            val isNarrow = slotW < 210
            val mainSp = when {
                isNarrow -> (slotW * 0.165f).coerceIn(20f, 28f)
                slotH >= 240 -> (min(slotW, slotH) * 0.155f).coerceIn(34f, 48f)
                else -> (min(slotW * 0.12f, slotH * 0.24f)).coerceIn(26f, 38f)
            }
            val secSp = (mainSp * 0.42f).coerceIn(10f, 16f)
            views.setTextViewTextSize(R.id.live_clock_main, TypedValue.COMPLEX_UNIT_SP, mainSp)
            views.setTextViewTextSize(R.id.live_clock_sec, TypedValue.COMPLEX_UNIT_SP, secSp)
            if (cfg.showLiveSeconds) {
                views.setViewVisibility(R.id.live_clock_sec, View.VISIBLE)
                views.setTextColor(R.id.live_clock_sec, pal.accent)
            } else {
                views.setViewVisibility(R.id.live_clock_sec, View.GONE)
            }
        } else {
            views.setViewVisibility(R.id.live_clock_overlay, View.GONE)
        }

        // Direct interactive action buttons right on the Home Screen widget
        val actions = actionsForTile(cfg.tileId, snap, uData)
        val btnIds = intArrayOf(R.id.btn_action_1, R.id.btn_action_2, R.id.btn_action_3)
        if (actions.isNotEmpty()) {
            views.setViewVisibility(R.id.widget_action_bar, View.VISIBLE)
            for (i in btnIds.indices) {
                if (i < actions.size) {
                    val act = actions[i]
                    views.setViewVisibility(btnIds[i], View.VISIBLE)
                    views.setTextViewText(btnIds[i], act.label)
                    if (attachClickIntent) {
                        val intent = Intent(context, TilecraftActionReceiver::class.java).apply {
                            action = "com.tilecraft.ACTION_WIDGET_BTN"
                            putExtra("btn_action", act.action)
                            putExtra("app_widget_id", cfg.appWidgetId)
                        }
                        val reqCode = (cfg.appWidgetId.coerceAtLeast(1) * 10) + i
                        val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                            (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
                        val pi = PendingIntent.getBroadcast(context, reqCode, intent, flags)
                        views.setOnClickPendingIntent(btnIds[i], pi)
                    }
                } else {
                    views.setViewVisibility(btnIds[i], View.GONE)
                }
            }
        } else {
            views.setViewVisibility(R.id.widget_action_bar, View.GONE)
        }

        // Tapping widget body opens dedicated Editor + Data Controls for this exact appWidgetId
        if (attachClickIntent && cfg.appWidgetId > 0) {
            val editIntent = Intent(context, MainActivity::class.java).apply {
                action = "com.tilecraft.ACTION_EDIT_WIDGET_${cfg.appWidgetId}"
                putExtra("edit_app_widget_id", cfg.appWidgetId)
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or
                (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
            val pi = PendingIntent.getActivity(context, cfg.appWidgetId, editIntent, flags)
            views.setOnClickPendingIntent(R.id.widget_root, pi)
        }

        return views
    }

    private fun drawTileBitmap(
        context: Context,
        cfg: PlacedWidgetConfig,
        pal: Palette,
        hasPhoto: Boolean,
        leaveSpaceForLiveClock: Boolean,
        w: Int,
        h: Int,
        snap: Map<String, Any?>,
        uData: JSONObject
    ): Bitmap {
        val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val c = Canvas(bmp)
        val u = min(w, h).toFloat() / 300f

        val inset = 2f * u
        val rect = RectF(inset, inset, w - inset, h - inset)
        val radius = (42f * u).coerceIn(24f, 52f)

        val clipPath = Path().apply { addRoundRect(rect, radius, radius, Path.Direction.CW) }
        c.save()
        c.clipPath(clipPath)

        c.drawRect(rect, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.bg })

        if (hasPhoto && cfg.photoPath != null) {
            decodeCroppedPhoto(cfg.photoPath, w, h)?.let { photo ->
                c.drawBitmap(photo, null, rect, Paint(Paint.FILTER_BITMAP_FLAG))
                photo.recycle()
                c.drawRect(rect, Paint().apply {
                    shader = LinearGradient(
                        0f, 0f, 0f, h.toFloat(),
                        Color.argb(95, 0, 0, 0),
                        Color.argb(175, 0, 0, 0),
                        Shader.TileMode.CLAMP
                    )
                })
            }
        }

        val now = Calendar.getInstance()
        when (cfg.tileId) {
            "minimal_flip_clock", "nixie_glow_bar" ->
                drawLiveClockBackdrop(c, w, h, u, cfg, pal, now, snap, leaveSpaceForLiveClock)
            "swiss_dial" -> drawSwissDial(c, w, h, u, pal, now)
            "atelier_desk_clock" -> drawAtelierClock(c, w, h, u, cfg, pal, now, uData)
            "binary_matrix" -> drawBinaryMatrix(c, w, h, u, pal, now)
            "global_studio_board" -> drawGlobalStudioBoard(c, w, h, u, cfg, pal)
            "solar_daylight_arc" -> drawSolarArc(c, w, h, u, pal, now, snap)
            "sf_weather" -> drawWeatherHero(c, w, h, u, pal, snap)
            "five_day_outlook" -> drawFiveDayOutlook(c, w, h, u, pal, snap)
            "saved_cities_weather" -> drawSavedCitiesWeather(c, w, h, u, pal, snap)
            "rain_radar_pulse" -> drawRainRadar(c, w, h, u, pal, snap)
            "habit_streak_grid" -> drawHabitStreak(c, w, h, u, pal, uData)
            "todays_agenda" -> drawTodaysAgenda(c, w, h, u, pal, uData)
            "sprint_board" -> drawSprintBoard(c, w, h, u, pal, uData)
            "sleep_recovery" -> drawSleepRecovery(c, w, h, u, pal, uData)
            "strength_split" -> drawStrengthSplit(c, w, h, u, pal, uData)
            "activity_rings" -> drawActivityRings(c, w, h, u, pal, snap, uData)
            "now_playing", "sunday_mixtape", "podcast_player", "solaris_ep",
            "audiobook_chapter", "live_lyrics", "rainforest_sound" ->
                drawNowPlaying(c, w, h, u, cfg, pal, snap)
            "audio_equalizer" -> drawAudioEq(c, w, h, u, pal, snap)
            "wallpaper_collage", "photo_frame", "polaroid" ->
                drawPhotoWidget(c, w, h, u, cfg, pal, uData)
            else ->
                drawSmartRealMetricTile(c, w, h, u, cfg, pal, now, snap, uData)
        }

        c.restore()

        c.drawRoundRect(
            rect, radius, radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                style = Paint.Style.STROKE
                strokeWidth = max(2f, 2.5f * u)
                color = if (hasPhoto) Color.argb(60, 255, 255, 255) else pal.border
            }
        )
        return bmp
    }

    private fun decodeCroppedPhoto(path: String, reqW: Int, reqH: Int): Bitmap? {
        return try {
            val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(path, opts)
            var sample = 1
            while ((opts.outWidth / sample) > reqW * 2 && (opts.outHeight / sample) > reqH * 2) sample *= 2
            val decoded = BitmapFactory.decodeFile(path, BitmapFactory.Options().apply { inSampleSize = sample }) ?: return null
            val scale = max(reqW.toFloat() / decoded.width, reqH.toFloat() / decoded.height)
            val sw = (decoded.width * scale).roundToInt().coerceAtLeast(reqW)
            val sh = (decoded.height * scale).roundToInt().coerceAtLeast(reqH)
            val scaled = Bitmap.createScaledBitmap(decoded, sw, sh, true)
            if (scaled != decoded) decoded.recycle()
            val x = ((sw - reqW) / 2).coerceAtLeast(0)
            val y = ((sh - reqH) / 2).coerceAtLeast(0)
            val cropped = Bitmap.createBitmap(scaled, x, y, reqW, reqH)
            if (cropped != scaled) scaled.recycle()
            cropped
        } catch (_: Throwable) { null }
    }

    private fun textPaint(color: Int, size: Float, bold: Boolean = false, mono: Boolean = false): Paint {
        return Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            this.textSize = size
            typeface = when {
                mono && bold -> Typeface.create(Typeface.MONOSPACE, Typeface.BOLD)
                mono -> Typeface.MONOSPACE
                bold -> Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
                else -> Typeface.SANS_SERIF
            }
        }
    }

    private fun fitTextPaint(
        text: String, maxWidth: Float, color: Int, maxSize: Float, minSize: Float,
        bold: Boolean = false, mono: Boolean = false
    ): Paint {
        var sz = maxSize
        val p = textPaint(color, sz, bold, mono)
        while (sz > minSize && p.measureText(text) > maxWidth) {
            sz -= 1.5f
            p.textSize = sz
        }
        return p
    }

    private fun drawPill(c: Canvas, text: String, x: Float, y: Float, bg: Int, fg: Int, textSize: Float): Float {
        val tp = textPaint(fg, textSize, bold = true)
        val tw = tp.measureText(text)
        val padH = textSize * 0.72f
        val pillH = textSize * 1.78f
        val r = RectF(x, y, x + tw + padH * 2, y + pillH)
        c.drawRoundRect(r, pillH / 2, pillH / 2, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = bg })
        val baseline = r.centerY() - (tp.descent() + tp.ascent()) / 2f
        c.drawText(text, x + padH, baseline, tp)
        return r.width()
    }

    private fun drawLiveClockBackdrop(
        c: Canvas, w: Int, h: Int, u: Float, cfg: PlacedWidgetConfig, pal: Palette,
        now: Calendar, snap: Map<String, Any?>, leaveSpaceForLiveClock: Boolean
    ) {
        val pad = 26f * u
        val isWide = w.toFloat() / h.toFloat() > 1.35f
        val dayBadge = SimpleDateFormat("EEE d", Locale.US).format(now.time).uppercase(Locale.US)
        val tz = TimeZone.getDefault().getDisplayName(false, TimeZone.SHORT)
        val city = (snap["city"] as? String ?: "LOCAL").uppercase(Locale.US)

        if (isWide) {
            val sizeTag = when (cfg.size) { "small2x2" -> "2×2"; "large4x4" -> "4×4"; else -> "4×2" }
            drawPill(c, sizeTag, pad, pad, pal.innerBg, pal.accent, 17f * u)
            val rightMeta = "$city · $tz"
            val mp = fitTextPaint(rightMeta, w * 0.48f, pal.subFg, 17f * u, 11f * u, bold = true)
            c.drawText(rightMeta, w - mp.measureText(rightMeta) - pad, pad + 21f * u, mp)

            val badgeSize = 18f * u
            val bw = textPaint(Color.BLACK, badgeSize, true).measureText(dayBadge) + badgeSize * 1.44f
            drawPill(c, dayBadge, w - bw - pad, h - pad - 58f * u, Color.parseColor("#A3F145"), Color.parseColor("#0B1524"), badgeSize)
            val label = if (cfg.tileId == "nixie_glow_bar") "Nixie Glow" else "Flip Clock"
            val lp = textPaint(pal.subFg, 17f * u)
            c.drawText(label, w - lp.measureText(label) - pad, h - pad, lp)
        } else {
            val badgeSize = 16f * u
            val bw = textPaint(Color.BLACK, badgeSize, true).measureText(dayBadge) + badgeSize * 1.44f
            drawPill(c, dayBadge, w - bw - pad, pad, Color.parseColor("#A3F145"), Color.parseColor("#0B1524"), badgeSize)
            val mp = fitTextPaint(city, w - bw - pad * 2.5f, pal.subFg, 16f * u, 10f * u, bold = true)
            c.drawText(city, pad, pad + 20f * u, mp)
            val subLabel = if (cfg.tileId == "nixie_glow_bar") "Nixie Glow Bar" else "Minimal Flip Clock"
            c.drawText(subLabel, pad, pad + 48f * u, textPaint(pal.subFg, 15f * u))
        }

        if (!leaveSpaceForLiveClock) {
            val fmt = if (cfg.use24HourClock) "HH:mm" else "hh:mm"
            val tStr = SimpleDateFormat(fmt, Locale.US).format(now.time)
            c.drawText(tStr, pad, h - pad, fitTextPaint(tStr, w - pad * 2, pal.fg, 68f * u, 28f * u, bold = true, mono = true))
        }
    }

    private fun drawSwissDial(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, now: Calendar) {
        val pad = 24f * u
        c.drawText("LIVE", pad, pad + 16f * u, textPaint(pal.subFg, 15f * u, bold = true))
        c.drawCircle(w - pad - 6f * u, pad + 10f * u, 6.5f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.accent })

        val cx = w / 2f; val cy = h / 2f; val r = min(w, h) * 0.30f
        c.drawCircle(cx, cy, r, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE; strokeWidth = 3f * u
            color = Color.argb(110, Color.red(pal.subFg), Color.green(pal.subFg), Color.blue(pal.subFg))
        })
        for (i in 0 until 12) {
            val a = Math.toRadians((i * 30 - 90).toDouble())
            val major = i % 3 == 0
            val rIn = r - (if (major) 12f else 7f) * u
            c.drawLine((cx + rIn * cos(a)).toFloat(), (cy + rIn * sin(a)).toFloat(),
                (cx + (r - 2f * u) * cos(a)).toFloat(), (cy + (r - 2f * u) * sin(a)).toFloat(),
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = if (major) pal.fg else pal.subFg
                    strokeWidth = (if (major) 3.2f else 1.8f) * u; strokeCap = Paint.Cap.ROUND
                })
        }
        val hrA = Math.toRadians((now.get(Calendar.HOUR) * 30.0 + now.get(Calendar.MINUTE) * 0.5 - 90.0))
        val mnA = Math.toRadians((now.get(Calendar.MINUTE) * 6.0 - 90.0))
        val scA = Math.toRadians((now.get(Calendar.SECOND) * 6.0 - 90.0))
        c.drawLine(cx, cy, (cx + r * 0.48 * cos(hrA)).toFloat(), (cy + r * 0.48 * sin(hrA)).toFloat(),
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.fg; strokeWidth = 5.5f * u; strokeCap = Paint.Cap.ROUND })
        c.drawLine(cx, cy, (cx + r * 0.72 * cos(mnA)).toFloat(), (cy + r * 0.72 * sin(mnA)).toFloat(),
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.fg; strokeWidth = 3.8f * u; strokeCap = Paint.Cap.ROUND })
        c.drawLine(cx, cy, (cx + r * 0.78 * cos(scA)).toFloat(), (cy + r * 0.78 * sin(scA)).toFloat(),
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.accent; strokeWidth = 2.4f * u; strokeCap = Paint.Cap.ROUND })
        c.drawCircle(cx, cy, 4.8f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.accent })
        c.drawText("Swiss Dial", pad, h - pad, textPaint(pal.fg, 20f * u, bold = true))
    }

    private fun drawAtelierClock(c: Canvas, w: Int, h: Int, u: Float, cfg: PlacedWidgetConfig, pal: Palette, now: Calendar, uData: JSONObject) {
        val pad = 24f * u
        c.drawText("ATELIER DESK CLOCK", pad, pad + 16f * u, textPaint(pal.subFg, 15f * u, bold = true))
        val cx = w * 0.27f; val cy = h * 0.58f; val r = min(w * 0.20f, h * 0.28f)
        c.drawCircle(cx, cy, r, Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = 3f * u; color = pal.subFg })
        val hrA = Math.toRadians((now.get(Calendar.HOUR) * 30.0 + now.get(Calendar.MINUTE) * 0.5 - 90.0))
        val mnA = Math.toRadians((now.get(Calendar.MINUTE) * 6.0 - 90.0))
        c.drawLine(cx, cy, (cx + r * 0.5 * cos(hrA)).toFloat(), (cy + r * 0.5 * sin(hrA)).toFloat(),
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.fg; strokeWidth = 4.8f * u; strokeCap = Paint.Cap.ROUND })
        c.drawLine(cx, cy, (cx + r * 0.74 * cos(mnA)).toFloat(), (cy + r * 0.74 * sin(mnA)).toFloat(),
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.fg; strokeWidth = 3.2f * u; strokeCap = Paint.Cap.ROUND })
        c.drawCircle(cx, cy, 4.2f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.accent })

        val fmt = if (cfg.use24HourClock) "HH:mm" else "hh:mm"
        val tStr = SimpleDateFormat(fmt, Locale.US).format(now.time)
        val dStr = SimpleDateFormat("EEE · MMM d", Locale.US).format(now.time)
        c.drawText(tStr, w * 0.53f, cy + 4f * u, fitTextPaint(tStr, w * 0.42f, pal.fg, 44f * u, 20f * u, bold = true, mono = true))
        c.drawText(dStr, w * 0.53f, cy + 32f * u, fitTextPaint(dStr, w * 0.42f, pal.subFg, 17f * u, 11f * u, bold = true))
        val alarm = "ALARM ${uData.optString("alarmTime", "06:30")}"
        c.drawText(alarm, w * 0.53f, cy + 56f * u, textPaint(pal.accent, 14f * u, bold = true))
    }

    private fun drawBinaryMatrix(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, now: Calendar) {
        val pad = 24f * u
        c.drawText("BINARY", pad, pad + 16f * u, textPaint(pal.subFg, 15f * u, bold = true))
        val hr = now.get(Calendar.HOUR_OF_DAY); val mn = now.get(Calendar.MINUTE)
        val digits = intArrayOf(hr / 10, hr % 10, mn / 10, mn % 10)
        val startX = w * 0.22f; val stepX = (w * 0.56f) / 3f
        val startY = h * 0.28f; val stepY = (h * 0.42f) / 3f
        val dotR = (min(stepX, stepY) * 0.28f).coerceIn(6f, 14f)
        for (col in 0 until 4) {
            for (bit in 0 until 4) {
                val on = ((digits[col] shr (3 - bit)) and 1) == 1
                c.drawCircle(startX + col * stepX, startY + bit * stepY, dotR, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = if (on) pal.accent else Color.argb(65, Color.red(pal.subFg), Color.green(pal.subFg), Color.blue(pal.subFg))
                })
            }
        }
        c.drawText("Binary Matrix", pad, h - pad, textPaint(pal.fg, 20f * u, bold = true))
    }

    private fun drawGlobalStudioBoard(c: Canvas, w: Int, h: Int, u: Float, cfg: PlacedWidgetConfig, pal: Palette) {
        val pad = 22f * u
        c.drawText("GLOBAL STUDIO", pad, pad + 15f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val zones = listOf(
            Triple("NEW YORK", "America/New_York", Color.parseColor("#0B1524") to Color.WHITE),
            Triple("LONDON", "Europe/London", pal.innerBg to pal.fg),
            Triple("TOKYO", "Asia/Tokyo", pal.innerBg to pal.fg),
            Triple("SYDNEY", "Australia/Sydney", Color.parseColor("#A3F145") to Color.parseColor("#0B1524"))
        )
        val fmtPattern = if (cfg.use24HourClock) "HH:mm" else "hh:mm"
        val gap = 10f * u; val topY = pad + 26f * u
        val cellW = (w - pad * 2 - gap) / 2f; val cellH = (h - topY - pad - gap) / 2f
        zones.forEachIndexed { idx, (city, tzId, colors) ->
            val x = pad + (idx % 2) * (cellW + gap); val y = topY + (idx / 2) * (cellH + gap)
            c.drawRoundRect(RectF(x, y, x + cellW, y + cellH), 18f * u, 18f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = colors.first })
            val sdf = SimpleDateFormat(fmtPattern, Locale.US).apply { timeZone = TimeZone.getTimeZone(tzId) }
            val timeStr = sdf.format(Date())
            c.drawText(city, x + 12f * u, y + 22f * u, fitTextPaint(city, cellW - 20f * u, Color.argb(190, Color.red(colors.second), Color.green(colors.second), Color.blue(colors.second)), 13f * u, 9f * u, bold = true))
            c.drawText(timeStr, x + 12f * u, y + cellH - 14f * u, fitTextPaint(timeStr, cellW - 20f * u, colors.second, min(cellH * 0.42f, 34f * u), 14f * u, bold = true, mono = true))
        }
    }

    private fun drawSolarArc(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, now: Calendar, snap: Map<String, Any?>) {
        val pad = 24f * u
        val sr = snap["sunrise"] as? String ?: "06:45"
        val ss = snap["sunset"] as? String ?: "18:10"
        c.drawText("SOLAR DAYLIGHT", pad, pad + 16f * u, textPaint(pal.subFg, 15f * u, bold = true))
        val curMin = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
        val srMin = parseHHmm(sr, 405); val ssMin = parseHHmm(ss, 1090)
        val t = ((curMin - srMin).toFloat() / max(60, ssMin - srMin)).coerceIn(0.05f, 0.95f)
        val p0 = PointF(pad + 6f * u, h * 0.64f); val p1 = PointF(w / 2f, h * 0.16f); val p2 = PointF(w - pad - 6f * u, h * 0.64f)
        c.drawPath(Path().apply { moveTo(p0.x, p0.y); quadTo(p1.x, p1.y, p2.x, p2.y) }, Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE; strokeWidth = 5f * u; color = pal.innerBg; strokeCap = Paint.Cap.ROUND
        })
        val sx = (1 - t) * (1 - t) * p0.x + 2 * (1 - t) * t * p1.x + t * t * p2.x
        val sy = (1 - t) * (1 - t) * p0.y + 2 * (1 - t) * t * p1.y + t * t * p2.y
        c.drawCircle(sx, sy, 13f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.argb(75, 163, 241, 69) })
        c.drawCircle(sx, sy, 7.5f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.accent })
        val fp = textPaint(pal.fg, 18f * u, bold = true, mono = true)
        c.drawText("↑ $sr", pad, h - pad, fp)
        val ssStr = "↓ $ss"
        c.drawText(ssStr, w - fp.measureText(ssStr) - pad, h - pad, fp)
    }

    private fun parseHHmm(s: String, fallback: Int): Int {
        val parts = s.split(":")
        if (parts.size != 2) return fallback
        return (parts[0].toIntOrNull() ?: return fallback) * 60 + (parts[1].toIntOrNull() ?: return fallback)
    }

    private fun drawWeatherHero(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, snap: Map<String, Any?>) {
        val pad = 24f * u
        val isCompact = w.toFloat() / h.toFloat() < 1.3f && h < 340
        val hasW = snap["hasWeather"] as? Boolean ?: false
        val city = snap["city"] as? String ?: "Local Sky"
        val temp = if (hasW) "${snap["tempC"]}°" else "--°"
        val cond = snap["condition"] as? String ?: "Syncing..."
        val hiLo = if (hasW) "$cond · H:${snap["highC"]}° L:${snap["lowC"]}°" else "Fetching weather..."

        val tp = textPaint(pal.accent, (if (isCompact) 48f else 52f) * u, bold = true, mono = true)
        val tw = tp.measureText(temp)
        val leftMax = (w - tw - pad * 2.5f).coerceAtLeast(80f)
        c.drawText(city, pad, pad + 24f * u, fitTextPaint(city, leftMax, pal.fg, 24f * u, 14f * u, bold = true))
        c.drawText(hiLo, pad, pad + 48f * u, fitTextPaint(hiLo, leftMax, pal.subFg, 15f * u, 10f * u))
        c.drawText(temp, w - tw - pad, pad + 44f * u, tp)
        if (isCompact) {
            c.drawText("Live Weather", pad, h - pad, textPaint(pal.fg, 19f * u, bold = true))
            return
        }
        val arr = try { JSONArray(snap["hourlyJson"] as? String ?: "[]") } catch (_: Throwable) { JSONArray() }
        val count = 4; val gap = 10f * u
        val boxW = (w - pad * 2 - gap * (count - 1)) / count
        val boxH = (h * 0.34f).coerceIn(64f * u, 96f * u)
        val boxY = h - pad - boxH - 18f * u
        for (i in 0 until count) {
            val x = pad + i * (boxW + gap)
            c.drawRoundRect(RectF(x, boxY, x + boxW, boxY + boxH), 16f * u, 16f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.innerBg })
            val obj = if (i < arr.length()) arr.optJSONObject(i) else null
            val lbl = obj?.optString("label", "--") ?: "--"
            val tVal = if (obj != null) "${obj.optInt("temp")}°" else "--°"
            val lp = textPaint(pal.subFg, 14f * u, bold = true)
            val vp = textPaint(pal.fg, 19f * u, bold = true, mono = true)
            c.drawText(lbl, x + (boxW - lp.measureText(lbl)) / 2f, boxY + boxH * 0.38f, lp)
            c.drawText(tVal, x + (boxW - vp.measureText(tVal)) / 2f, boxY + boxH * 0.78f, vp)
        }
    }

    private fun drawSavedCitiesWeather(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, snap: Map<String, Any?>) {
        val pad = 22f * u
        c.drawText("SAVED CITIES · LIVE", pad, pad + 15f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val arr = try { JSONArray(snap["citiesJson"] as? String ?: "[]") } catch (_: Throwable) { JSONArray() }
        val gap = 10f * u; val topY = pad + 26f * u
        val cellW = (w - pad * 2 - gap) / 2f; val cellH = (h - topY - pad - gap) / 2f
        for (i in 0 until 4) {
            val x = pad + (i % 2) * (cellW + gap); val y = topY + (i / 2) * (cellH + gap)
            c.drawRoundRect(RectF(x, y, x + cellW, y + cellH), 16f * u, 16f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.innerBg })
            val obj = if (i < arr.length()) arr.optJSONObject(i) else null
            val name = obj?.optString("name", "--") ?: "--"
            val cond = obj?.optString("cond", "") ?: ""
            val temp = if (obj != null) "${obj.optInt("temp")}°" else "--°"
            c.drawText(name, x + 12f * u, y + 24f * u, fitTextPaint(name, cellW - 20f * u, pal.fg, 16f * u, 11f * u, bold = true))
            c.drawText(cond, x + 12f * u, y + 44f * u, fitTextPaint(cond, cellW - 20f * u, pal.subFg, 12f * u, 9f * u))
            c.drawText(temp, x + 12f * u, y + cellH - 14f * u, textPaint(pal.accent, 26f * u, bold = true, mono = true))
        }
    }

    private fun drawFiveDayOutlook(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, snap: Map<String, Any?>) {
        val pad = 24f * u
        val city = snap["city"] as? String ?: "Local"
        c.drawText("SKY OUTLOOK · ${city.uppercase(Locale.US)}", pad, pad + 16f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val arr = try { JSONArray(snap["dailyJson"] as? String ?: "[]") } catch (_: Throwable) { JSONArray() }
        val rowCount = max(1, min(4, arr.length()))
        val startY = pad + 44f * u
        val rowStep = (h - startY - pad - 24f * u) / max(1, rowCount)
        for (i in 0 until rowCount) {
            val d = arr.optJSONObject(i) ?: continue
            val y = startY + i * rowStep
            val dayLbl = if (i == 0) "Today" else d.optString("date", "").takeLast(5)
            val range = "${d.optInt("min")}°/${d.optInt("max")}°"
            c.drawText(dayLbl, pad, y + 16f * u, textPaint(pal.fg, 16f * u, bold = true))
            val rp = textPaint(pal.subFg, 15f * u, bold = true, mono = true)
            val rw = rp.measureText(range)
            c.drawText(range, w - rw - pad, y + 16f * u, rp)
            val barLeft = pad + 78f * u; val barRight = w - rw - pad - 14f * u
            if (barRight > barLeft + 24f) {
                c.drawRoundRect(RectF(barLeft, y + 6f * u, barRight, y + 16f * u), 6f * u, 6f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = pal.innerBg })
                val fillFrac = ((d.optInt("max") - 5) / 40f).coerceIn(0.25f, 0.95f)
                c.drawRoundRect(RectF(barLeft, y + 6f * u, barLeft + (barRight - barLeft) * fillFrac, y + 16f * u), 6f * u, 6f * u,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply { color = if (i == 0) Color.parseColor("#A3F145") else pal.fg })
            }
        }
    }

    private fun drawRainRadar(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, snap: Map<String, Any?>) {
        val pad = 24f * u
        c.drawText("RAIN RADAR · NEXT 6H", pad, pad + 16f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val arr = try { JSONArray(snap["hourlyJson"] as? String ?: "[]") } catch (_: Throwable) { JSONArray() }
        val bars = 6; val gap = 12f * u
        val bw = (w - pad * 2 - gap * (bars - 1)) / bars
        val maxBarH = (h - pad * 2 - 58f * u).coerceAtLeast(32f)
        val baseY = h - pad - 16f * u
        for (i in 0 until bars) {
            val pct = if (i < arr.length()) arr.optJSONObject(i)?.optInt("rain", 0) ?: 0 else 0
            val bh = max(14f * u, maxBarH * (pct / 100f))
            val x = pad + i * (bw + gap)
            c.drawRoundRect(RectF(x, baseY - bh, x + bw, baseY), 10f * u, 10f * u,
                Paint(Paint.ANTI_ALIAS_FLAG).apply { color = if (pct > 30) Color.parseColor("#A3F145") else pal.innerBg })
        }
    }

    private fun drawHabitStreak(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, uData: JSONObject) {
        val pad = 24f * u
        val name = uData.optString("habitName", "Morning Run")
        val daysArr = uData.optJSONArray("habitDays") ?: JSONArray("[true,true,true,true,true,false,false]")
        var done = 0
        for (i in 0 until min(7, daysArr.length())) if (daysArr.optBoolean(i, false)) done++
        c.drawText(name, pad, pad + 20f * u, fitTextPaint(name, w - pad * 2 - 60f * u, pal.fg, 20f * u, 13f * u, bold = true))
        val cnt = "$done/7"
        val cp = textPaint(pal.accent, 18f * u, bold = true, mono = true)
        c.drawText(cnt, w - cp.measureText(cnt) - pad, pad + 20f * u, cp)

        val labels = arrayOf("M", "T", "W", "T", "F", "S", "S")
        val gap = 7f * u
        val pillW = (w - pad * 2 - gap * 6) / 7f
        val pillH = (h * 0.28f).coerceIn(32f * u, 54f * u)
        val py = h - pad - pillH - 28f * u
        for (i in 0 until 7) {
            val active = if (i < daysArr.length()) daysArr.optBoolean(i, false) else false
            val x = pad + i * (pillW + gap)
            val rect = RectF(x, py, x + pillW, py + pillH)
            c.drawRoundRect(rect, 11f * u, 11f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = if (active) Color.parseColor("#A3F145") else pal.innerBg })
            val lp = textPaint(if (active) Color.parseColor("#0B1524") else pal.subFg, 15f * u, bold = true)
            c.drawText(labels[i], rect.centerX() - lp.measureText(labels[i]) / 2f, rect.centerY() - (lp.descent() + lp.ascent()) / 2f, lp)
        }
    }

    private fun drawTodaysAgenda(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, uData: JSONObject) {
        val pad = 24f * u
        val arr = uData.optJSONArray("tasks") ?: JSONArray()
        var doneCnt = 0
        for (i in 0 until arr.length()) if (arr.optJSONObject(i)?.optBoolean("done") == true) doneCnt++
        c.drawText("Today's Tasks ($doneCnt/${arr.length()})", pad, pad + 20f * u, fitTextPaint("Today's Tasks ($doneCnt/${arr.length()})", w - pad * 2, pal.fg, 19f * u, 12f * u, bold = true))
        val count = min(3, arr.length())
        if (count == 0) {
            c.drawText("Tap to add tasks", pad, h / 2f + 8f * u, textPaint(pal.subFg, 17f * u))
            return
        }
        val startY = pad + 44f * u
        val step = (h - startY - pad - 30f * u) / max(1, count)
        for (i in 0 until count) {
            val obj = arr.optJSONObject(i) ?: continue
            val y = startY + i * step
            val done = obj.optBoolean("done", false)
            val title = obj.optString("title", "Task")
            val time = obj.optString("time", "")
            c.drawCircle(pad + 9f * u, y + 10f * u, 7.5f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = if (done) Color.parseColor("#65A30D") else pal.innerBg
            })
            val tp = textPaint(pal.subFg, 14f * u, bold = true, mono = true)
            val tw = tp.measureText(time)
            c.drawText(time, w - tw - pad, y + 15f * u, tp)
            val titleMax = (w - tw - pad * 2 - 34f * u).coerceAtLeast(60f)
            c.drawText(title, pad + 24f * u, y + 15f * u, fitTextPaint(title, titleMax, if (done) pal.subFg else pal.fg, 16f * u, 11f * u, bold = !done))
        }
    }

    private fun drawSprintBoard(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, uData: JSONObject) {
        val pad = 22f * u
        c.drawText("SPRINT BOARD", pad, pad + 15f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val cols = listOf(
            Triple("TO DO", uData.optInt("kanbanTodo", 3).toString().padStart(2, '0'), pal.innerBg to pal.fg),
            Triple("DOING", uData.optInt("kanbanDoing", 1).toString().padStart(2, '0'), Color.parseColor("#0B1524") to Color.WHITE),
            Triple("DONE", uData.optInt("kanbanDone", 5).toString().padStart(2, '0'), Color.parseColor("#A3F145") to Color.parseColor("#0B1524"))
        )
        val gap = 8f * u; val topY = pad + 28f * u
        val cw = (w - pad * 2 - gap * 2) / 3f; val ch = h - topY - pad
        cols.forEachIndexed { idx, (lbl, num, col) ->
            val x = pad + idx * (cw + gap)
            c.drawRoundRect(RectF(x, topY, x + cw, topY + ch), 16f * u, 16f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = col.first })
            c.drawText(lbl, x + 10f * u, topY + 24f * u, textPaint(Color.argb(180, Color.red(col.second), Color.green(col.second), Color.blue(col.second)), 12f * u, bold = true))
            c.drawText(num, x + 10f * u, topY + ch - 16f * u, textPaint(col.second, 30f * u, bold = true, mono = true))
        }
    }

    private fun drawSleepRecovery(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, uData: JSONObject) {
        val pad = 22f * u
        val total = uData.optDouble("sleepHours", 7.5)
        val deep = uData.optDouble("sleepDeepHours", 1.8)
        val rem = uData.optDouble("sleepRemHours", 2.0)
        c.drawText("SLEEP & RECOVERY", pad, pad + 15f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val cols = listOf(
            Triple("TOTAL", "${String.format(Locale.US, "%.1f", total)}h", Color.parseColor("#0B1524") to Color.WHITE),
            Triple("DEEP", "${String.format(Locale.US, "%.1f", deep)}h", pal.innerBg to pal.fg),
            Triple("REM", "${String.format(Locale.US, "%.1f", rem)}h", pal.innerBg to pal.fg)
        )
        val gap = 8f * u; val topY = pad + 28f * u
        val cw = (w - pad * 2 - gap * 2) / 3f; val ch = h - topY - pad
        cols.forEachIndexed { idx, (lbl, num, col) ->
            val x = pad + idx * (cw + gap)
            c.drawRoundRect(RectF(x, topY, x + cw, topY + ch), 16f * u, 16f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = col.first })
            c.drawText(lbl, x + 10f * u, topY + 24f * u, textPaint(Color.argb(180, Color.red(col.second), Color.green(col.second), Color.blue(col.second)), 12f * u, bold = true))
            c.drawText(num, x + 10f * u, topY + ch - 16f * u, fitTextPaint(num, cw - 16f * u, col.second, 24f * u, 14f * u, bold = true, mono = true))
        }
    }

    private fun drawStrengthSplit(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, uData: JSONObject) {
        val pad = 22f * u
        c.drawText("STRENGTH SPLIT", pad, pad + 15f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val cols = listOf(
            Triple("PUSH", "${uData.optInt("pushMin", 45)}m", Color.parseColor("#0B1524") to Color.WHITE),
            Triple("PULL", "${uData.optInt("pullMin", 45)}m", pal.innerBg to pal.fg),
            Triple("LEGS", "${uData.optInt("legsMin", 40)}m", pal.innerBg to pal.fg)
        )
        val gap = 8f * u; val topY = pad + 28f * u
        val cw = (w - pad * 2 - gap * 2) / 3f; val ch = h - topY - pad
        cols.forEachIndexed { idx, (lbl, num, col) ->
            val x = pad + idx * (cw + gap)
            c.drawRoundRect(RectF(x, topY, x + cw, topY + ch), 16f * u, 16f * u, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = col.first })
            c.drawText(lbl, x + 10f * u, topY + 24f * u, textPaint(Color.argb(180, Color.red(col.second), Color.green(col.second), Color.blue(col.second)), 12f * u, bold = true))
            c.drawText(num, x + 10f * u, topY + ch - 16f * u, fitTextPaint(num, cw - 16f * u, col.second, 26f * u, 14f * u, bold = true, mono = true))
        }
    }

    private fun drawActivityRings(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, snap: Map<String, Any?>, uData: JSONObject) {
        val pad = 24f * u
        val steps = snap["steps"] as? Int ?: 0
        val stepGoal = max(1000, uData.optInt("stepGoal", 10000))
        val kcal = (steps * 0.045f).roundToInt()
        val water = uData.optDouble("waterLiters", 1.2).toFloat()
        val waterGoal = max(0.5f, uData.optDouble("waterGoalLiters", 2.5).toFloat())
        val stand = uData.optInt("standHours", 6)

        val ringR = min(h * 0.28f, w * 0.19f)
        val cx = w - pad - ringR - 4f * u; val cy = h / 2f
        c.drawText("ACTIVITY", pad, pad + 16f * u, textPaint(pal.subFg, 14f * u, bold = true))
        val textMax = (cx - ringR - pad - 12f * u).coerceAtLeast(80f)
        c.drawText("$kcal kcal", pad, h * 0.54f, fitTextPaint("$kcal kcal", textMax, pal.fg, 32f * u, 16f * u, bold = true, mono = true))
        c.drawText("$steps steps · ${String.format(Locale.US, "%.1f", water)}L · $stand/12h", pad, h - pad,
            fitTextPaint("$steps steps · ${String.format(Locale.US, "%.1f", water)}L · $stand/12h", textMax + ringR, pal.subFg, 14f * u, 10f * u))

        val stroke = (ringR * 0.18f).coerceIn(5f, 11f)
        val rings = listOf(
            Triple(ringR, (steps.toFloat() / stepGoal).coerceIn(0.05f, 1f), Color.parseColor("#A3F145")),
            Triple(ringR - stroke * 1.45f, (water / waterGoal).coerceIn(0.05f, 1f), Color.parseColor("#4ADE80")),
            Triple(ringR - stroke * 2.9f, (stand / 12f).coerceIn(0.05f, 1f), Color.parseColor("#38BDF8"))
        )
        for ((r, pct, col) in rings) {
            if (r <= 4f) continue
            val oval = RectF(cx - r, cy - r, cx + r, cy + r)
            c.drawArc(oval, 0f, 360f, false, Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = stroke; color = pal.innerBg })
            c.drawArc(oval, -90f, 360f * pct, false, Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = stroke; color = col; strokeCap = Paint.Cap.ROUND })
        }
    }

    private fun drawNowPlaying(c: Canvas, w: Int, h: Int, u: Float, cfg: PlacedWidgetConfig, pal: Palette, snap: Map<String, Any?>) {
        val pad = 24f * u
        val title = snap["mediaTitle"] as? String ?: "No Media Playing"
        val artist = snap["mediaArtist"] as? String ?: "Open any music app"
        val playing = snap["isAudioActive"] as? Boolean ?: false
        val vol = snap["mediaVol"] as? Int ?: 50

        c.drawText(if (playing) "NOW PLAYING · LIVE" else "MEDIA CONTROLLER", pad, pad + 16f * u, textPaint(pal.accent, 13.5f * u, bold = true))
        c.drawText(title, pad, pad + 48f * u, fitTextPaint(title, w - pad * 2, pal.fg, 23f * u, 13f * u, bold = true))
        c.drawText("$artist · Vol $vol%", pad, pad + 72f * u, fitTextPaint("$artist · Vol $vol%", w - pad * 2, pal.subFg, 15f * u, 10.5f * u))
    }

    private fun drawAudioEq(c: Canvas, w: Int, h: Int, u: Float, pal: Palette, snap: Map<String, Any?>) {
        val pad = 24f * u
        val vol = snap["mediaVol"] as? Int ?: 50
        val active = snap["isAudioActive"] as? Boolean ?: false
        c.drawText("AUDIO EQUALIZER", pad, pad + 16f * u, textPaint(pal.subFg, 14f * u, bold = true))
        c.drawText(if (active) "Active · Vol $vol%" else "Standby · Vol $vol%", pad, pad + 44f * u, textPaint(pal.fg, 19f * u, bold = true))
        val heights = floatArrayOf(0.4f, 0.85f, 0.55f, 0.95f, 0.65f, 0.75f, 0.45f)
        val barAreaW = (w * 0.42f).coerceAtLeast(80f)
        val step = barAreaW / heights.size; val barW = step * 0.62f
        val startX = pad; val maxH = h * 0.30f; val baseY = h - pad
        for (i in heights.indices) {
            val bh = maxH * (if (active) heights[i] else 0.25f)
            val x = startX + i * step
            c.drawRoundRect(RectF(x, baseY - bh, x + barW, baseY), barW / 2, barW / 2,
                Paint(Paint.ANTI_ALIAS_FLAG).apply { color = if (i % 2 == 0) pal.accent else pal.fg })
        }
    }

    private fun drawPhotoWidget(c: Canvas, w: Int, h: Int, u: Float, cfg: PlacedWidgetConfig, pal: Palette, uData: JSONObject) {
        val pad = 20f * u
        val paths = uData.optJSONArray("photoPaths") ?: JSONArray()
        val valid = mutableListOf<String>()
        if (!cfg.photoPath.isNullOrEmpty() && File(cfg.photoPath).exists()) valid.add(cfg.photoPath)
        for (i in 0 until paths.length()) {
            val p = paths.optString(i, "")
            if (p.isNotEmpty() && File(p).exists() && !valid.contains(p)) valid.add(p)
        }
        if (cfg.tileId == "wallpaper_collage" && valid.size >= 2) {
            val gap = 8f * u
            val cw = (w - pad * 2 - gap) / 2f; val ch = (h - pad * 2 - gap) / 2f
            for (i in 0 until 4) {
                val x = pad + (i % 2) * (cw + gap); val y = pad + (i / 2) * (ch + gap)
                val r = RectF(x, y, x + cw, y + ch)
                val p = valid[i % valid.size]
                val b = decodeCroppedPhoto(p, cw.toInt().coerceAtLeast(40), ch.toInt().coerceAtLeast(40))
                if (b != null) {
                    c.save()
                    c.clipPath(Path().apply { addRoundRect(r, 14f * u, 14f * u, Path.Direction.CW) })
                    c.drawBitmap(b, null, r, Paint(Paint.FILTER_BITMAP_FLAG))
                    c.restore()
                    b.recycle()
                }
            }
            return
        }
        if (valid.isNotEmpty()) {
            val imgH = if (cfg.tileId == "polaroid") h - pad * 2 - 28f * u else h - pad * 2
            val r = RectF(pad, pad, w - pad, pad + imgH)
            val b = decodeCroppedPhoto(valid.first(), r.width().toInt().coerceAtLeast(40), r.height().toInt().coerceAtLeast(40))
            if (b != null) {
                c.save()
                c.clipPath(Path().apply { addRoundRect(r, 18f * u, 18f * u, Path.Direction.CW) })
                c.drawBitmap(b, null, r, Paint(Paint.FILTER_BITMAP_FLAG))
                c.restore()
                b.recycle()
            }
            if (cfg.tileId == "polaroid") {
                c.drawText("Polaroid", pad, h - pad + 4f * u, textPaint(pal.fg, 18f * u, bold = true))
            }
        } else {
            c.drawText("PHOTO FRAME", pad, pad + 18f * u, textPaint(pal.subFg, 14f * u, bold = true))
            c.drawText("Tap to pick photo", pad, h / 2f, fitTextPaint("Tap to pick photo", w - pad * 2, pal.fg, 22f * u, 14f * u, bold = true))
        }
    }

    private fun daysUntil(dateIso: String): Long {
        return try {
            val target = SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(dateIso) ?: return 0L
            max(0L, (target.time - System.currentTimeMillis()) / 86_400_000L)
        } catch (_: Throwable) { 0L }
    }

    private fun fmtMmSs(totalSec: Int): String {
        val m = (totalSec / 60).toString().padStart(2, '0')
        val s = (totalSec % 60).toString().padStart(2, '0')
        return "$m:$s"
    }

    private fun drawSmartRealMetricTile(
        c: Canvas, w: Int, h: Int, u: Float, cfg: PlacedWidgetConfig, pal: Palette,
        now: Calendar, snap: Map<String, Any?>, uData: JSONObject
    ) {
        val steps = snap["steps"] as? Int ?: 0
        val stepGoal = max(1000, uData.optInt("stepGoal", 10000))
        val battery = snap["battery"] as? Int ?: 0
        val charging = snap["isCharging"] as? Boolean ?: false
        val vol = snap["mediaVol"] as? Int ?: 0
        val storagePct = snap["storagePct"] as? Int ?: 0
        val storageLabel = snap["storageLabel"] as? String ?: "--"
        val hasW = snap["hasWeather"] as? Boolean ?: false
        val water = uData.optDouble("waterLiters", 1.2)
        val waterGoal = uData.optDouble("waterGoalLiters", 2.5)

        val (topTag, mainVal, subText, footerTitle) = when (cfg.tileId) {
            "step_counter" -> {
                val pct = ((steps.toFloat() / stepGoal) * 100f).roundToInt().coerceIn(0, 100)
                val sub = if (snap["hasStepPermission"] == true) "$pct% of ${stepGoal / 1000}k goal" else "Allow steps in app"
                Quad("STEPS · LIVE", String.format(Locale.US, "%,d", steps), sub, "Step Counter")
            }
            "hydration" ->
                Quad("GOAL ${String.format(Locale.US, "%.1f", waterGoal)}L", "${String.format(Locale.US, "%.1f", water)}L", "Tap + / − to log", "Hydration")
            "pomodoro" -> {
                val sec = TilecraftStore.currentPomodoroSec(uData)
                Quad(if (uData.optBoolean("pomoRunning")) "RUNNING" else "POMODORO", fmtMmSs(sec), "Tap ▶ / ↺", "Deep Focus")
            }
            "chronograph" -> {
                val sec = TilecraftStore.currentChronoSec(uData)
                Quad(if (uData.optBoolean("chronoRunning")) "RUNNING" else "STOPWATCH", fmtMmSs(sec), "Tap ▶ / ↺", "Chronograph")
            }
            "quick_break" -> {
                val sec = TilecraftStore.currentBreakSec(uData)
                Quad("QUICK BREAK", fmtMmSs(sec), "Tap ▶ / ↺", "Reset Timer")
            }
            "dual_timers" -> {
                val rem = if (uData.optBoolean("dual1Running") && uData.optLong("dual1EndMs", 0L) > 0L)
                    max(0L, (uData.optLong("dual1EndMs") - System.currentTimeMillis()) / 1000L).toInt()
                else uData.optInt("dual1RemainSec", 225)
                Quad("DUAL TIMERS", "${uData.optString("dual1Label", "Brew")} ${fmtMmSs(rem)}", "${uData.optString("dual2Label", "Stretch")} ${fmtMmSs(uData.optInt("dual2RemainSec", 600))}", "Kitchen & Lab")
            }
            "tokyo_trip" -> {
                val d = daysUntil(uData.optString("countdownDate", "2027-01-14"))
                Quad("COUNTDOWN", "$d days", uData.optString("countdownDate", "2027-01-14"), uData.optString("countdownTitle", "Tokyo Trip"))
            }
            "mayas_bday" -> {
                val d = daysUntil(uData.optString("bdayDate", "2026-12-28"))
                Quad("BIRTHDAY", "$d days", uData.optString("bdayDate", "2026-12-28"), uData.optString("bdayTitle", "Maya's Bday"))
            }
            "morning_alarm" ->
                Quad("NEXT ALARM", uData.optString("alarmTime", "06:30"), "Tap ⏰ to set", "Morning Alarm")
            "sleep_cue" ->
                Quad("WIND DOWN", uData.optString("sleepCueTime", "22:45"), "Target bedtime", "Sleep Cue")
            "sf_london_overlap" -> {
                val sf = SimpleDateFormat("HH:mm", Locale.US).apply { timeZone = TimeZone.getTimeZone("America/Los_Angeles") }.format(Date())
                val lon = SimpleDateFormat("HH:mm", Locale.US).apply { timeZone = TimeZone.getTimeZone("Europe/London") }.format(Date())
                Quad("SF · LONDON", "$sf · $lon", "Live timezone sync", "Team Overlap")
            }
            "year_progress" -> {
                val doy = now.get(Calendar.DAY_OF_YEAR); val maxD = now.getActualMaximum(Calendar.DAY_OF_YEAR)
                Quad("${now.get(Calendar.YEAR)}", "$doy/$maxD", "${(doy * 100 / maxD)}% elapsed", "Year Progress")
            }
            "week_tracker" ->
                Quad("ISO WEEK", "W${now.get(Calendar.WEEK_OF_YEAR).toString().padStart(2, '0')}", "${now.get(Calendar.YEAR)} calendar", "Week Tracker")
            "zulu_clock" -> {
                val utc = SimpleDateFormat("HH:mm", Locale.US).apply { timeZone = TimeZone.getTimeZone("UTC") }.format(Date())
                Quad("UTC · LIVE", utc, "Zulu Aviation", "Zulu Clock")
            }
            "quarter_to_ten" ->
                Quad("WORD CLOCK", timeInWords(now), SimpleDateFormat("HH:mm", Locale.US).format(now.time), "Word Clock")
            "device_power", "earbuds_battery" ->
                Quad("BATTERY", "$battery%", if (charging) "Charging now" else "Phone battery live", "Device Power")
            "media_vol" ->
                Quad("SYSTEM AUDIO", "$vol%", "Tap − / + volume", "Media Vol")
            "cloud_drive" ->
                Quad("STORAGE", "$storagePct%", storageLabel, "Device Storage")
            "sticky_note" -> {
                val note = uData.optString("stickyNote", "Tap to edit note")
                Quad("STICKY NOTE", note.take(18), note.drop(18).take(26), "Sticky Note")
            }
            "deep_work" -> {
                val m = uData.optInt("deepWorkMin", 90)
                Quad("FOCUS LOG", "${m / 60}h ${m % 60}m", "Logged today", "Deep Work")
            }
            "wednesday_date" ->
                Quad(SimpleDateFormat("MMM", Locale.US).format(now.time).uppercase(Locale.US), "${now.get(Calendar.DAY_OF_MONTH)}", SimpleDateFormat("EEEE", Locale.US).format(now.time), "Calendar")
            "screen_time_budget", "next_meeting" ->
                Quad("NEXT UP", uData.optString("nextMeetingTime", "14:00"), uData.optString("nextMeetingTitle", "Team Sync"), "Agenda")
            "book_progress" -> {
                val pg = uData.optInt("bookPage", 120); val tot = max(1, uData.optInt("bookTotalPages", 320))
                Quad(uData.optString("bookTitle", "Reading").uppercase(Locale.US), "${(pg * 100 / tot)}%", "Page $pg / $tot", "Book Progress")
            }
            "unread_mail" ->
                Quad("INBOX", uData.optInt("unreadCount", 0).toString().padStart(2, '0'), "Unread items", "Mail Tracker")
            "daily_quote" ->
                Quad("DAILY QUOTE", "\"${uData.optString("quoteText", "").take(38)}\"", "— ${uData.optString("quoteAuthor", "")}", "Quote")
            "new_thought" -> {
                val arr = uData.optJSONArray("thoughts") ?: JSONArray()
                val latest = if (arr.length() > 0) arr.optString(0) else "Tap to capture"
                Quad("THOUGHTS (${arr.length()})", latest.take(18), "Tap to add thought", "Quick Thought")
            }
            "focus_score" -> {
                val tArr = uData.optJSONArray("tasks") ?: JSONArray()
                var done = 0
                for (i in 0 until tArr.length()) if (tArr.optJSONObject(i)?.optBoolean("done") == true) done++
                val score = (45 + done * 15 + uData.optInt("sprintsToday", 2) * 5).coerceIn(10, 100)
                Quad("FLOW INDEX", "$score", "From tasks & sprints", "Focus Score")
            }
            "code_commit_pulse" ->
                Quad("DEV PULSE", "${uData.optInt("commitsThisWeek", 12)}", "Commits this week", "Code Commits")
            "saved_links" -> {
                val arr = uData.optJSONArray("savedLinks") ?: JSONArray()
                Quad("BOOKMARKS", "${arr.length()}", "Saved links", "Saved Links")
            }
            "sprints_today" ->
                Quad("SPRINTS", uData.optInt("sprintsToday", 2).toString().padStart(2, '0'), "Completed today", "Sprints Today")
            "weekly_spend" -> {
                val sp = uData.optDouble("weeklySpend", 85.0).roundToInt()
                val bud = uData.optDouble("weeklyBudget", 250.0).roundToInt()
                Quad("WEEKLY BUDGET", "\$$sp", "of \$$bud budget", "Weekly Spend")
            }
            "quick_workflow_dock" ->
                Quad("WORKFLOW", "Tap to Launch", "Tasks · Timer · Note", "Quick Dock")
            "resting_pulse" ->
                Quad("HEART RATE", "${uData.optInt("restingPulse", 64)} bpm", "Resting pulse log", "Resting Pulse")
            "breathwork" ->
                Quad("4-7-8 CALM", "${uData.optInt("breathMin", 5)} min", "Logged today", "Breathwork")
            "weekly_run_log" ->
                Quad("RUNNING", "${String.format(Locale.US, "%.1f", uData.optDouble("weeklyRunKm", 12.4))} km", "Weekly distance", "Weekly Run Log")
            "stand_hours" ->
                Quad("ACTIVITY", "${uData.optInt("standHours", 6)}/12", "Active stand hours", "Stand Hours")
            "macro_pulse" ->
                Quad("PROTEIN", "${uData.optInt("proteinGrams", 75)}g", "Goal ${uData.optInt("proteinGoal", 130)}g", "Macro Pulse")
            "peak_training" -> {
                val score = (60 + (steps / 300) + (uData.optDouble("sleepHours", 7.5) * 3).toInt()).coerceIn(50, 99)
                Quad("READINESS", "$score", "Steps & sleep index", "Peak Training")
            }
            "active_kcal" ->
                Quad("ENERGY", "${(steps * 0.045f).roundToInt()}", "From $steps steps", "Active Kcal")
            "caffeine" ->
                Quad("CAFFEINE", "${uData.optInt("caffeineMg", 60)} mg", "Tap + / − to log", "Caffeine")
            "morning_cycling" ->
                Quad("CYCLING", "${String.format(Locale.US, "%.1f", uData.optDouble("cyclingKm", 10.5))} km", "Avg ${uData.optDouble("cyclingSpeed", 22.0)} km/h", "Cycling Log")
            "blood_oxygen" ->
                Quad("SPO2 LOG", "${uData.optInt("spo2", 99)}%", "Blood oxygen", "Blood Oxygen")
            "mobility_flow" ->
                Quad("STRETCH", "${uData.optInt("mobilityStreak", 7)} days", "Mobility streak", "Mobility Flow")
            "vitamins" ->
                Quad("DAILY SUPPS", "${uData.optInt("vitaminsTaken", 1)}/${uData.optInt("vitaminsTotal", 2)}", "Tap ✓ to log", "Vitamins")
            "vo2_max" ->
                Quad("CARDIO", "${uData.optInt("vo2Max", 46)}", "VO2 Max score", "VO2 Max")
            "fasting_window" -> {
                val mins = TilecraftStore.currentFastingElapsedMin(uData)
                val goal = uData.optInt("fastingGoalHours", 16)
                val label = if (uData.optBoolean("fastingRunning")) "${mins / 60}h ${mins % 60}m" else "Ready"
                Quad("FASTING $goal:8", label, "Goal ${goal}h window", "Fasting Window")
            }
            "tempo_pace" ->
                Quad("5K PACE", "${uData.optString("tempoPace", "4:45")} /km", "Best tempo split", "5K Tempo Pace")
            "air_quality" -> {
                val aqi = snap["aqi"] as? Int ?: 0
                val rating = if (aqi <= 50) "Good" else if (aqi <= 100) "Moderate" else "Unhealthy"
                Quad("AQI · LIVE", if (hasW && aqi > 0) "$aqi" else "--", rating, "Air Quality")
            }
            "uv_index" -> {
                val uv = snap["uv"] as? Int ?: 0
                Quad("UV INDEX", if (hasW) "$uv" else "--", if (uv <= 2) "Low" else if (uv <= 5) "Moderate" else "High", "UV Index")
            }
            "wind_compass" ->
                Quad("WIND", if (hasW) "${snap["windKmh"]}" else "--", "${snap["windDir"]} km/h", "Wind Compass")
            "dew_point" ->
                Quad("HUMIDITY", if (hasW) "${snap["humidity"]}%" else "--%", "Dew ${snap["dewC"]}°C", "Dew Point")
            "barometer" ->
                Quad("PRESSURE", if (hasW) "${snap["pressure"]}" else "--", "hPa · Local", "Barometer")
            "golden_hour" ->
                Quad("SUNSET", "${snap["sunset"]}", "Sunrise ${snap["sunrise"]}", "Golden Hour")
            "visibility" ->
                Quad("VISIBILITY", if (hasW) "${snap["visKm"]} km" else "--", "${snap["city"]}", "Visibility")
            "feels_like" ->
                Quad("FEELS LIKE", if (hasW) "${snap["feelsC"]}°" else "--°", "${snap["condition"]}", "Feels Like")
            "cloud_cover" ->
                Quad("SKY COVER", if (hasW) "${snap["cloud"]}%" else "--%", "${snap["condition"]}", "Cloud Cover")
            "storm_radar" ->
                Quad("RADAR", if (hasW) "${snap["condition"]}" else "--", "${snap["city"]}", "Storm Radar")
            "frost_risk" -> {
                val low = snap["lowC"] as? Int ?: 15
                Quad("OVERNIGHT", if (low <= 2) "High" else "0%", "Low ${low}°C", "Frost Risk")
            }
            "dry_bike_ride" -> {
                val wind = snap["windKmh"] as? Int ?: 0
                Quad("COMMUTE", if (hasW) "${snap["tempC"]}°" else "--", "Wind $wind km/h ${snap["windDir"]}", "Bike Commute")
            }
            "stargazing_tonight" -> {
                val cloud = snap["cloud"] as? Int ?: 0
                Quad("NIGHT SKY", if (cloud < 30) "Clear" else "Cloudy", "Cloud $cloud% · Vis ${snap["visKm"]}km", "Stargazing")
            }
            "lunar_phase" -> {
                val dayInCycle = ((System.currentTimeMillis() / 86_400_000L) % 29.53)
                val illum = ((1.0 - cos(dayInCycle / 29.53 * 2 * Math.PI)) * 50.0).roundToInt()
                Quad("LUNAR PHASE", "$illum%", if (dayInCycle < 14.7) "Waxing Moon" else "Waning Moon", "Moon Phase")
            }
            "ocean_swell" ->
                Quad("COASTAL", "${snap["windKmh"]} km/h", "${snap["windDir"]} · ${snap["pressure"]} hPa", "Ocean & Wind")
            "pollen_index" -> {
                val aqi = snap["aqi"] as? Int ?: 20
                Quad("OUTDOOR AIR", if (aqi < 50) "Low" else "Moderate", "AQI $aqi · Hum ${snap["humidity"]}%", "Pollen & Air")
            }
            "fm_tuner" ->
                Quad("FM TUNER", "${uData.optDouble("fmFreq", 98.5)}", "MHz Preset", "FM Radio")
            "analog_roll" ->
                Quad("35MM FILM", "${uData.optInt("analogRollLeft", 24)}/${uData.optInt("analogRollTotal", 36)}", "Tap 📷 to shoot", "Analog Roll")
            "voice_memo" ->
                Quad("AUDIO NOTE", "${uData.optInt("voiceMemosCount", 0)} saved", "Tap to record note", "Voice Memo")
            "id_track", "curated_drops", "up_next", "studio_moodboard" -> {
                val pretty = cfg.tileId.split("_").joinToString(" ") { it.replaceFirstChar { ch -> ch.uppercaseChar() } }
                Quad("MEDIA LIVE", (snap["mediaTitle"] as? String ?: "Ready").take(14), snap["mediaArtist"] as? String ?: "Tap to edit", pretty)
            }
            else -> {
                val pretty = cfg.tileId.split("_").joinToString(" ") { it.replaceFirstChar { ch -> ch.uppercaseChar() } }
                Quad("LIVE TILE", "${snap["tempC"]}°", "${snap["city"]}", pretty)
            }
        }

        val pad = 24f * u
        val availW = w - pad * 2
        c.drawText(topTag, pad, pad + 16f * u, fitTextPaint(topTag, availW, pal.subFg, 14.5f * u, 10f * u, bold = true))
        c.drawText(mainVal, pad, h * 0.54f, fitTextPaint(mainVal, availW, pal.fg, 54f * u, 20f * u, bold = true, mono = mainVal.length <= 9))
        if (subText.isNotEmpty()) {
            c.drawText(subText, pad, h * 0.54f + 24f * u, fitTextPaint(subText, availW, pal.subFg, 15f * u, 10.5f * u))
        }
        c.drawText(footerTitle, pad, h - pad, fitTextPaint(footerTitle, availW * 0.65f, pal.fg, 19f * u, 12f * u, bold = true))
    }

    private fun timeInWords(now: Calendar): String {
        val hours = arrayOf("Twelve", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven")
        val h = now.get(Calendar.HOUR) % 12; val nextH = (h + 1) % 12; val m = now.get(Calendar.MINUTE)
        return when {
            m < 8 -> "${hours[h]} O'Clock"
            m < 23 -> "Quarter Past ${hours[h]}"
            m < 38 -> "Half Past ${hours[h]}"
            m < 53 -> "Quarter to ${hours[nextH]}"
            else -> "Nearly ${hours[nextH]}"
        }
    }

    private data class Quad(val a: String, val b: String, val c: String, val d: String)
}
