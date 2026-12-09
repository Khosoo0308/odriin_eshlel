package com.example.odriin_eshlel

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate

internal object DailyQuoteData {
    private const val PREFERENCES = "daily_quote_widget"
    private const val QUOTES = "quotes"

    fun save(context: Context, quotes: String) {
        context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .edit().putString(QUOTES, quotes).apply()
    }

    fun today(context: Context): JSONObject? {
        val saved = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
            .getString(QUOTES, null) ?: return null
        val quotes = JSONArray(saved)
        if (quotes.length() == 0) return null

        // Match Dart's quoteOfDay index using the local calendar date.
        val index = Math.floorMod(LocalDate.now().toEpochDay(), quotes.length().toLong())
        return quotes.getJSONObject(index.toInt())
    }
}
