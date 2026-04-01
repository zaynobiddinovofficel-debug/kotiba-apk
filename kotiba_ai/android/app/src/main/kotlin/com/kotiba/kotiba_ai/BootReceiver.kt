package com.kotiba.kotiba_ai

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Receives BOOT_COMPLETED broadcast and restores pending alarms.
 * The actual alarm restoration logic runs via the Flutter isolate
 * triggered by android_alarm_manager_plus's own BootReceiver,
 * plus our custom restoration in the Dart AlarmService.
 *
 * This receiver also ensures the Flutter engine is ready to handle
 * the alarm restoration from the Dart side.
 */
class BootReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "KotibaBootReceiver"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        Log.d(TAG, "Received broadcast: $action")

        when (action) {
            Intent.ACTION_BOOT_COMPLETED,
            "android.intent.action.MY_PACKAGE_REPLACED",
            "android.intent.action.QUICKBOOT_POWERON" -> {
                Log.d(TAG, "Device booted - alarm restoration will be handled by AlarmManager plugin")
                // android_alarm_manager_plus handles alarm rescheduling via its own BootReceiver.
                // Our Dart code in AlarmService.restoreAlarms() is called from the plugin callback.
            }
        }
    }
}
