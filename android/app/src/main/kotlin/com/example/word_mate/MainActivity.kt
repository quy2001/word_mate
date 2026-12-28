package com.example.word_mate

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var action: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Mở lại từ danh sách app gần đây thì không làm lại việc của lần chạm cũ
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !fromHistory) action = WidgetStore.actionOf(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        action = WidgetStore.actionOf(intent) ?: return
        channel?.invokeMethod("onAction", null)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "word_mate/home_widget").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "directory" -> result.success(WidgetStore.directory(this@MainActivity).path)
                        "update" -> {
                            WidgetStore.save(this@MainActivity, call.arguments as String)
                            HomeWidget.refreshAll(this@MainActivity)
                            result.success(null)
                        }
                        "takeAction" -> {
                            result.success(action)
                            action = null
                        }
                        "canPin" -> result.success(HomeWidget.canPin(this@MainActivity))
                        "pin" -> {
                            HomeWidget.pin(this@MainActivity, call.arguments as String)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("home_widget", e.message, null)
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
