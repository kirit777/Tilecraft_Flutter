package com.tilecraft.tilecraft

import android.Manifest
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.AlarmClock
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(), SensorEventListener {

    companion object {
        private const val CHANNEL = "com.tilecraft/native"
        private const val REQ_PERMISSIONS = 4021
        @Volatile
        private var activeChannel: MethodChannel? = null

        fun notifyWidgetPinned(cfg: PlacedWidgetConfig) {
            Handler(Looper.getMainLooper()).post {
                activeChannel?.invokeMethod("onWidgetPinned", cfg.toMap())
            }
        }

        fun notifyLiveDataChanged(context: Context) {
            val snap = TilecraftStore.getLiveSnapshot(context.applicationContext)
            Handler(Looper.getMainLooper()).post {
                activeChannel?.invokeMethod("onLiveDataChanged", snap)
            }
        }
    }

    private var channel: MethodChannel? = null
    private var sensorManager: SensorManager? = null
    private var stepSensor: Sensor? = null
    private var pendingEditWidgetId: Int = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureEditIntent(intent)
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        stepSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        TilecraftStore.refreshRealWeatherAsync(this)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureEditIntent(intent)
        deliverPendingEditIfReady()
    }

    override fun onResume() {
        super.onResume()
        registerStepListenerIfPermitted()
        TilecraftMediaHelper.syncActiveMedia(this)
        TilecraftStore.refreshRealWeatherAsync(this)
        TilecraftWidgetUpdater.updateAllWidgets(this)
    }

    override fun onPause() {
        super.onPause()
        try { sensorManager?.unregisterListener(this) } catch (_: Throwable) {}
    }

    private fun captureEditIntent(intent: Intent?) {
        val id = intent?.getIntExtra("edit_app_widget_id", AppWidgetManager.INVALID_APPWIDGET_ID)
            ?: AppWidgetManager.INVALID_APPWIDGET_ID
        if (id != AppWidgetManager.INVALID_APPWIDGET_ID && id > 0) {
            pendingEditWidgetId = id
        }
    }

    private fun deliverPendingEditIfReady() {
        val id = pendingEditWidgetId
        val ch = channel ?: return
        if (id != AppWidgetManager.INVALID_APPWIDGET_ID && id > 0) {
            val cfg = TilecraftStore.getWidgetConfig(this, id)
            pendingEditWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID
            if (cfg != null) ch.invokeMethod("openWidgetEditor", cfg.toMap())
        }
    }

    private fun registerStepListenerIfPermitted() {
        if (TilecraftStore.hasStepPermission(this) && stepSensor != null) {
            try { sensorManager?.registerListener(this, stepSensor, SensorManager.SENSOR_DELAY_UI) } catch (_: Throwable) {}
        }
    }

    private fun requestLivePermissions() {
        val needed = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.ACTIVITY_RECOGNITION) != PackageManager.PERMISSION_GRANTED
        ) {
            needed.add(Manifest.permission.ACTIVITY_RECOGNITION)
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            needed.add(Manifest.permission.ACCESS_COARSE_LOCATION)
        }
        if (needed.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, needed.toTypedArray(), REQ_PERMISSIONS)
        } else {
            registerStepListenerIfPermitted()
            TilecraftStore.refreshRealWeatherAsync(this, force = true)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_PERMISSIONS) {
            registerStepListenerIfPermitted()
            TilecraftStore.refreshRealWeatherAsync(this, force = true) {
                notifyLiveDataChanged(this)
            }
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event?.sensor?.type == Sensor.TYPE_STEP_COUNTER) {
            val total = event.values.firstOrNull()?.toInt() ?: return
            TilecraftStore.recordHardwareStepTotal(this, total)
            TilecraftWidgetUpdater.updateAllWidgets(this)
            notifyLiveDataChanged(this)
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel = ch
        activeChannel = ch

        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "requestLivePermissions" -> {
                    requestLivePermissions()
                    result.success(true)
                }
                "openNotificationAccess" -> {
                    try {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                    } catch (_: Throwable) {}
                    result.success(true)
                }
                "mediaControl" -> {
                    val action = call.argument<String>("action") ?: "play_pause"
                    TilecraftMediaHelper.dispatchMediaAction(this, action)
                    result.success(TilecraftStore.getLiveSnapshot(this))
                }
                "adjustVolume" -> {
                    val delta = call.argument<Int>("delta") ?: 0
                    TilecraftMediaHelper.adjustMediaVolume(this, delta)
                    result.success(TilecraftStore.getLiveSnapshot(this))
                }
                "openAlarmApp" -> {
                    try { startActivity(Intent(AlarmClock.ACTION_SHOW_ALARMS)) } catch (_: Throwable) {}
                    result.success(true)
                }
                "openCameraApp" -> {
                    try { startActivity(Intent(MediaStore.INTENT_ACTION_STILL_IMAGE_CAMERA)) } catch (_: Throwable) {}
                    result.success(true)
                }
                "getLiveData" -> {
                    TilecraftStore.refreshRealWeatherAsync(this) { notifyLiveDataChanged(this) }
                    result.success(TilecraftStore.getLiveSnapshot(this))
                }
                "refreshWeather" -> {
                    TilecraftStore.refreshRealWeatherAsync(this, force = true) { notifyLiveDataChanged(this) }
                    result.success(true)
                }
                "saveUserDataJson" -> {
                    val jsonStr = call.argument<String>("json") ?: "{}"
                    val refreshW = call.argument<Boolean>("refreshWeather") ?: false
                    TilecraftStore.saveUserDataJson(this, jsonStr)
                    if (refreshW) {
                        TilecraftStore.refreshRealWeatherAsync(this, force = true) { notifyLiveDataChanged(this) }
                    }
                    TilecraftWidgetUpdater.updateAllWidgets(this)
                    result.success(true)
                }
                "getPendingEditWidget" -> {
                    val id = pendingEditWidgetId
                    if (id != AppWidgetManager.INVALID_APPWIDGET_ID && id > 0) {
                        val cfg = TilecraftStore.getWidgetConfig(this, id)
                        pendingEditWidgetId = AppWidgetManager.INVALID_APPWIDGET_ID
                        result.success(cfg?.toMap())
                    } else {
                        result.success(null)
                    }
                }
                "getPlacedWidgets" -> {
                    val manager = AppWidgetManager.getInstance(this)
                    val activeIds = mutableSetOf<Int>()
                    listOf(
                        TilecraftSmallWidgetProvider::class.java,
                        TilecraftMediumWidgetProvider::class.java,
                        TilecraftLargeWidgetProvider::class.java
                    ).forEach { cls ->
                        activeIds.addAll(manager.getAppWidgetIds(ComponentName(this, cls)).toList())
                    }
                    val activeConfigs = TilecraftStore.getAllPlacedConfigs(this)
                        .filter { activeIds.contains(it.appWidgetId) }
                        .map { it.toMap() }
                    result.success(activeConfigs)
                }
                "updatePlacedWidget" -> {
                    @Suppress("UNCHECKED_CAST")
                    val args = call.arguments as? Map<String, Any?> ?: emptyMap()
                    val appWidgetId = (args["appWidgetId"] as? Number)?.toInt() ?: -1
                    if (appWidgetId <= 0) { result.success(false); return@setMethodCallHandler }
                    val cfg = PlacedWidgetConfig(
                        appWidgetId = appWidgetId,
                        instanceId = args["instanceId"] as? String ?: "placed_$appWidgetId",
                        tileId = args["tileId"] as? String ?: "minimal_flip_clock",
                        size = args["size"] as? String ?: "medium4x2",
                        theme = args["theme"] as? String ?: "slate",
                        photoPath = args["photoPath"] as? String,
                        showLiveSeconds = args["showLiveSeconds"] as? Boolean ?: true,
                        use24HourClock = args["use24HourClock"] as? Boolean ?: false
                    )
                    TilecraftStore.saveWidgetConfig(this, cfg)
                    TilecraftWidgetUpdater.updateSingleWidget(this, appWidgetId)
                    result.success(true)
                }
                "pinNewWidget" -> {
                    @Suppress("UNCHECKED_CAST")
                    val args = call.arguments as? Map<String, Any?> ?: emptyMap()
                    val size = args["size"] as? String ?: "medium4x2"
                    val cfg = PlacedWidgetConfig(
                        appWidgetId = -1,
                        instanceId = args["instanceId"] as? String ?: "pin_${System.currentTimeMillis()}",
                        tileId = args["tileId"] as? String ?: "minimal_flip_clock",
                        size = size,
                        theme = args["theme"] as? String ?: "slate",
                        photoPath = args["photoPath"] as? String,
                        showLiveSeconds = args["showLiveSeconds"] as? Boolean ?: true,
                        use24HourClock = args["use24HourClock"] as? Boolean ?: false
                    )
                    TilecraftStore.savePendingPin(this, cfg)

                    val providerClass = when (size) {
                        "small2x2" -> TilecraftSmallWidgetProvider::class.java
                        "large4x4" -> TilecraftLargeWidgetProvider::class.java
                        else -> TilecraftMediumWidgetProvider::class.java
                    }
                    val manager = AppWidgetManager.getInstance(this)
                    val provider = ComponentName(this, providerClass)

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager.isRequestPinAppWidgetSupported) {
                        val previewViews = TilecraftWidgetRenderer.buildRemoteViews(this, cfg, attachClickIntent = false)
                        val extras = Bundle().apply {
                            putParcelable(AppWidgetManager.EXTRA_APPWIDGET_PREVIEW, previewViews)
                        }
                        val callbackIntent = Intent(this, TilecraftPinReceiver::class.java).apply {
                            action = "com.tilecraft.ACTION_PIN_COMPLETE_${System.currentTimeMillis()}"
                        }
                        val cbFlags = PendingIntent.FLAG_UPDATE_CURRENT or
                            (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0)
                        val successCallback = PendingIntent.getBroadcast(
                            this, (System.currentTimeMillis() % 100000).toInt(), callbackIntent, cbFlags
                        )
                        result.success(manager.requestPinAppWidget(provider, extras, successCallback))
                    } else {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
