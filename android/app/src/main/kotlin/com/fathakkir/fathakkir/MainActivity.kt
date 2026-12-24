package com.fathakkir.fathakkir

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * قناة أصلية لتفعيل وضع «عدم الإزعاج / الصامت الكامل» تلقائياً أثناء الصلاة
 * واستعادة الوضع السابق تلقائياً فور إنهاء الصلاة — متوافقة 100% مع Google Play.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "com.fathakkir/dnd"
    private var previousFilter: Int? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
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
    }
}
