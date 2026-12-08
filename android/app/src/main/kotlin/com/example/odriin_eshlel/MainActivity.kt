package com.example.odriin_eshlel

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "odriin_eshlel/daily_quote")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "syncQuotes" -> {
                        DailyQuoteData.save(applicationContext, call.arguments<String>()!!)
                        DailyQuoteWidget.refresh(applicationContext)
                        result.success(null)
                    }
                    "syncReminder" -> {
                        DailyQuoteReminder.configure(
                            applicationContext,
                            call.argument<Int>("minutes")!!,
                            call.argument<Int>("weekdays")!!
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
