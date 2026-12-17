package com.tilecraft.tilecraft

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.Location
import android.location.LocationManager
import android.media.AudioManager
import android.os.BatteryManager
import android.os.Build
import android.os.Environment
import android.os.StatFs
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.concurrent.Executors
import kotlin.math.max
import kotlin.math.roundToInt

data class PlacedWidgetConfig(
    val appWidgetId: Int,
    val instanceId: String,
    val tileId: String,
    val size: String,
    val theme: String,
    val photoPath: String?,
    val showLiveSeconds: Boolean,
    val use24HourClock: Boolean
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("appWidgetId", appWidgetId)
        put("instanceId", instanceId)
        put("tileId", tileId)
        put("size", size)
        put("theme", theme)
        put("photoPath", photoPath ?: "")
        put("showLiveSeconds", showLiveSeconds)
        put("use24HourClock", use24HourClock)
    }

    fun toMap(): Map<String, Any?> = mapOf(
        "appWidgetId" to appWidgetId,
        "instanceId" to instanceId,
        "tileId" to tileId,
        "size" to size,
        "theme" to theme,
        "photoPath" to (photoPath?.takeIf { it.isNotEmpty() }),
        "showLiveSeconds" to showLiveSeconds,
        "use24HourClock" to use24HourClock
    )

    companion object {
        fun fromJson(obj: JSONObject, fallbackWidgetId: Int = -1): PlacedWidgetConfig {
            return PlacedWidgetConfig(
                appWidgetId = obj.optInt("appWidgetId", fallbackWidgetId),
                instanceId = obj.optString("instanceId", "widget_$fallbackWidgetId"),
                tileId = obj.optString("tileId", "minimal_flip_clock"),
                size = obj.optString("size", "medium4x2"),
                theme = obj.optString("theme", "slate"),
                photoPath = obj.optString("photoPath", "").takeIf { it.isNotEmpty() },
                showLiveSeconds = obj.optBoolean("showLiveSeconds", true),
                use24HourClock = obj.optBoolean("use24HourClock", false)
            )
        }
    }
}

object TilecraftStore {
    private const val PREFS_NAME = "tilecraft_native_store"
    private const val KEY_USER_DATA_JSON = "tilecraft_user_data_json_v1"
    private val netExecutor = Executors.newSingleThreadExecutor()
    @Volatile
    private var weatherFetching = false

    fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    // ---- Placed Widget Configs (Independent per appWidgetId) ----
    fun saveWidgetConfig(context: Context, cfg: PlacedWidgetConfig) {
        prefs(context).edit()
            .putString("cfg_${cfg.appWidgetId}", cfg.toJson().toString())
            .putInt("inst_${cfg.instanceId}", cfg.appWidgetId)
            .apply()
    }

    fun getWidgetConfig(context: Context, appWidgetId: Int): PlacedWidgetConfig? {
        val raw = prefs(context).getString("cfg_$appWidgetId", null) ?: return null
        return try {
            PlacedWidgetConfig.fromJson(JSONObject(raw), appWidgetId)
        } catch (_: Throwable) {
            null
        }
    }

    fun deleteWidgetConfig(context: Context, appWidgetId: Int) {
        val existing = getWidgetConfig(context, appWidgetId)
        val ed = prefs(context).edit().remove("cfg_$appWidgetId")
        if (existing != null) ed.remove("inst_${existing.instanceId}")
        ed.apply()
    }

    fun getAllPlacedConfigs(context: Context): List<PlacedWidgetConfig> {
        val all = prefs(context).all
        val out = mutableListOf<PlacedWidgetConfig>()
        for ((k, v) in all) {
            if (k.startsWith("cfg_") && v is String) {
                try {
                    val id = k.removePrefix("cfg_").toInt()
                    out.add(PlacedWidgetConfig.fromJson(JSONObject(v), id))
                } catch (_: Throwable) {}
            }
        }
        return out
    }

    fun savePendingPin(context: Context, cfg: PlacedWidgetConfig) {
        prefs(context).edit()
            .putString("pending_pin_cfg", cfg.toJson().toString())
            .putString("last_cfg_${cfg.size}", cfg.toJson().toString())
            .apply()
    }

    fun consumePendingPin(context: Context, assignedWidgetId: Int): PlacedWidgetConfig? {
        val p = prefs(context)
        val raw = p.getString("pending_pin_cfg", null) ?: return null
        return try {
            val base = PlacedWidgetConfig.fromJson(JSONObject(raw), assignedWidgetId)
            val bound = base.copy(appWidgetId = assignedWidgetId)
            saveWidgetConfig(context, bound)
            p.edit().remove("pending_pin_cfg").apply()
            bound
        } catch (_: Throwable) {
            null
        }
    }

    fun getLastConfigForSize(context: Context, size: String, appWidgetId: Int): PlacedWidgetConfig {
        val raw = prefs(context).getString("last_cfg_$size", null)
        if (raw != null) {
            try {
                return PlacedWidgetConfig.fromJson(JSONObject(raw), appWidgetId)
                    .copy(appWidgetId = appWidgetId, instanceId = "placed_$appWidgetId")
            } catch (_: Throwable) {}
        }
        val defaultTile = when (size) {
            "small2x2" -> "step_counter"
            "large4x4" -> "global_studio_board"
            else -> "minimal_flip_clock"
        }
        return PlacedWidgetConfig(
            appWidgetId = appWidgetId,
            instanceId = "placed_$appWidgetId",
            tileId = defaultTile,
            size = size,
            theme = "slate",
            photoPath = null,
            showLiveSeconds = true,
            use24HourClock = false
        )
    }

    // ---- Unified Bidirectional User Data JSON for ALL 100 Widgets ----
    fun getUserDataJson(context: Context): JSONObject {
        val raw = prefs(context).getString(KEY_USER_DATA_JSON, null)
        if (raw != null) {
            try { return JSONObject(raw) } catch (_: Throwable) {}
        }
        return defaultUserData()
    }

    fun saveUserDataJson(context: Context, jsonStr: String) {
        prefs(context).edit().putString(KEY_USER_DATA_JSON, jsonStr).apply()
    }

    fun mutateUserData(context: Context, block: (JSONObject) -> Unit): JSONObject {
        val obj = getUserDataJson(context)
        block(obj)
        saveUserDataJson(context, obj.toString())
        return obj
    }

    private fun defaultUserData(): JSONObject = JSONObject().apply {
        // Timers (epoch-based so they run accurately even when app is closed)
        put("pomoDurationSec", 25 * 60)
        put("pomoRemainingSec", 25 * 60)
        put("pomoRunning", false)
        put("pomoEndMs", 0L)

        put("chronoAccumSec", 0)
        put("chronoRunning", false)
        put("chronoStartMs", 0L)

        put("breakDurationSec", 15 * 60)
        put("breakRemainingSec", 15 * 60)
        put("breakRunning", false)
        put("breakEndMs", 0L)

        put("dual1Label", "Brew")
        put("dual1RemainSec", 225)
        put("dual1Running", false)
        put("dual1EndMs", 0L)
        put("dual2Label", "Stretch")
        put("dual2RemainSec", 600)

        // Clocks / Countdowns / Alarms
        put("countdownTitle", "Tokyo Trip")
        put("countdownDate", "2027-01-14")
        put("bdayTitle", "Maya's Bday")
        put("bdayDate", "2026-12-28")
        put("alarmTime", "06:30")
        put("sleepCueTime", "22:45")
        put("customCity", "")

        // Focus & Tasks
        put("habitName", "Morning Run")
        put("habitDays", JSONArray("[true,true,true,true,true,false,false]"))
        put("tasks", JSONArray("""[
            {"title":"Review daily goals","time":"09:30","done":false},
            {"title":"Deep focus block","time":"11:00","done":false},
            {"title":"Evening walk","time":"18:30","done":false}
        ]"""))
        put("stickyNote", "Tap to edit your note")
        put("deepWorkMin", 90)
        put("bookTitle", "Atomic Habits")
        put("bookPage", 120)
        put("bookTotalPages", 320)
        put("unreadCount", 0)
        put("quoteText", "Simplicity is about subtracting the obvious and adding the meaningful.")
        put("quoteAuthor", "John Maeda")
        put("thoughts", JSONArray("""["Capture quick ideas anytime"]"""))
        put("commitsThisWeek", 12)
        put("savedLinks", JSONArray("""[{"title":"Flutter Docs","url":"https://flutter.dev"}]"""))
        put("nextMeetingTitle", "Team Sync")
        put("nextMeetingTime", "14:00")
        put("kanbanTodo", 3)
        put("kanbanDoing", 1)
        put("kanbanDone", 5)
        put("sprintsToday", 2)
        put("weeklySpend", 85.0)
        put("weeklyBudget", 250.0)

        // Health & Activity
        put("waterLiters", 1.2)
        put("waterGoalLiters", 2.5)
        put("stepGoal", 10000)
        put("sleepHours", 7.5)
        put("sleepDeepHours", 1.8)
        put("sleepRemHours", 2.0)
        put("restingPulse", 64)
        put("breathMin", 5)
        put("weeklyRunKm", 12.4)
        put("standHours", 6)
        put("proteinGrams", 75)
        put("proteinGoal", 130)
        put("caffeineMg", 60)
        put("cyclingKm", 10.5)
        put("cyclingSpeed", 22.0)
        put("spo2", 99)
        put("mobilityStreak", 7)
        put("pushMin", 45)
        put("pullMin", 45)
        put("legsMin", 40)
        put("vitaminsTaken", 1)
        put("vitaminsTotal", 2)
        put("vo2Max", 46)
        put("fastingRunning", false)
        put("fastingStartMs", 0L)
        put("fastingGoalHours", 16)
        put("tempoPace", "4:45")

        // Media & Photos
        put("fmFreq", 98.5)
        put("analogRollLeft", 24)
        put("analogRollTotal", 36)
        put("voiceMemosCount", 0)
        put("bookChapter", "Chapter 08")
        put("bookRemMin", 24)
        put("photoPaths", JSONArray())
    }

    // ---- Computed Live Timer Helpers ----
    fun currentPomodoroSec(u: JSONObject): Int {
        val running = u.optBoolean("pomoRunning", false)
        val endMs = u.optLong("pomoEndMs", 0L)
        return if (running && endMs > 0L) {
            max(0L, (endMs - System.currentTimeMillis()) / 1000L).toInt()
        } else {
            u.optInt("pomoRemainingSec", 25 * 60)
        }
    }

    fun currentChronoSec(u: JSONObject): Int {
        val accum = u.optInt("chronoAccumSec", 0)
        val running = u.optBoolean("chronoRunning", false)
        val startMs = u.optLong("chronoStartMs", 0L)
        return if (running && startMs > 0L) {
            accum + max(0L, (System.currentTimeMillis() - startMs) / 1000L).toInt()
        } else accum
    }

    fun currentBreakSec(u: JSONObject): Int {
        val running = u.optBoolean("breakRunning", false)
        val endMs = u.optLong("breakEndMs", 0L)
        return if (running && endMs > 0L) {
            max(0L, (endMs - System.currentTimeMillis()) / 1000L).toInt()
        } else {
            u.optInt("breakRemainingSec", 15 * 60)
        }
    }

    fun currentFastingElapsedMin(u: JSONObject): Int {
        val running = u.optBoolean("fastingRunning", false)
        val startMs = u.optLong("fastingStartMs", 0L)
        return if (running && startMs > 0L) {
            max(0L, (System.currentTimeMillis() - startMs) / 60_000L).toInt()
        } else 0
    }

    // ---- Real Hardware Step Counter ----
    fun hasStepPermission(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.ACTIVITY_RECOGNITION
        ) == PackageManager.PERMISSION_GRANTED
    }

    fun recordHardwareStepTotal(context: Context, totalSinceBoot: Int): Int {
        val p = prefs(context)
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val savedDay = p.getString("step_day", "")
        var baseline = p.getInt("step_baseline", -1)
        var carryOffset = p.getInt("step_carry_offset", 0)

        if (savedDay != today || baseline < 0) {
            baseline = totalSinceBoot
            carryOffset = 0
            p.edit()
                .putString("step_day", today)
                .putInt("step_baseline", baseline)
                .putInt("step_carry_offset", 0)
                .putInt("step_today", 0)
                .apply()
            return 0
        }

        if (totalSinceBoot < baseline) {
            val prevToday = p.getInt("step_today", 0)
            carryOffset = prevToday
            baseline = totalSinceBoot
            p.edit()
                .putInt("step_carry_offset", carryOffset)
                .putInt("step_baseline", baseline)
                .apply()
        }

        val todaySteps = max(0, carryOffset + (totalSinceBoot - baseline))
        p.edit().putInt("step_today", todaySteps).apply()
        return todaySteps
    }

    fun getTodaySteps(context: Context): Int {
        val p = prefs(context)
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        if (p.getString("step_day", "") != today) return 0
        return p.getInt("step_today", 0)
    }

    fun pollStepSensorOnce(context: Context, onRead: ((Int) -> Unit)? = null) {
        if (!hasStepPermission(context)) {
            onRead?.invoke(getTodaySteps(context))
            return
        }
        val sm = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager ?: return
        val sensor = sm.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) ?: run {
            onRead?.invoke(getTodaySteps(context))
            return
        }
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent?) {
                sm.unregisterListener(this)
                val total = event?.values?.firstOrNull()?.toInt() ?: return
                val today = recordHardwareStepTotal(context, total)
                onRead?.invoke(today)
            }
            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }
        try {
            sm.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_NORMAL)
        } catch (_: Throwable) {}
    }

    // ---- Real Device Telemetry ----
    fun getBatteryLevel(context: Context): Int {
        return try {
            val bm = context.getSystemService(Context.BATTERY_SERVICE) as? BatteryManager
            val pct = bm?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY) ?: -1
            if (pct in 1..100) pct else {
                val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                val level = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
                val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
                if (level >= 0 && scale > 0) (level * 100 / scale) else 0
            }
        } catch (_: Throwable) { 0 }
    }

    fun isBatteryCharging(context: Context): Boolean {
        return try {
            val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            val status = intent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
            status == BatteryManager.BATTERY_STATUS_CHARGING || status == BatteryManager.BATTERY_STATUS_FULL
        } catch (_: Throwable) { false }
    }

    fun getMediaVolumePercent(context: Context): Int {
        return try {
            val am = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return 0
            val cur = am.getStreamVolume(AudioManager.STREAM_MUSIC)
            val maxVol = am.getStreamMaxVolume(AudioManager.STREAM_MUSIC).coerceAtLeast(1)
            ((cur.toFloat() / maxVol.toFloat()) * 100f).roundToInt().coerceIn(0, 100)
        } catch (_: Throwable) { 0 }
    }

    fun isAudioActive(context: Context): Boolean {
        return try {
            val am = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager
            am?.isMusicActive == true
        } catch (_: Throwable) { false }
    }

    fun getStorageUsedInfo(): Pair<Int, String> {
        return try {
            val stat = StatFs(Environment.getDataDirectory().path)
            val total = stat.totalBytes.coerceAtLeast(1L)
            val avail = stat.availableBytes
            val used = (total - avail).coerceAtLeast(0L)
            val pct = ((used.toDouble() / total.toDouble()) * 100.0).roundToInt().coerceIn(0, 100)
            val usedGb = (used.toDouble() / 1_073_741_824.0).roundToInt()
            val totalGb = (total.toDouble() / 1_073_741_824.0).roundToInt()
            pct to "$usedGb / $totalGb GB"
        } catch (_: Throwable) { 0 to "--" }
    }

    // ---- Real Weather, AQI & Saved Cities (Open-Meteo, no API key required) ----
    fun refreshRealWeatherAsync(
        context: Context,
        force: Boolean = false,
        onComplete: (() -> Unit)? = null
    ) {
        val p = prefs(context)
        val last = p.getLong("w_updated_at", 0L)
        if (!force && (System.currentTimeMillis() - last) < 15 * 60 * 1000L && p.contains("w_temp_c")) {
            onComplete?.invoke()
            return
        }
        if (weatherFetching) return
        weatherFetching = true

        val appCtx = context.applicationContext
        netExecutor.execute {
            try {
                val (lat, lon, city) = resolveLocation(appCtx)
                val weatherUrl =
                    "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon" +
                        "&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,cloud_cover,surface_pressure,wind_speed_10m,wind_direction_10m" +
                        "&hourly=temperature_2m,weather_code,precipitation_probability,visibility,uv_index" +
                        "&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max" +
                        "&timezone=auto"
                val wRaw = httpGet(weatherUrl)
                if (wRaw != null) {
                    val wJson = JSONObject(wRaw)
                    val cur = wJson.optJSONObject("current")
                    val daily = wJson.optJSONObject("daily")
                    val hourly = wJson.optJSONObject("hourly")

                    val tempC = cur?.optDouble("temperature_2m", 0.0) ?: 0.0
                    val feelsC = cur?.optDouble("apparent_temperature", tempC) ?: tempC
                    val humidity = cur?.optInt("relative_humidity_2m", 0) ?: 0
                    val code = cur?.optInt("weather_code", 0) ?: 0
                    val cloud = cur?.optInt("cloud_cover", 0) ?: 0
                    val pressure = cur?.optDouble("surface_pressure", 1013.0)?.roundToInt() ?: 1013
                    val windKmh = cur?.optDouble("wind_speed_10m", 0.0)?.roundToInt() ?: 0
                    val windDeg = cur?.optInt("wind_direction_10m", 0) ?: 0
                    val dewC = (tempC - ((100.0 - humidity) / 5.0)).roundToInt()

                    val highC = daily?.optJSONArray("temperature_2m_max")?.optDouble(0, tempC)?.roundToInt() ?: tempC.roundToInt()
                    val lowC = daily?.optJSONArray("temperature_2m_min")?.optDouble(0, tempC)?.roundToInt() ?: tempC.roundToInt()
                    val sunrise = (daily?.optJSONArray("sunrise")?.optString(0, "") ?: "").substringAfter("T", "06:45").take(5)
                    val sunset = (daily?.optJSONArray("sunset")?.optString(0, "") ?: "").substringAfter("T", "18:10").take(5)
                    val uvMax = daily?.optJSONArray("uv_index_max")?.optDouble(0, 0.0)?.roundToInt() ?: 0

                    val hourIdx = Calendar.getInstance().get(Calendar.HOUR_OF_DAY).coerceIn(0, 23)
                    val visMeters = hourly?.optJSONArray("visibility")?.optDouble(hourIdx, 10000.0) ?: 10000.0
                    val visKm = (visMeters / 1000.0).roundToInt().coerceAtLeast(1)

                    val nextHours = JSONArray()
                    val hTimes = hourly?.optJSONArray("time")
                    val hTemps = hourly?.optJSONArray("temperature_2m")
                    val hCodes = hourly?.optJSONArray("weather_code")
                    val hRain = hourly?.optJSONArray("precipitation_probability")
                    if (hTimes != null && hTemps != null) {
                        for (offset in 0 until 6) {
                            val idx = hourIdx + offset
                            if (idx < hTimes.length()) {
                                val tStr = hTimes.optString(idx, "").substringAfter("T", "12:00").take(2)
                                nextHours.put(JSONObject().apply {
                                    put("label", "${tStr}h")
                                    put("temp", hTemps.optDouble(idx, tempC).roundToInt())
                                    put("code", hCodes?.optInt(idx, code) ?: code)
                                    put("rain", hRain?.optInt(idx, 0) ?: 0)
                                })
                            }
                        }
                    }

                    val daysArr = JSONArray()
                    val dDates = daily?.optJSONArray("time")
                    val dMax = daily?.optJSONArray("temperature_2m_max")
                    val dMin = daily?.optJSONArray("temperature_2m_min")
                    val dCodes = daily?.optJSONArray("weather_code")
                    if (dDates != null && dMax != null && dMin != null) {
                        for (i in 0 until minOf(4, dDates.length())) {
                            daysArr.put(JSONObject().apply {
                                put("date", dDates.optString(i, ""))
                                put("max", dMax.optDouble(i, tempC).roundToInt())
                                put("min", dMin.optDouble(i, tempC).roundToInt())
                                put("code", dCodes?.optInt(i, code) ?: code)
                            })
                        }
                    }

                    var aqi = 0
                    val aqRaw = httpGet("https://air-quality-api.open-meteo.com/v1/air-quality?latitude=$lat&longitude=$lon&current=us_aqi")
                    if (aqRaw != null) {
                        aqi = JSONObject(aqRaw).optJSONObject("current")?.optInt("us_aqi", 0) ?: 0
                    }

                    // Batch saved cities (Tokyo, London, New York)
                    val citiesArr = JSONArray()
                    citiesArr.put(JSONObject().apply {
                        put("name", city); put("temp", tempC.roundToInt()); put("cond", wmoCondition(code))
                    })
                    val worldRaw = httpGet("https://api.open-meteo.com/v1/forecast?latitude=35.68,51.51,40.71&longitude=139.69,-0.13,-74.01&current=temperature_2m,weather_code")
                    if (worldRaw != null) {
                        try {
                            val wList = JSONArray(worldRaw)
                            val names = arrayOf("Tokyo", "London", "New York")
                            for (i in 0 until minOf(3, wList.length())) {
                                val cObj = wList.getJSONObject(i).optJSONObject("current")
                                citiesArr.put(JSONObject().apply {
                                    put("name", names[i])
                                    put("temp", cObj?.optDouble("temperature_2m", 0.0)?.roundToInt() ?: 0)
                                    put("cond", wmoCondition(cObj?.optInt("weather_code", 0) ?: 0))
                                })
                            }
                        } catch (_: Throwable) {}
                    }

                    prefs(appCtx).edit()
                        .putString("w_city", city)
                        .putInt("w_temp_c", tempC.roundToInt())
                        .putInt("w_feels_c", feelsC.roundToInt())
                        .putString("w_condition", wmoCondition(code))
                        .putInt("w_code", code)
                        .putInt("w_high_c", highC)
                        .putInt("w_low_c", lowC)
                        .putInt("w_humidity", humidity)
                        .putInt("w_dew_c", dewC)
                        .putInt("w_wind_kmh", windKmh)
                        .putString("w_wind_dir", degToCompass(windDeg))
                        .putInt("w_pressure", pressure)
                        .putInt("w_cloud", cloud)
                        .putInt("w_uv", uvMax)
                        .putInt("w_vis_km", visKm)
                        .putInt("w_aqi", aqi)
                        .putString("w_sunrise", sunrise)
                        .putString("w_sunset", sunset)
                        .putString("w_hourly", nextHours.toString())
                        .putString("w_daily", daysArr.toString())
                        .putString("w_cities", citiesArr.toString())
                        .putLong("w_updated_at", System.currentTimeMillis())
                        .apply()

                    TilecraftWidgetUpdater.updateAllWidgets(appCtx)
                }
            } catch (_: Throwable) {
            } finally {
                weatherFetching = false
                onComplete?.invoke()
            }
        }
    }

    private fun resolveLocation(context: Context): Triple<Double, Double, String> {
        val customCity = getUserDataJson(context).optString("customCity", "").trim()
        if (customCity.isNotEmpty()) {
            try {
                val enc = java.net.URLEncoder.encode(customCity, "UTF-8")
                val gRaw = httpGet("https://geocoding-api.open-meteo.com/v1/search?name=$enc&count=1")
                if (gRaw != null) {
                    val res = JSONObject(gRaw).optJSONArray("results")?.optJSONObject(0)
                    if (res != null) {
                        return Triple(
                            res.optDouble("latitude", 22.3039),
                            res.optDouble("longitude", 70.8022),
                            res.optString("name", customCity)
                        )
                    }
                }
            } catch (_: Throwable) {}
        }

        var gpsLoc: Location? = null
        val hasFine = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val hasCoarse = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (hasFine || hasCoarse) {
            try {
                val lm = context.getSystemService(Context.LOCATION_SERVICE) as? LocationManager
                for (prov in listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER, LocationManager.PASSIVE_PROVIDER)) {
                    val loc = try { lm?.getLastKnownLocation(prov) } catch (_: Throwable) { null }
                    if (loc != null && (gpsLoc == null || loc.time > gpsLoc.time)) gpsLoc = loc
                }
            } catch (_: Throwable) {}
        }

        try {
            val geoRaw = httpGet("https://get.geojs.io/v1/ip/geo.json")
            if (geoRaw != null) {
                val g = JSONObject(geoRaw)
                val city = g.optString("city", "").ifBlank { g.optString("region", "Local") }
                val lat = gpsLoc?.latitude ?: g.optString("latitude", "22.3039").toDoubleOrNull() ?: 22.3039
                val lon = gpsLoc?.longitude ?: g.optString("longitude", "70.8022").toDoubleOrNull() ?: 70.8022
                return Triple(lat, lon, city)
            }
        } catch (_: Throwable) {}

        if (gpsLoc != null) return Triple(gpsLoc.latitude, gpsLoc.longitude, "My Location")
        return Triple(22.3039, 70.8022, "Local Sky")
    }

    private fun httpGet(urlStr: String): String? {
        var conn: HttpURLConnection? = null
        return try {
            conn = (URL(urlStr).openConnection() as HttpURLConnection).apply {
                requestMethod = "GET"
                connectTimeout = 6000
                readTimeout = 6000
                setRequestProperty("User-Agent", "TilecraftAndroid/2.4")
            }
            if (conn.responseCode in 200..299) conn.inputStream.bufferedReader().use { it.readText() } else null
        } catch (_: Throwable) { null } finally { conn?.disconnect() }
    }

    private fun wmoCondition(code: Int): String = when (code) {
        0 -> "Clear Sky"
        1, 2 -> "Partly Cloudy"
        3 -> "Overcast"
        45, 48 -> "Foggy"
        51, 53, 55 -> "Drizzle"
        61, 63, 65 -> "Rain"
        71, 73, 75 -> "Snow"
        80, 81, 82 -> "Showers"
        95, 96, 99 -> "Thunderstorm"
        else -> "Clear"
    }

    private fun degToCompass(deg: Int): String {
        val dirs = arrayOf("N", "NE", "E", "SE", "S", "SW", "W", "NW")
        return dirs[((deg + 22) % 360) / 45]
    }

    fun getLiveSnapshot(context: Context): Map<String, Any?> {
        val p = prefs(context)
        val (storagePct, storageLabel) = getStorageUsedInfo()
        val hasWeather = p.contains("w_temp_c")
        val media = TilecraftMediaHelper.readActiveMedia(context)

        return mapOf(
            "steps" to getTodaySteps(context),
            "hasStepPermission" to hasStepPermission(context),
            "battery" to getBatteryLevel(context),
            "isCharging" to isBatteryCharging(context),
            "mediaVol" to getMediaVolumePercent(context),
            "isAudioActive" to (media.isPlaying || isAudioActive(context)),
            "mediaTitle" to media.title,
            "mediaArtist" to media.artist,
            "mediaAlbum" to media.album,
            "mediaHasSession" to media.hasSession,
            "hasNotificationAccess" to TilecraftMediaHelper.hasNotificationAccess(context),
            "storagePct" to storagePct,
            "storageLabel" to storageLabel,
            "hasWeather" to hasWeather,
            "city" to (p.getString("w_city", "Local Sky") ?: "Local Sky"),
            "tempC" to p.getInt("w_temp_c", 0),
            "feelsC" to p.getInt("w_feels_c", 0),
            "condition" to (p.getString("w_condition", "Syncing...") ?: "Syncing..."),
            "highC" to p.getInt("w_high_c", 0),
            "lowC" to p.getInt("w_low_c", 0),
            "humidity" to p.getInt("w_humidity", 0),
            "dewC" to p.getInt("w_dew_c", 0),
            "windKmh" to p.getInt("w_wind_kmh", 0),
            "windDir" to (p.getString("w_wind_dir", "N") ?: "N"),
            "pressure" to p.getInt("w_pressure", 1013),
            "cloud" to p.getInt("w_cloud", 0),
            "uv" to p.getInt("w_uv", 0),
            "visKm" to p.getInt("w_vis_km", 10),
            "aqi" to p.getInt("w_aqi", 0),
            "sunrise" to (p.getString("w_sunrise", "06:45") ?: "06:45"),
            "sunset" to (p.getString("w_sunset", "18:10") ?: "18:10"),
            "hourlyJson" to (p.getString("w_hourly", "[]") ?: "[]"),
            "dailyJson" to (p.getString("w_daily", "[]") ?: "[]"),
            "citiesJson" to (p.getString("w_cities", "[]") ?: "[]"),
            "userDataJson" to getUserDataJson(context).toString()
        )
    }
}
