package com.khashioon.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

/**
 * خدمة خلفية (Foreground Service) لتشغيل الأذان كاملاً بدون انقطاع حتى لو اختفى الإشعار المنبثق
 * أو أُطفئت الشاشة، مع زر «إيقاف الأذان» لإنهاء الصوت في أي وقت.
 */
class AdhanPlaybackService : Service() {
    companion object {
        const val ACTION_START = "com.khashioon.app.ACTION_START_ADHAN"
        const val ACTION_STOP = "com.khashioon.app.ACTION_STOP_ADHAN"
        const val EXTRA_TITLE = "title"
        const val EXTRA_BODY = "body"
        const val EXTRA_RAW_NAME = "raw_name"
        const val EXTRA_STOP_LABEL = "stop_label"

        private const val CHANNEL_ID = "khashioon_adhan_playback_service_v1"
        private const val NOTIF_ID = 9401
    }

    private var mediaPlayer: MediaPlayer? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopAdhanAndSelf()
            return START_NOT_STICKY
        }

        val title = intent?.getStringExtra(EXTRA_TITLE) ?: "حان الآن موعد الصلاة"
        val body = intent?.getStringExtra(EXTRA_BODY) ?: "حيّ على الصلاة — خَاشِعُونَ"
        val rawName = intent?.getStringExtra(EXTRA_RAW_NAME) ?: "adhan_naqshabandi"
        val stopLabel = intent?.getStringExtra(EXTRA_STOP_LABEL) ?: "إيقاف الأذان"

        ensureChannel()
        val notification = buildNotification(title, body, stopLabel)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NOTIF_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
            )
        } else {
            startForeground(NOTIF_ID, notification)
        }

        playFullAdhan(rawName)
        return START_NOT_STICKY
    }

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channel = NotificationChannel(
            CHANNEL_ID,
            "تشغيل الأذان الكامل",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "يعمل أثناء تلاوة الأذان كاملاً حتى لا ينقطع الصوت"
            setSound(null, null) // الصوت يخرج من MediaPlayer مباشرة بدون تداخل
            enableVibration(true)
        }
        nm.createNotificationChannel(channel)
    }

    private fun buildNotification(title: String, body: String, stopLabel: String): android.app.Notification {
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openPi = PendingIntent.getActivity(
            this,
            9402,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val stopIntent = Intent(this, AdhanPlaybackService::class.java).apply {
            action = ACTION_STOP
        }
        val stopPi = PendingIntent.getService(
            this,
            9403,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val smallIconRes = resources.getIdentifier("ic_launcher", "mipmap", packageName)
            .takeIf { it != 0 } ?: android.R.drawable.ic_lock_idle_alarm

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(smallIconRes)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(openPi)
            .setDeleteIntent(stopPi)
            .addAction(0, stopLabel, stopPi)
            .build()
    }

    private fun playFullAdhan(rawName: String) {
        releasePlayer()
        try {
            val resId = resources.getIdentifier(rawName, "raw", packageName)
            if (resId == 0) {
                stopAdhanAndSelf()
                return
            }

            val afd = resources.openRawResourceFd(resId)
            if (afd == null) {
                stopAdhanAndSelf()
                return
            }

            val player = MediaPlayer()
            player.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            player.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
            afd.close()
            player.setOnCompletionListener {
                stopAdhanAndSelf()
            }
            player.setOnErrorListener { _, _, _ ->
                stopAdhanAndSelf()
                true
            }
            player.prepare()
            player.start()
            mediaPlayer = player
        } catch (_: Exception) {
            stopAdhanAndSelf()
        }
    }

    private fun releasePlayer() {
        try {
            mediaPlayer?.let { mp ->
                if (mp.isPlaying) mp.stop()
                mp.release()
            }
        } catch (_: Exception) {}
        mediaPlayer = null
    }

    private fun stopAdhanAndSelf() {
        releasePlayer()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
    }

    override fun onDestroy() {
        releasePlayer()
        super.onDestroy()
    }
}
