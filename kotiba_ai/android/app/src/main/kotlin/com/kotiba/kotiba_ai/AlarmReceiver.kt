package com.kotiba.kotiba_ai

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat

/**
 * Custom AlarmReceiver for handling alarm intents fired by the system.
 * The primary alarm handling is done by android_alarm_manager_plus via
 * AlarmBroadcastReceiver -> AlarmService -> Dart callback (alarmCallback in alarm_service.dart).
 *
 * This receiver is kept as a fallback / additional entry point if needed.
 */
class AlarmReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "KotibaAlarmReceiver"
        const val ALARM_ID_EXTRA = "alarm_id"
        const val TITLE_EXTRA = "title"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val alarmId = intent.getIntExtra(ALARM_ID_EXTRA, -1)
        val title = intent.getStringExtra(TITLE_EXTRA) ?: "Eslatma"

        Log.d(TAG, "Alarm fired: id=$alarmId, title=$title")

        // Primary notification handling is done in Dart via alarmCallback.
        // This is a secondary backup notification if Dart isolate is unavailable.
        if (alarmId != -1) {
            try {
                showFallbackNotification(context, alarmId, title)
            } catch (e: Exception) {
                Log.e(TAG, "Failed to show fallback notification", e)
            }
        }
    }

    private fun showFallbackNotification(context: Context, alarmId: Int, title: String) {
        val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE)
                as NotificationManager

        val channelId = "kotiba_reminders"

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "Reminders",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Kotiba AI reminder notifications"
                enableVibration(true)
            }
            notificationManager.createNotificationChannel(channel)
        }

        val notification = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(title)
            .setContentText("Vaqti keldi!")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .build()

        notificationManager.notify(alarmId, notification)
    }
}
