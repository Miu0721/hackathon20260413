package com.sabori.sabori_app

import android.app.*
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import java.util.Calendar

class UsageMonitorService : Service() {

    companion object {
        const val CHANNEL_ID_FOREGROUND = "usage_monitor_channel"
        const val CHANNEL_ID_ALERT = "sabori_monitor_alert_v1"
        const val CHANNEL_ID_URUSAI = "sabori_urusai_alert_v1"
        const val NOTIFICATION_ID_FOREGROUND = 1
        private const val URUSAI_NOTIF_ID_START = 5001
        private const val URUSAI_NOTIF_ID_COUNT = 8

        const val ACTION_START = "START"
        const val ACTION_STOP = "STOP"
        const val ACTION_TEST_NOTIFY = "TEST_NOTIFY"
        const val EXTRA_TIME_LIMIT = "time_limit"
        const val EXTRA_MODE = "mode"
        const val EXTRA_NOTIF_INTERVAL = "notif_interval"

        const val MODE_NORMAL = "normal"
        const val MODE_URUSAI = "urusai"
    }

    private val handler = Handler(Looper.getMainLooper())
    private var isRunning = false
    private var timeLimitMinutes = 60
    private var mode = MODE_NORMAL
    private var notifIntervalMinutes = 5
    private var lastAlertTime = 0L
    private var alertCount = 0
    private var monitoringStartTime = 0L

    private val targetPackages = listOf(
        "com.instagram.android",
        "com.twitter.android",
        "com.zhiliaoapp.musically"
    )

    private val normalCheckIntervalMs = if (BuildConfig.TEST_MODE) 5000L else 30000L
    private val urusaiCheckIntervalMs = 3000L

    private val checkRunnable = object : Runnable {
        override fun run() {
            if (isRunning) {
                checkUsageAndNotify()
                val interval = if (mode == MODE_URUSAI && cachedOverLimit) {
                    urusaiCheckIntervalMs
                } else {
                    normalCheckIntervalMs
                }
                handler.postDelayed(this, interval)
            }
        }
    }

    private val normalFirstMessages = listOf(
        "制限時間になりました。SNSをやめてくだサイ！🦏",
        "制限時間を超えました。そろそろ休憩しなサイ🦏",
        "時間です！SNSから離れてくだサイ🦏"
    )

    private val normalRepeatMessages = listOf(
        "同じことを言わせないでね？今すぐやめなサイ！🦏💢",
        "まだ見てるの？そろそろ終わりにしなサイ！🦏",
        "時間オーバーです。今すぐやめるべきです！🦏💢",
        "いい加減にするサイ！スマホを置きなサイ！🦏",
        "まだSNS見てるサイか？やめなサイ！🦏💢",
        "何度も言わせないでほしいサイ！やめなサイ！🦏"
    )

    private val urusaiMessages = listOf(
        "やめなサイ！やめなサイ！やめなサイ！🦏💢💢💢",
        "まだ見てる！？今すぐやめなサイ！！🦏💢",
        "ストップ！！SNSやめなサイ！！！🦏🚨",
        "警告！警告！時間オーバー！！🚨🦏",
        "やめろサイ！！やめろサイ！！🦏💢💢",
        "うるサイ！うるサイ！やめるまで止まらないサイ！🦏",
        "サイはマジで怒ってるサイ！！！🦏💢💢💢",
        "今すぐ閉じるサイ！！聞こえてるサイ！？🦏"
    )

    private var cachedOverLimit = false
    private var urusaiNotifIdIndex = 0
    private var wasUsingSns = false

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START -> {
                timeLimitMinutes = intent.getIntExtra(EXTRA_TIME_LIMIT, 60)
                mode = intent.getStringExtra(EXTRA_MODE) ?: MODE_NORMAL
                notifIntervalMinutes = intent.getIntExtra(EXTRA_NOTIF_INTERVAL, 5)
                alertCount = 0
                lastAlertTime = 0L
                urusaiNotifIdIndex = 0
                startMonitoring()
            }
            ACTION_STOP -> {
                stopMonitoring()
            }
            ACTION_TEST_NOTIFY -> {
                showAlertNotification(timeLimitMinutes, forceFirst = false)
            }
        }
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val foregroundChannel = NotificationChannel(
                CHANNEL_ID_FOREGROUND,
                "使用時間監視",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "SNS使用時間をリアルタイム監視中"
            }

            val alertChannel = NotificationChannel(
                CHANNEL_ID_ALERT,
                "サイの警告通知",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "SNS使用時間超過の警告"
                enableVibration(true)
            }

            val urusaiChannel = NotificationChannel(
                CHANNEL_ID_URUSAI,
                "うるサイ警告（超強）",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "うるサイモードの連続警告"
                enableVibration(true)
                setBypassDnd(false)
            }

            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(foregroundChannel)
            manager.createNotificationChannel(alertChannel)
            manager.createNotificationChannel(urusaiChannel)
        }
    }

    private fun startMonitoring() {
        if (isRunning) return
        isRunning = true
        monitoringStartTime = System.currentTimeMillis()
        cachedOverLimit = false

        val notification = createForegroundNotification()
        startForeground(NOTIFICATION_ID_FOREGROUND, notification)

        handler.post(checkRunnable)
    }

    private fun stopMonitoring() {
        isRunning = false
        handler.removeCallbacks(checkRunnable)
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    private fun createForegroundNotification(): Notification {
        val intent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val modeLabel = if (mode == MODE_URUSAI) "うるサイ" else "通常"
        return NotificationCompat.Builder(this, CHANNEL_ID_FOREGROUND)
            .setContentTitle("🦏 SNS監視中（${modeLabel}モード）")
            .setContentText("制限時間: ${timeLimitMinutes}分")
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }

    private fun checkUsageAndNotify() {
        val totalMinutes = getTodayTotalUsageMinutes()
        android.util.Log.d("SaboriMonitor", "=== checkUsageAndNotify: totalMinutes=$totalMinutes, limit=$timeLimitMinutes, mode=$mode, TEST_MODE=${BuildConfig.TEST_MODE}")

        updateForegroundNotification(totalMinutes)

        val overLimit = totalMinutes >= timeLimitMinutes
        cachedOverLimit = overLimit
        android.util.Log.d("SaboriMonitor", "overLimit=$overLimit")

        if (!overLimit) {
            android.util.Log.d("SaboriMonitor", "Not over limit, skipping")
            wasUsingSns = false
            return
        }

        // このアプリ自体が前景の場合は全モードで通知しない
        if (isSaboriActivityInForeground()) {
            android.util.Log.d("SaboriMonitor", "Skipping: sabori app is in foreground")
            wasUsingSns = false
            return
        }

        // 本番モード: SNSアプリ使用中のみ通知
        val isUsingSns = isCurrentlyUsingSns()
        android.util.Log.d("SaboriMonitor", "isUsingSns=$isUsingSns, wasUsingSns=$wasUsingSns, TEST_MODE=${BuildConfig.TEST_MODE}")

        if (!BuildConfig.TEST_MODE && !isUsingSns) {
            android.util.Log.d("SaboriMonitor", "Production mode and not using SNS, skipping")
            wasUsingSns = false
            return
        }

        // SNSアプリを起動した瞬間を検知（wasUsingSns=false → isUsingSns=true）
        val justStartedSns = !wasUsingSns && isUsingSns
        wasUsingSns = isUsingSns
        android.util.Log.d("SaboriMonitor", "justStartedSns=$justStartedSns")

        when (mode) {
            MODE_URUSAI -> {
                android.util.Log.d("SaboriMonitor", "URUSAI mode: showing notification")
                // うるサイモード: 約3秒ごとに通知（1秒はAndroidレート制限で抑制されるため）
                showUrusaiNotification(totalMinutes)
            }
            else -> {
                // 通常モード: SNSアプリ起動直後、または再通知間隔経過後に通知
                val now = System.currentTimeMillis()
                val intervalMs = if (BuildConfig.TEST_MODE) {
                    notifIntervalMinutes * 1000L
                } else {
                    notifIntervalMinutes * 60000L
                }
                val elapsed = now - lastAlertTime
                android.util.Log.d("SaboriMonitor", "Normal mode: alertCount=$alertCount, elapsed=${elapsed}ms, intervalMs=${intervalMs}ms")

                // SNS起動直後、初回、または通知間隔経過時に通知
                if (justStartedSns || alertCount == 0 || elapsed >= intervalMs) {
                    val isFirst = alertCount == 0
                    android.util.Log.d("SaboriMonitor", "✅ Showing notification: justStartedSns=$justStartedSns, alertCount=$alertCount")
                    showAlertNotification(totalMinutes, forceFirst = isFirst)
                    lastAlertTime = now
                    alertCount++
                } else {
                    android.util.Log.d("SaboriMonitor", "⏳ Waiting for interval: ${(intervalMs - elapsed) / 1000}s remaining")
                }
            }
        }
    }

    private fun getTodayTotalUsageMinutes(): Int {
        if (BuildConfig.TEST_MODE) {
            val elapsedMs = System.currentTimeMillis() - monitoringStartTime
            return (elapsedMs / 60000).toInt()
        }
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()

        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val startOfDay = calendar.timeInMillis

        val events = usageStatsManager.queryEvents(startOfDay, now)
        val event = android.app.usage.UsageEvents.Event()

        var totalMs = 0L
        val sessionStart = mutableMapOf<String, Long>()

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.packageName !in targetPackages) continue

            when (event.eventType) {
                android.app.usage.UsageEvents.Event.MOVE_TO_FOREGROUND,
                android.app.usage.UsageEvents.Event.ACTIVITY_RESUMED -> {
                    if (!sessionStart.containsKey(event.packageName)) {
                        sessionStart[event.packageName] = event.timeStamp
                    }
                }
                android.app.usage.UsageEvents.Event.MOVE_TO_BACKGROUND,
                android.app.usage.UsageEvents.Event.ACTIVITY_PAUSED -> {
                    val start = sessionStart.remove(event.packageName)
                    if (start != null) {
                        totalMs += event.timeStamp - start
                    }
                }
            }
        }

        for ((_, start) in sessionStart) {
            totalMs += now - start
        }

        return (totalMs / 60000).toInt()
    }

    private fun isCurrentlyUsingSns(): Boolean {
        val usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()

        // 直近30秒間のイベントのみ確認（より正確な現在状態の検出）
        val recentTimeWindow = now - 30000L

        val events = usageStatsManager.queryEvents(recentTimeWindow, now)
        val event = android.app.usage.UsageEvents.Event()

        val lastEventType = mutableMapOf<String, Int>()
        val lastEventTime = mutableMapOf<String, Long>()

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.packageName in targetPackages) {
                // より新しいイベントで上書き
                if (event.timeStamp >= (lastEventTime[event.packageName] ?: 0L)) {
                    lastEventType[event.packageName] = event.eventType
                    lastEventTime[event.packageName] = event.timeStamp
                }
            }
        }

        val result = lastEventType.values.any { type ->
            type == android.app.usage.UsageEvents.Event.MOVE_TO_FOREGROUND ||
            type == android.app.usage.UsageEvents.Event.ACTIVITY_RESUMED
        }

        return result
    }

    private fun updateForegroundNotification(currentMinutes: Int) {
        val intent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val modeLabel = if (mode == MODE_URUSAI) "うるサイ" else "通常"
        val (title, body) = when {
            currentMinutes >= timeLimitMinutes ->
                "🦏 ⚠️ 制限超過！（${modeLabel}）" to "使用: ${currentMinutes}分 / 制限: ${timeLimitMinutes}分"
            BuildConfig.TEST_MODE ->
                "🦏 テスト監視中（${modeLabel}）" to "経過: ${currentMinutes}分 / 制限: ${timeLimitMinutes}分（残り${timeLimitMinutes - currentMinutes}分）"
            else ->
                "🦏 ✓ 監視中（${modeLabel}）" to "使用: ${currentMinutes}分 / 制限: ${timeLimitMinutes}分"
        }

        val notification = NotificationCompat.Builder(this, CHANNEL_ID_FOREGROUND)
            .setContentTitle(title)
            .setContentText(body)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()

        val manager = getSystemService(NotificationManager::class.java)
        manager.notify(NOTIFICATION_ID_FOREGROUND, notification)
    }

    private fun showAlertNotification(currentMinutes: Int, forceFirst: Boolean) {
        val notifManager = NotificationManagerCompat.from(this)
        if (!notifManager.areNotificationsEnabled()) {
            android.util.Log.w("SaboriMonitor", "Notifications disabled by user")
            return
        }

        val (title, message) = when (mode) {
            MODE_URUSAI -> {
                "🦏💢 やめなサイ！！" to urusaiMessages.random()
            }
            else -> {
                if (forceFirst) {
                    "🦏 制限時間超過" to normalFirstMessages.random()
                } else {
                    "🦏💢 まだ見てるサイ！？" to normalRepeatMessages.random()
                }
            }
        }

        val intent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(this, CHANNEL_ID_ALERT)
            .setContentTitle(title)
            .setContentText(message)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setDefaults(NotificationCompat.DEFAULT_ALL)
            .build()

        val notifId = (System.currentTimeMillis() % 90000 + 10000).toInt()
        notifManager.notify(notifId, notification)
    }

    private fun showUrusaiNotification(currentMinutes: Int) {
        val notifManager = NotificationManagerCompat.from(this)
        if (!notifManager.areNotificationsEnabled()) {
            android.util.Log.w("SaboriMonitor", "Notifications disabled by user")
            return
        }

        val message = urusaiMessages.random()

        val intent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = PendingIntent.getActivity(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notifId = URUSAI_NOTIF_ID_START + urusaiNotifIdIndex
        urusaiNotifIdIndex = (urusaiNotifIdIndex + 1) % URUSAI_NOTIF_ID_COUNT

        val notification = NotificationCompat.Builder(this, CHANNEL_ID_URUSAI)
            .setContentTitle("🦏💢 やめなサイ！！")
            .setContentText(message)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentIntent(pendingIntent)
            .setAutoCancel(false)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setDefaults(NotificationCompat.DEFAULT_ALL)
            .build()

        android.util.Log.d("SaboriMonitor", "Urusai notify id=$notifId msg=$message")
        notifManager.notify(notifId, notification)
    }

    private fun isSaboriActivityInForeground(): Boolean {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as android.app.ActivityManager
        val processes = am.runningAppProcesses ?: return false
        return processes.any {
            it.processName == packageName &&
            it.importance == android.app.ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND
        }
    }
}
