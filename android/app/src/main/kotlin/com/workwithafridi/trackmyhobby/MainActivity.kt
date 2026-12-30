package com.workwithafridi.trackmyhobby

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sync" -> {
                        val json = call.arguments as? String
                        if (json == null) {
                            result.error("bad_payload", "Expected a JSON string.", null)
                        } else {
                            WidgetStore.save(this, json)
                            WidgetUpdater.updateAll(this)
                            result.success(null)
                        }
                    }
                    "pin" -> {
                        val manager = AppWidgetManager.getInstance(this)
                        if (Build.VERSION.SDK_INT >= 26 && manager.isRequestPinAppWidgetSupported) {
                            val provider = if (call.arguments == "month") {
                                MonthWidgetProvider::class.java
                            } else {
                                OverviewWidgetProvider::class.java
                            }
                            result.success(
                                manager.requestPinAppWidget(ComponentName(this, provider), null, null),
                            )
                        } else {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private companion object {
        const val CHANNEL = "com.workwithafridi.trackmyhobby/widgets"
    }
}
