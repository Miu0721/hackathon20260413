package com.sabori.sabori_app

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.preference.PreferenceManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.sabori.app/usage_stats"
    private val MONITOR_CHANNEL = "com.sabori.app/monitor"
    private val AUTH_CHANNEL = "com.sabori.app/auth"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 使用統計チャンネル
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasPermission" -> {
                    result.success(hasUsageStatsPermission())
                }
                "requestPermission" -> {
                    val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                    startActivity(intent)
                    result.success(null)
                }
                "getUsageStats" -> {
                    if (hasUsageStatsPermission()) {
                        val stats = getUsageStats()
                        result.success(stats)
                    } else {
                        result.error("PERMISSION_DENIED", "Usage stats permission not granted", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // 監視サービスチャンネル
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MONITOR_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startMonitoring" -> {
                    val timeLimit = call.argument<Int>("timeLimit") ?: 60
                    val mode = call.argument<String>("mode") ?: "normal"
                    val notifInterval = call.argument<Int>("notifInterval") ?: 5
                    startMonitoringService(timeLimit, mode, notifInterval)
                    result.success(true)
                }
                "stopMonitoring" -> {
                    stopMonitoringService()
                    result.success(true)
                }
                "isMonitoring" -> {
                    result.success(isServiceRunning())
                }
                "testNotify" -> {
                    // 制限時間に関係なく即座にテスト通知を発火
                    val intent = Intent(this, UsageMonitorService::class.java).apply {
                        action = UsageMonitorService.ACTION_TEST_NOTIFY
                    }
                    startService(intent)
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // 認証チャンネル（WearOS連携用）
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUTH_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveCognitoUserId" -> {
                    val userId = call.argument<String>("userId")
                    if (userId != null) {
                        saveCognitoUserId(userId)
                        result.success(true)
                    } else {
                        result.error("INVALID_ARGUMENT", "userId is null", null)
                    }
                }
                "getCognitoUserId" -> {
                    val userId = getCognitoUserId()
                    result.success(userId)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun saveCognitoUserId(userId: String) {
        val prefs = PreferenceManager.getDefaultSharedPreferences(this)
        prefs.edit()
            .putString("cognito_user_id", userId)
            .apply()
        android.util.Log.d("MainActivity", "Saved Cognito User ID: $userId")
    }

    private fun getCognitoUserId(): String? {
        val prefs = PreferenceManager.getDefaultSharedPreferences(this)
        return prefs.getString("cognito_user_id", null)
    }

    private fun hasUsageStatsPermission(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.unsafeCheckOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(),
            packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun getUsageStats(): Map<String, Long> {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager

        val calendar = Calendar.getInstance()
        val endTime = calendar.timeInMillis

        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startTime = calendar.timeInMillis

        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startTime,
            endTime
        )

        val targetPackages = listOf(
            "com.instagram.android",
            "com.twitter.android",
            "com.zhiliaoapp.musically"
        )

        val result = mutableMapOf<String, Long>()
        for (stat in stats) {
            if (stat.packageName in targetPackages) {
                result[stat.packageName] = stat.totalTimeInForeground / 60000
            }
        }

        return result
    }

    private fun startMonitoringService(timeLimit: Int, mode: String, notifInterval: Int) {
        val intent = Intent(this, UsageMonitorService::class.java).apply {
            action = UsageMonitorService.ACTION_START
            putExtra(UsageMonitorService.EXTRA_TIME_LIMIT, timeLimit)
            putExtra(UsageMonitorService.EXTRA_MODE, mode)
            putExtra(UsageMonitorService.EXTRA_NOTIF_INTERVAL, notifInterval)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun stopMonitoringService() {
        val intent = Intent(this, UsageMonitorService::class.java).apply {
            action = UsageMonitorService.ACTION_STOP
        }
        startService(intent)
    }

    private fun isServiceRunning(): Boolean {
        val manager = getSystemService(Context.ACTIVITY_SERVICE) as android.app.ActivityManager
        for (service in manager.getRunningServices(Integer.MAX_VALUE)) {
            if (UsageMonitorService::class.java.name == service.service.className) {
                return true
            }
        }
        return false
    }
}
