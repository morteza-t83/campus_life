package ir.sharif.mp.s401105764

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.util.Log
import org.json.JSONObject

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        try {
            when (intent.action) {
                Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED ->
                    restore(context, dropElapsed = true)
                AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED ->
                    restore(context, dropElapsed = false)
                FIRE -> deliver(context, intent)
            }
        } catch (failure: Exception) {
            Log.e("CampusLifeReminders", "Unable to process reminders", failure)
        }
    }

    companion object {
        const val SOURCE = "reminder_source"
        const val CHANNEL = "academic_reminders"
        private const val FIRE = "campus_life.FIRE_REMINDER"
        private const val STATE = "pending"
        private const val NOTIFICATION_ID = 1

        private fun preferences(context: Context) =
            context.getSharedPreferences("campus_life_reminders", Context.MODE_PRIVATE)

        private fun saved(context: Context) =
            JSONObject(preferences(context).getString(STATE, "{}")!!)

        private fun persist(context: Context, pending: JSONObject) {
            check(preferences(context).edit().putString(STATE, pending.toString()).commit())
        }

        private fun restore(context: Context, dropElapsed: Boolean) {
            val pending = saved(context)
            val elapsed = mutableListOf<String>()
            val allowed = allowed(context)
            for (key in pending.keys()) {
                val alert = pending.getJSONObject(key)
                if (dropElapsed && alert.getLong("at") <= System.currentTimeMillis()) {
                    elapsed.add(key)
                } else if (allowed) {
                    schedule(context, key, alert)
                }
            }
            for (key in elapsed) pending.remove(key)
            if (elapsed.isNotEmpty()) persist(context, pending)
        }

        private fun notifications(context: Context) =
            context.getSystemService(NotificationManager::class.java)

        private fun alarms(context: Context) = context.getSystemService(AlarmManager::class.java)

        fun exact(context: Context) =
            Build.VERSION.SDK_INT < 31 || alarms(context).canScheduleExactAlarms()

        private fun registerChannel(context: Context, persian: Boolean) {
            if (Build.VERSION.SDK_INT >= 26) {
                notifications(context).createNotificationChannel(
                    NotificationChannel(
                        CHANNEL,
                        if (persian) "یادآورهای دانشگاهی" else "CampusLife reminders",
                        NotificationManager.IMPORTANCE_DEFAULT
                    )
                )
            }
        }

        fun allowed(context: Context): Boolean {
            val manager = notifications(context)
            if (Build.VERSION.SDK_INT >= 26 &&
                manager.getNotificationChannel(CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE
            ) return false
            return Build.VERSION.SDK_INT < 24 || manager.areNotificationsEnabled()
        }

        fun reconcile(context: Context, desired: List<Map<String, Any>>, persian: Boolean): String {
            registerChannel(context, persian)
            val previous = saved(context)
            val next = JSONObject()
            val allowed = allowed(context)
            if (allowed) {
                for (entry in desired) {
                    val key = entry.getValue("key") as String
                    val at = (entry.getValue("at") as Number).toLong()
                    // Keep a pending inexact alarm if Android has delayed it.
                    if (at <= System.currentTimeMillis() && previous.optJSONObject(key)?.optLong("at") != at) continue
                    next.put(key, JSONObject()
                        .put("at", at)
                        .put("type", entry.getValue("type"))
                        .put("title", entry.getValue("title"))
                        .put("body", entry.getValue("body"))
                        .put("persian", persian))
                }
            }
            // Persist first so a racing or stale broadcast can validate its current entry.
            persist(context, next)
            for (key in previous.keys()) {
                if (!next.has(key)) {
                    val intent = alarmIntent(context, key)
                    alarms(context).cancel(intent)
                    intent.cancel()
                }
            }
            for (key in next.keys()) schedule(context, key, next.getJSONObject(key))
            return when {
                !allowed -> "denied"
                !exact(context) -> "approximate"
                else -> "scheduled"
            }
        }

        private fun identity(key: String) = Uri.Builder().scheme("campuslife-reminder")
            .appendPath(key).build()

        private fun alarmIntent(context: Context, key: String, at: Long = 0): PendingIntent =
            PendingIntent.getBroadcast(
                context, 0,
                Intent(context, ReminderReceiver::class.java).setAction(FIRE).setData(identity(key))
                    .putExtra(SOURCE, key).putExtra("at", at),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )

        private fun schedule(context: Context, key: String, alert: JSONObject) {
            val at = alert.getLong("at")
            if (at <= System.currentTimeMillis()) return
            val pending = alarmIntent(context, key, at)
            val manager = alarms(context)
            if (exact(context)) {
                if (Build.VERSION.SDK_INT >= 23) {
                    manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
                } else {
                    manager.setExact(AlarmManager.RTC_WAKEUP, at, pending)
                }
            } else {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
            }
        }

        private fun deliver(context: Context, intent: Intent) {
            val key = intent.getStringExtra(SOURCE) ?: return
            val pending = saved(context)
            val alert = pending.optJSONObject(key) ?: return
            val at = alert.getLong("at")
            if (at != intent.getLongExtra("at", -1) || at > System.currentTimeMillis()) return
            pending.remove(key)
            persist(context, pending)
            if (!allowed(context)) return
            val launch = PendingIntent.getActivity(
                context, 0,
                Intent(context, MainActivity::class.java).setData(identity(key))
                    .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                    .putExtra(SOURCE, key),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
            )
            val builder = if (Build.VERSION.SDK_INT >= 26) {
                Notification.Builder(context, CHANNEL)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(context)
            }
            val persian = alert.getBoolean("persian")
            // A pending alarm from before the app update can still fire before reconciliation.
            val title = alert.optString("title",
                if (persian) "یادآوری دانشگاهی" else "CampusLife reminder")
            val body = alert.optString("body",
                if (persian) "برای مشاهده فعالیت، اعلان را باز کنید." else "Open to view the activity.")
            notifications(context).notify(key, NOTIFICATION_ID, builder
                .setSmallIcon(android.R.drawable.ic_popup_reminder)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setVisibility(Notification.VISIBILITY_PRIVATE)
                .setContentIntent(launch)
                .setAutoCancel(true)
                .build())
        }
    }
}
