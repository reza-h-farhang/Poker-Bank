package com.pokerbank.poker_bank

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        StageAlarmNotifier.ensureChannel(this)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "poker_bank/stage_alarm",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "initialize" -> {
                    if (Build.VERSION.SDK_INT >= 33 &&
                        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                        PackageManager.PERMISSION_GRANTED
                    ) {
                        requestPermissions(
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                            1001,
                        )
                    }
                    result.success(null)
                }
                "schedule" -> {
                    val id = call.argument<String>("id") ?: ""
                    val whenMillis = call.argument<Number>("whenMillis")?.toLong() ?: 0L
                    val title = call.argument<String>("title") ?: "Poker Bank"
                    val body = call.argument<String>("body") ?: ""
                    schedule(id, whenMillis, title, body)
                    result.success(null)
                }
                "cancel" -> {
                    cancel(call.argument<String>("id") ?: "")
                    result.success(null)
                }
                "showNow" -> {
                    StageAlarmNotifier.show(
                        this,
                        call.argument<String>("id") ?: "stage",
                        call.argument<String>("title") ?: "Poker Bank",
                        call.argument<String>("body") ?: "",
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun pending(id: String, title: String, body: String): PendingIntent {
        val intent = Intent(this, StageAlarmReceiver::class.java).apply {
            putExtra(StageAlarmReceiver.EXTRA_ID, id)
            putExtra(StageAlarmReceiver.EXTRA_TITLE, title)
            putExtra(StageAlarmReceiver.EXTRA_BODY, body)
        }
        return PendingIntent.getBroadcast(
            this,
            id.hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun schedule(id: String, whenMillis: Long, title: String, body: String) {
        val alarm = getSystemService(ALARM_SERVICE) as AlarmManager
        val pending = pending(id, title, body)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarm.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, whenMillis, pending)
            } else {
                alarm.setExact(AlarmManager.RTC_WAKEUP, whenMillis, pending)
            }
        } catch (_: SecurityException) {
            alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, whenMillis, pending)
        }
    }

    private fun cancel(id: String) {
        val alarm = getSystemService(ALARM_SERVICE) as AlarmManager
        alarm.cancel(pending(id, "", ""))
    }
}
