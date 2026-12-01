package com.bco.random_name

import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            window.setFlags(
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS
            )
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.bco.random_name/device_info"
        ).setMethodCallHandler { call, result ->
            if (call.method == "getDeviceInfo") {
                result.success(
                    mapOf(
                        "platform" to "Android",
                        "version" to (Build.VERSION.RELEASE ?: "unknown")
                    )
                )
            } else {
                result.notImplemented()
            }
        }
    }
}