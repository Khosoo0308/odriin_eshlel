package com.example.odriin_eshlel

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONArray
import java.time.LocalDate

class DailyQuoteWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, widgetIds: IntArray) {
        manager.updateAppWidget(widgetIds, render(context))
    }

    companion object {
        private const val PREFERENCES = "daily_quote_widget"
        private const val QUOTES = "quotes"

        fun sync(context: Context, quotes: String) {
            context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
                .edit().putString(QUOTES, quotes).apply()
            val manager = AppWidgetManager.getInstance(context)
            val provider = ComponentName(context, DailyQuoteWidget::class.java)
            val widgetIds = manager.getAppWidgetIds(provider)
            if (widgetIds.isNotEmpty()) {
                manager.updateAppWidget(widgetIds, render(context))
            }
        }

        private fun render(context: Context): RemoteViews {
            val saved = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
                .getString(QUOTES, "[]")
            val quotes = JSONArray(saved ?: "[]")
            val quote = if (quotes.length() > 0) {
                // Match Dart's daily quote index based on the local calendar date.
                val index = Math.floorMod(LocalDate.now().toEpochDay(), quotes.length().toLong())
                quotes.getJSONObject(index.toInt())
            } else {
                null
            }
            val openApp = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
            )
            return RemoteViews(context.packageName, R.layout.daily_quote_widget).apply {
                setTextViewText(
                    R.id.widget_quote,
                    quote?.getString("text") ?: context.getString(R.string.quote_widget_open_app)
                )
                setTextViewText(R.id.widget_author, quote?.getString("author").orEmpty())
                setOnClickPendingIntent(android.R.id.background, openApp)
            }
        }
    }
}
