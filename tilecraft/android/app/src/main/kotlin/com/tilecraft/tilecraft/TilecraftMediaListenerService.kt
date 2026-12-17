package com.tilecraft.tilecraft

import android.content.ComponentName
import android.content.Context
import android.media.AudioManager
import android.media.MediaMetadata
import android.media.session.MediaController
import android.media.session.MediaSessionManager
import android.media.session.PlaybackState
import android.os.SystemClock
import android.service.notification.NotificationListenerService
import android.view.KeyEvent
import androidx.core.app.NotificationManagerCompat

data class ActiveMediaInfo(
    val title: String,
    val artist: String,
    val album: String,
    val isPlaying: Boolean,
    val hasSession: Boolean
)

class TilecraftMediaListenerService : NotificationListenerService() {

    private val activeCallbacks = mutableMapOf<MediaController, MediaController.Callback>()

    override fun onListenerConnected() {
        super.onListenerConnected()
        TilecraftMediaHelper.syncActiveMedia(applicationContext)
        attachSessionCallbacks()
    }

    override fun onListenerDisconnected() {
        clearCallbacks()
        super.onListenerDisconnected()
    }

    override fun onDestroy() {
        clearCallbacks()
        super.onDestroy()
    }

    private fun clearCallbacks() {
        for ((ctrl, cb) in activeCallbacks) {
            try { ctrl.unregisterCallback(cb) } catch (_: Throwable) {}
        }
        activeCallbacks.clear()
    }

    private fun attachSessionCallbacks() {
        clearCallbacks()
        try {
            val msm = getSystemService(Context.MEDIA_SESSION_SERVICE) as? MediaSessionManager ?: return
            val comp = ComponentName(this, TilecraftMediaListenerService::class.java)
            val controllers = msm.getActiveSessions(comp)
            for (ctrl in controllers) {
                val cb = object : MediaController.Callback() {
                    override fun onMetadataChanged(metadata: MediaMetadata?) {
                        TilecraftMediaHelper.syncActiveMedia(applicationContext)
                    }
                    override fun onPlaybackStateChanged(state: PlaybackState?) {
                        TilecraftMediaHelper.syncActiveMedia(applicationContext)
                    }
                }
                ctrl.registerCallback(cb)
                activeCallbacks[ctrl] = cb
            }
            msm.addOnActiveSessionsChangedListener({ _ ->
                TilecraftMediaHelper.syncActiveMedia(applicationContext)
            }, comp)
        } catch (_: Throwable) {}
    }
}

object TilecraftMediaHelper {

    fun hasNotificationAccess(context: Context): Boolean {
        return try {
            NotificationManagerCompat.getEnabledListenerPackages(context)
                .contains(context.packageName)
        } catch (_: Throwable) {
            false
        }
    }

    private fun findPrimaryController(context: Context): MediaController? {
        if (!hasNotificationAccess(context)) return null
        return try {
            val msm = context.getSystemService(Context.MEDIA_SESSION_SERVICE) as? MediaSessionManager ?: return null
            val comp = ComponentName(context, TilecraftMediaListenerService::class.java)
            val list = msm.getActiveSessions(comp)
            if (list.isEmpty()) return null
            list.firstOrNull {
                it.playbackState?.state == PlaybackState.STATE_PLAYING
            } ?: list.firstOrNull { it.metadata != null } ?: list.first()
        } catch (_: Throwable) {
            null
        }
    }

    fun readActiveMedia(context: Context): ActiveMediaInfo {
        val ctrl = findPrimaryController(context)
        if (ctrl != null) {
            val meta = ctrl.metadata
            val title = meta?.getString(MediaMetadata.METADATA_KEY_TITLE)?.takeIf { it.isNotBlank() }
                ?: meta?.getString(MediaMetadata.METADATA_KEY_DISPLAY_TITLE)?.takeIf { it.isNotBlank() }
                ?: "Active Media"
            val artist = meta?.getString(MediaMetadata.METADATA_KEY_ARTIST)?.takeIf { it.isNotBlank() }
                ?: meta?.getString(MediaMetadata.METADATA_KEY_ALBUM_ARTIST)?.takeIf { it.isNotBlank() }
                ?: ctrl.packageName.substringAfterLast('.')
            val album = meta?.getString(MediaMetadata.METADATA_KEY_ALBUM) ?: ""
            val playing = ctrl.playbackState?.state == PlaybackState.STATE_PLAYING
            return ActiveMediaInfo(title, artist, album, playing, true)
        }

        val p = TilecraftStore.prefs(context)
        val audioActive = TilecraftStore.isAudioActive(context)
        return ActiveMediaInfo(
            title = p.getString("media_title", if (audioActive) "Playing Audio" else "No Media Playing") ?: "No Media Playing",
            artist = p.getString("media_artist", if (hasNotificationAccess(context)) "Open any music app" else "Grant Media Access") ?: "Tap to connect",
            album = p.getString("media_album", "") ?: "",
            isPlaying = audioActive,
            hasSession = false
        )
    }

    fun syncActiveMedia(context: Context) {
        val info = readActiveMedia(context)
        TilecraftStore.prefs(context).edit()
            .putString("media_title", info.title)
            .putString("media_artist", info.artist)
            .putString("media_album", info.album)
            .putBoolean("media_playing", info.isPlaying)
            .putBoolean("media_has_session", info.hasSession)
            .apply()
        TilecraftWidgetUpdater.updateAllWidgets(context)
        MainActivity.notifyLiveDataChanged(context)
    }

    fun dispatchMediaAction(context: Context, action: String) {
        val ctrl = findPrimaryController(context)
        if (ctrl != null) {
            try {
                when (action) {
                    "play_pause" -> {
                        if (ctrl.playbackState?.state == PlaybackState.STATE_PLAYING) {
                            ctrl.transportControls.pause()
                        } else {
                            ctrl.transportControls.play()
                        }
                    }
                    "next" -> ctrl.transportControls.skipToNext()
                    "prev" -> ctrl.transportControls.skipToPrevious()
                }
                syncActiveMedia(context)
                return
            } catch (_: Throwable) {}
        }

        // Fallback: dispatch real system hardware media key events (works even without Notification Access)
        val keyCode = when (action) {
            "next" -> KeyEvent.KEYCODE_MEDIA_NEXT
            "prev" -> KeyEvent.KEYCODE_MEDIA_PREVIOUS
            else -> KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE
        }
        try {
            val am = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
            val now = SystemClock.uptimeMillis()
            am.dispatchMediaKeyEvent(KeyEvent(now, now, KeyEvent.ACTION_DOWN, keyCode, 0))
            am.dispatchMediaKeyEvent(KeyEvent(now, now, KeyEvent.ACTION_UP, keyCode, 0))
        } catch (_: Throwable) {}
        syncActiveMedia(context)
    }

    fun adjustMediaVolume(context: Context, deltaSteps: Int) {
        try {
            val am = context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return
            val dir = when {
                deltaSteps > 0 -> AudioManager.ADJUST_RAISE
                deltaSteps < 0 -> AudioManager.ADJUST_LOWER
                else -> AudioManager.ADJUST_SAME
            }
            am.adjustStreamVolume(AudioManager.STREAM_MUSIC, dir, 0)
        } catch (_: Throwable) {}
        TilecraftWidgetUpdater.updateAllWidgets(context)
        MainActivity.notifyLiveDataChanged(context)
    }
}
