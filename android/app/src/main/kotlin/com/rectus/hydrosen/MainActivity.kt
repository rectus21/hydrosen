package com.rectus.hydrosen

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Only the launcher's immutable PendingIntent can invoke this private activity.
class WidgetAddActivity : Activity() {
    override fun onCreate(state: Bundle?) {
        super.onCreate(state)
        if (state == null) {
            getSharedPreferences("widget", MODE_PRIVATE).edit()
                .putLong("pending", System.currentTimeMillis()).commit()
            startActivity(Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_NEW_TASK
            })
        }
        finish()
    }
}

class MainActivity : FlutterActivity() {
    private var widgetChannel: MethodChannel? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        widgetChannel = MethodChannel(engine.dartExecutor.binaryMessenger, "com.rectus.hydrosen/widget")
        widgetChannel?.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "publish" -> {
                        HydroWidget.publish(this, call.arguments as Map<*, *>)
                        result.success(null)
                    }
                    "take" -> {
                        val prefs = getSharedPreferences("widget", MODE_PRIVATE)
                        val stamp = prefs.getLong("pending", 0L)
                        val fresh = System.currentTimeMillis() - stamp in 0L..120000L
                        result.success(stamp != 0L && prefs.edit().remove("pending").commit() && fresh)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("widget", e.message, null)
            }
        }
    }

    override fun onResume() {
        super.onResume()
        widgetChannel?.invokeMethod("pending", null)
    }

    override fun cleanUpFlutterEngine(engine: FlutterEngine) {
        widgetChannel?.setMethodCallHandler(null)
        widgetChannel = null
        super.cleanUpFlutterEngine(engine)
    }
}
