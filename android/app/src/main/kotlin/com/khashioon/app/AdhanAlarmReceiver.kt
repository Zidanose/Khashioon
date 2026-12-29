package com.khashioon.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.content.ContextCompat

/**
 * مستقبل منبّهات أوقات الصلاة — يشغّل [AdhanPlaybackService] عند حلول وقت الصلاة بالضبط
 * لضمان استمرار الأذان كاملاً حتى بعد اختفاء الإشعار المنبثق.
 */
class AdhanAlarmReceiver : BroadcastReceiver() {
    companion object {
        private const val BASE_REQ_CODE = 8100
        private const val MAX_ALARMS = 20

        fun cancelAll(context: Context) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            for (i in 0 until MAX_ALARMS) {
                val intent = Intent(context, AdhanAlarmReceiver::class.java)
                val pi = PendingIntent.getBroadcast(
                    context,
                    BASE_REQ_CODE + i,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                am.cancel(pi)
            }
        }

        fun scheduleAll(context: Context, items: List<Map<String, Any?>>) {
            cancelAll(context)
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val now = System.currentTimeMillis()

            items.take(MAX_ALARMS).forEachIndexed { idx, item ->
                val triggerAt = (item["triggerAtMillis"] as? Number)?.toLong() ?: return@forEachIndexed
                if (triggerAt <= now + 3000L) return@forEachIndexed

                val title = (item["title"] as? String) ?: "حان الآن موعد الصلاة"
                val body = (item["body"] as? String) ?: "حيّ على الصلاة — خَاشِعُونَ"
                val rawName = (item["rawName"] as? String) ?: "adhan_naqshabandi"
                val stopLabel = (item["stopLabel"] as? String) ?: "إيقاف الأذان"

                val intent = Intent(context, AdhanAlarmReceiver::class.java).apply {
                    putExtra(AdhanPlaybackService.EXTRA_TITLE, title)
                    putExtra(AdhanPlaybackService.EXTRA_BODY, body)
                    putExtra(AdhanPlaybackService.EXTRA_RAW_NAME, rawName)
                    putExtra(AdhanPlaybackService.EXTRA_STOP_LABEL, stopLabel)
                }

                val pi = PendingIntent.getBroadcast(
                    context,
                    BASE_REQ_CODE + idx,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )

                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                        val showIntent = Intent(context, MainActivity::class.java)
                        val showPi = PendingIntent.getActivity(
                            context,
                            BASE_REQ_CODE + 100 + idx,
                            showIntent,
                            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                        )
                        am.setAlarmClock(AlarmManager.AlarmClockInfo(triggerAt, showPi), pi)
                    } else {
                        am.setExact(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                    }
                } catch (_: SecurityException) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                    } else {
                        am.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                    }
                }
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val serviceIntent = Intent(context, AdhanPlaybackService::class.java).apply {
            action = AdhanPlaybackService.ACTION_START
            putExtra(
                AdhanPlaybackService.EXTRA_TITLE,
                intent?.getStringExtra(AdhanPlaybackService.EXTRA_TITLE) ?: "حان الآن موعد الصلاة"
            )
            putExtra(
                AdhanPlaybackService.EXTRA_BODY,
                intent?.getStringExtra(AdhanPlaybackService.EXTRA_BODY) ?: "حيّ على الصلاة — خَاشِعُونَ"
            )
            putExtra(
                AdhanPlaybackService.EXTRA_RAW_NAME,
                intent?.getStringExtra(AdhanPlaybackService.EXTRA_RAW_NAME) ?: "adhan_naqshabandi"
            )
            putExtra(
                AdhanPlaybackService.EXTRA_STOP_LABEL,
                intent?.getStringExtra(AdhanPlaybackService.EXTRA_STOP_LABEL) ?: "إيقاف الأذان"
            )
        }
        ContextCompat.startForegroundService(context, serviceIntent)
    }
}
