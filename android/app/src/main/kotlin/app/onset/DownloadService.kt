package app.onset

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

private const val DOWNLOAD_TAG = "OnsetDownload"
private const val MAX_DOWNLOAD_AWAKE_MS = 6 * 60 * 60 * 1000L

data class DownloadNotice(
    val title: String = "",
    val text: String = "",
    val progress: Int = 0,
    val waiting: Boolean = false,
    val channelLabel: String = "",
    val cancelLabel: String = "",
)

class DownloadService : Service() {
    companion object {
        const val ACTION_SHOW = "app.onset.download.SHOW"
        const val ACTION_CANCEL = "app.onset.download.CANCEL"
        private const val CHANNEL_ID = "downloads"
        private const val NOTIFICATION_ID = 7303

        var instance: DownloadService? = null
            private set
        var onCancel: (() -> Unit)? = null
        internal var notice = DownloadNotice()
        internal var startPending = false
        internal var stopRequested = false
    }

    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_SHOW -> {
                startPending = false
                instance = this
                promote()
                if (stopRequested) {
                    stopRequested = false
                    dismiss()
                }
            }
            ACTION_CANCEL -> onCancel?.invoke()
        }
        return START_NOT_STICKY
    }

    private fun promote() {
        val notification = build()
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (e: RuntimeException) {
            Log.w(DOWNLOAD_TAG, "download service refused", e)
            dismiss()
            return
        }
        stayAwake(!notice.waiting)
    }

    private fun stayAwake(awake: Boolean) {
        if (awake == (wakeLock != null)) return
        if (!awake) {
            wakeLock?.release()
            wakeLock = null
            return
        }
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "onset:download").apply {
            setReferenceCounted(false)
            acquire(MAX_DOWNLOAD_AWAKE_MS)
        }
    }

    fun refresh() {
        stayAwake(!notice.waiting)
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(NOTIFICATION_ID, build())
    }

    private fun build(): Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    notice.channelLabel,
                    NotificationManager.IMPORTANCE_LOW,
                ),
            )
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val open = packageManager.getLaunchIntentForPackage(packageName)?.let {
            PendingIntent.getActivity(this, 0, it, PendingIntent.FLAG_IMMUTABLE)
        }
        val cancel = PendingIntent.getService(
            this,
            ACTION_CANCEL.hashCode(),
            Intent(this, DownloadService::class.java).setAction(ACTION_CANCEL),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        return builder
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle(notice.title)
            .setContentText(notice.text)
            .setProgress(100, notice.progress, false)
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .addAction(
                Notification.Action.Builder(
                    Icon.createWithResource(this, android.R.drawable.ic_menu_close_clear_cancel),
                    notice.cancelLabel,
                    cancel,
                ).build(),
            )
            .build()
    }

    override fun onTimeout(startId: Int, fgsType: Int) {
        dismiss()
    }

    fun dismiss() {
        if (instance === this) instance = null
        stopSelf()
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        stayAwake(false)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        super.onDestroy()
    }
}

class DownloadBridge(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "onset/downloads")
    private val main = Handler(Looper.getMainLooper())

    init {
        DownloadService.onCancel = { main.post { channel.invokeMethod("cancel", null) } }
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> start(call, result)
                "update" -> {
                    read(call)
                    DownloadService.instance?.refresh()
                    result.success(null)
                }
                "stop" -> {
                    stop()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun read(call: MethodCall) {
        val before = DownloadService.notice
        DownloadService.notice = DownloadNotice(
            title = call.argument<String>("title") ?: "",
            text = call.argument<String>("text") ?: "",
            progress = call.argument<Int>("progress") ?: 0,
            waiting = call.argument<Boolean>("waiting") ?: false,
            channelLabel = call.argument<String>("channelLabel") ?: before.channelLabel,
            cancelLabel = call.argument<String>("cancelLabel") ?: before.cancelLabel,
        )
    }

    private fun start(call: MethodCall, result: MethodChannel.Result) {
        read(call)
        DownloadService.stopRequested = false
        val running = DownloadService.instance
        if (running != null) {
            running.refresh()
            result.success(null)
            return
        }
        val intent = Intent(context, DownloadService::class.java)
            .setAction(DownloadService.ACTION_SHOW)
        try {
            DownloadService.startPending = true
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            result.success(null)
        } catch (e: RuntimeException) {
            DownloadService.startPending = false
            Log.w(DOWNLOAD_TAG, "download service not started", e)
            result.error("start_failed", e.message, null)
        }
    }

    private fun stop() {
        if (DownloadService.startPending) {
            DownloadService.stopRequested = true
            return
        }
        DownloadService.instance?.dismiss()
    }

    fun dispose() {
        DownloadService.onCancel = null
        channel.setMethodCallHandler(null)
        stop()
    }
}
