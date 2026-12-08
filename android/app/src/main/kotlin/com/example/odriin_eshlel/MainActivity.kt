package com.example.odriin_eshlel

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "odriin_eshlel/quote_widget")
            .setMethodCallHandler { call, result ->
                if (call.method == "syncQuotes" && call.arguments is String) {
                    DailyQuoteWidget.sync(applicationContext, call.arguments as String)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }
}
