package id.simpul.simpul

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Window brightness only (FR-CRD-04): no permission and no system setting changes.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.simpul.simpul/brightness")
            .setMethodCallHandler { call, result ->
                val level = when (call.method) {
                    "setMax" -> WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_FULL
                    "restore" -> WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE
                    else -> null
                }
                if (level == null) {
                    result.notImplemented()
                } else {
                    window.attributes = window.attributes.also { it.screenBrightness = level }
                    result.success(null)
                }
            }
    }
}
