package com.example.odriin_eshlel

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import java.time.LocalTime
import java.time.ZonedDateTime

class DailyQuoteReminder : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        scheduleNext(context)
        val settings = preferences(context)
        if (intent.action == REMIND && settings.getInt(WEEKDAYS, 0) != 0) {
            showQuote(context)
        }
    }

    companion object {
        private const val REMIND = "odriin_eshlel.DAILY_QUOTE_REMINDER"
        private const val MINUTES = "minutes"
        private const val WEEKDAYS = "weekdays"
        private const val CHANNEL = "daily_quote"
        private const val NOTIFICATION_ID = 100

        fun configure(context: Context, minutes: Int, weekdays: Int) {
            val prefs = preferences(context)
            val existing = pendingAlarm(context, PendingIntent.FLAG_NO_CREATE)
            if (existing != null && prefs.getInt(MINUTES, -1) == minutes &&
                prefs.getInt(WEEKDAYS, 0) == weekdays
            ) return

            prefs.edit().putInt(MINUTES, minutes).putInt(WEEKDAYS, weekdays).apply()
            scheduleNext(context)
        }

        private fun preferences(context: Context) =
            context.getSharedPreferences("daily_quote_reminder", Context.MODE_PRIVATE)

        private fun pendingAlarm(context: Context, flags: Int): PendingIntent? =
            PendingIntent.getBroadcast(
                context, 0, Intent(context, DailyQuoteReminder::class.java).setAction(REMIND),
                PendingIntent.FLAG_IMMUTABLE or flags
            )

        private fun scheduleNext(context: Context) {
            val alarms = context.getSystemService(AlarmManager::class.java)
            pendingAlarm(context, PendingIntent.FLAG_NO_CREATE)?.let { pending ->
                alarms.cancel(pending)
                pending.cancel()
            }
            val prefs = preferences(context)
            val weekdays = prefs.getInt(WEEKDAYS, 0)
            if (weekdays == 0) return

            val now = ZonedDateTime.now()
            val time = LocalTime.ofSecondOfDay(prefs.getInt(MINUTES, 480) * 60L)
            for (offset in 0L..7L) {
                val date = now.toLocalDate().plusDays(offset)
                val at = date.atTime(time).atZone(now.zone)
                val day = 1 shl (date.dayOfWeek.value - 1)
                if ((weekdays and day) != 0 && at.isAfter(now)) {
                    val alarm = checkNotNull(pendingAlarm(context, 0))
                    alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at.toInstant().toEpochMilli(), alarm)
                    return
                }
            }
        }

        private fun showQuote(context: Context) {
            val manager = context.getSystemService(NotificationManager::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                manager.createNotificationChannel(NotificationChannel(
                    CHANNEL, context.getString(R.string.quote_reminder_channel),
                    NotificationManager.IMPORTANCE_DEFAULT
                ))
            }
            val quote = DailyQuoteData.today(context)
            val body = quote?.let { "${it.getString("text")}\n— ${it.getString("author")}" }
                ?: context.getString(R.string.quote_reminder_fallback)
            val openApp = PendingIntent.getActivity(
                context, NOTIFICATION_ID, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_IMMUTABLE
            )
            val notification = NotificationCompat.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_quote_notification)
                .setContentTitle(context.getString(R.string.quote_widget_title))
                .setContentText(body)
                .setStyle(NotificationCompat.BigTextStyle().bigText(body))
                .setContentIntent(openApp)
                .setAutoCancel(true)
                .build()
            manager.notify(NOTIFICATION_ID, notification)
        }
    }
}
