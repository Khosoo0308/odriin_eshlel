package com.example.odriin_eshlel

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class DailyQuoteWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, widgetIds: IntArray) {
        manager.updateAppWidget(widgetIds, render(context))
    }

    companion object {
        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val provider = ComponentName(context, DailyQuoteWidget::class.java)
            val widgetIds = manager.getAppWidgetIds(provider)
            if (widgetIds.isNotEmpty()) {
                manager.updateAppWidget(widgetIds, render(context))
            }
        }

        private fun render(context: Context): RemoteViews {
            val quote = DailyQuoteData.today(context)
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
