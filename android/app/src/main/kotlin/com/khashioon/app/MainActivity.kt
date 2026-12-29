package com.khashioon.app

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * قناة أصلية لتفعيل وضع «عدم الإزعاج / الصامت الكامل» أثناء الصلاة
 * + قناة إظهار فقاعة الأذكار الجانبية (تشبه فقاعة ماسنجر) فوق شاشة الهاتف.
 */
class MainActivity : FlutterActivity() {
    private val dndChannelName = "com.fathakkir/dnd"
    private val bubbleChannelName = "com.fathakkir/adhkar_bubble"
    private val adhanAlarmChannelName = "com.fathakkir/adhan_alarm"
    private var previousFilter: Int? = null
    private var activeBubbleView: View? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var hideBubbleRunnable: Runnable? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // تفعيل وضع Edge-to-Edge الكامل على أندرويد
        WindowCompat.setDecorFitsSystemWindows(window, false)
        window.statusBarColor = Color.TRANSPARENT
        window.navigationBarColor = Color.TRANSPARENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isNavigationBarContrastEnforced = false
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, dndChannelName)
            .setMethodCallHandler { call, result ->
                val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

                when (call.method) {
                    "hasPolicyAccess" -> {
                        val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            nm.isNotificationPolicyAccessGranted
                        } else {
                            true
                        }
                        result.success(granted)
                    }

                    "openPolicySettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val intent = Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS)
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                        }
                        result.success(true)
                    }

                    "enablePrayerDnd" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                            nm.isNotificationPolicyAccessGranted
                        ) {
                            if (previousFilter == null) {
                                previousFilter = nm.currentInterruptionFilter
                            }
                            nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_NONE)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }

                    "restoreDnd" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                            nm.isNotificationPolicyAccessGranted &&
                            previousFilter != null
                        ) {
                            nm.setInterruptionFilter(previousFilter!!)
                            previousFilter = null
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }

                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, bubbleChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasOverlayPermission" -> {
                        val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            Settings.canDrawOverlays(this)
                        } else {
                            true
                        }
                        result.success(granted)
                    }

                    "requestOverlayPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                            !Settings.canDrawOverlays(this)
                        ) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                        }
                        result.success(true)
                    }

                    "showSideBubble" -> {
                        val text = call.argument<String>("text") ?: ""
                        val seconds = call.argument<Int>("seconds") ?: 5
                        val shown = showSideAdhkarBubble(text, seconds)
                        result.success(shown)
                    }

                    "scheduleVoiceDhikr" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val interval = call.argument<Int>("intervalMinutes") ?: 30
                        VoiceDhikrReceiver.schedule(this, enabled, interval)
                        result.success(true)
                    }

                    "speakVoiceDhikrNow" -> {
                        val text = call.argument<String>("text")
                            ?: "صلِّ على النبي محمد، وحّد الله، لا إله إلا الله"
                        VoiceDhikrReceiver.speakOnce(this, text)
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, adhanAlarmChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleAdhanAlarms" -> {
                        @Suppress("UNCHECKED_CAST")
                        val items = (call.argument<List<Map<String, Any?>>>("items")) ?: emptyList()
                        AdhanAlarmReceiver.scheduleAll(this, items)
                        result.success(true)
                    }

                    "cancelAdhanAlarms" -> {
                        AdhanAlarmReceiver.cancelAll(this)
                        result.success(true)
                    }

                    "stopAdhanNow" -> {
                        val stopIntent = Intent(this, AdhanPlaybackService::class.java).apply {
                            action = AdhanPlaybackService.ACTION_STOP
                        }
                        startService(stopIntent)
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun dp(value: Int): Int = TypedValue.applyDimension(
        TypedValue.COMPLEX_UNIT_DIP,
        value.toFloat(),
        resources.displayMetrics
    ).toInt()

    private fun showSideAdhkarBubble(dhikrText: String, durationSeconds: Int): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
            return false
        }
        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        dismissBubble(wm)

        val container = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(14), dp(10), dp(16), dp(10))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#F50D261E"))
                setStroke(dp(1), Color.parseColor("#D4AF37"))
                cornerRadii = floatArrayOf(
                    dp(26).toFloat(), dp(26).toFloat(),
                    0f, 0f,
                    0f, 0f,
                    dp(26).toFloat(), dp(26).toFloat()
                )
            }
            elevation = dp(10).toFloat()
        }

        val tv = TextView(this).apply {
            text = dhikrText
            setTextColor(Color.parseColor("#F4F7F5"))
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
            maxWidth = dp(250)
            textDirection = View.TEXT_DIRECTION_RTL
        }

        container.addView(tv)
        container.setOnClickListener { dismissBubble(wm) }

        val overlayType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.END
            y = dp(110)
            x = 0
        }

        container.translationX = dp(300).toFloat()
        wm.addView(container, params)
        activeBubbleView = container

        container.animate()
            .translationX(0f)
            .setDuration(320)
            .start()

        hideBubbleRunnable = Runnable { dismissBubble(wm) }
        mainHandler.postDelayed(hideBubbleRunnable!!, (durationSeconds * 1000L).coerceIn(3000L, 12000L))
        return true
    }

    private fun dismissBubble(wm: WindowManager) {
        hideBubbleRunnable?.let { mainHandler.removeCallbacks(it) }
        hideBubbleRunnable = null
        val view = activeBubbleView ?: return
        activeBubbleView = null
        view.animate()
            .translationX(dp(320).toFloat())
            .setDuration(240)
            .withEndAction {
                try {
                    wm.removeViewImmediate(view)
                } catch (_: Exception) {}
            }
            .start()
    }
}
