package com.khashioon.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.MediaPlayer

/**
 * مستقبل خلفي يشغّل الصوت العربي الواقعي «صلِّ على النبي» كل فترة يحددها المستخدم من الإعدادات.
 */
class VoiceDhikrReceiver : BroadcastReceiver() {
    companion object {
        private const val PREFS_NAME = "khashioon_voice_dhikr"
        private const val KEY_INTERVAL_MIN = "interval_min"
        private const val KEY_ENABLED = "enabled"
        private const val REQ_CODE = 7741

        fun schedule(context: Context, enabled: Boolean, intervalMinutes: Int) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit()
                .putBoolean(KEY_ENABLED, enabled)
                .putInt(KEY_INTERVAL_MIN, intervalMinutes.coerceIn(15, 240))
                .apply()

            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val intent = Intent(context, VoiceDhikrReceiver::class.java)
            val pi = PendingIntent.getBroadcast(
                context,
                REQ_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            am.cancel(pi)

            if (!enabled) return

            val triggerAt = System.currentTimeMillis() + intervalMinutes.coerceIn(15, 240) * 60_000L
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
        }

        fun speakOnce(context: Context, text: String = "") {
            try {
                val resId = context.resources.getIdentifier(
                    "salli_ala_nabi",
                    "raw",
                    context.packageName
                )
                if (resId == 0) return
                val player = MediaPlayer.create(context.applicationContext, resId) ?: return
                player.setOnCompletionListener { mp ->
                    try {
                        mp.release()
                    } catch (_: Exception) {}
                }
                player.start()
            } catch (_: Exception) {}
        }
    }

    override fun onReceive(context: Context, intent: Intent?) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(KEY_ENABLED, false)) return

        speakOnce(context)

        // إعادة الجدولة تلقائياً للمرة القادمة
        val interval = prefs.getInt(KEY_INTERVAL_MIN, 30)
        schedule(context, true, interval)
    }
}
