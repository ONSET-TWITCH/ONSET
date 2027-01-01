package app.onset

import android.app.Activity
import android.content.Context
import android.content.res.Resources
import android.media.AudioManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlin.math.roundToInt

class ScreenLevelsBridge(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "onset/screen-levels")
    private val audio = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    init {
        channel.setMethodCallHandler { call, result ->
            val value = (call.arguments as? Double)?.coerceIn(0.0, 1.0)
            when (call.method) {
                "get" -> result.success(
                    mapOf("volume" to volume(), "brightness" to brightness()),
                )
                "setVolume" -> {
                    if (value != null) setVolume(value)
                    result.success(null)
                }
                "setBrightness" -> {
                    if (value != null) showBrightness(value.toFloat().coerceAtLeast(DARKEST))
                    result.success(null)
                }
                "releaseBrightness" -> {
                    showBrightness(WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun volume(): Double? {
        val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        if (audio.isVolumeFixed || max <= 0) return null
        return audio.getStreamVolume(AudioManager.STREAM_MUSIC).toDouble() / max
    }

    private fun setVolume(value: Double) {
        val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        val index = (value * max).roundToInt()
        if (index == audio.getStreamVolume(AudioManager.STREAM_MUSIC)) return
        try {
            audio.setStreamVolume(AudioManager.STREAM_MUSIC, index, 0)
        } catch (e: SecurityException) {
            return
        }
    }

    private fun brightness(): Double {
        val shown = activity.window.attributes.screenBrightness
        if (shown >= 0) return shown.toDouble()
        val system = Settings.System.getInt(
            activity.contentResolver,
            Settings.System.SCREEN_BRIGHTNESS,
            FULL_BRIGHTNESS / 2,
        )
        return (system.toDouble() / fullBrightness()).coerceIn(0.0, 1.0)
    }

    private fun fullBrightness(): Int {
        val resources = Resources.getSystem()
        val id = resources.getIdentifier(
            "config_screenBrightnessSettingMaximum",
            "integer",
            "android",
        )
        return if (id == 0) FULL_BRIGHTNESS else resources.getInteger(id).coerceAtLeast(1)
    }

    private fun showBrightness(value: Float) {
        activity.window.attributes = activity.window.attributes.apply {
            screenBrightness = value
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }

    private companion object {
        const val DARKEST = 0.01f
        const val FULL_BRIGHTNESS = 255
    }
}
