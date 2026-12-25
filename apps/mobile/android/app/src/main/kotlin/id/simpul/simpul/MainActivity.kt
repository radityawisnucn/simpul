package id.simpul.simpul

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.speech.RecognizerIntent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var speechResult: MethodChannel.Result? = null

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
        // The system's recogniser dialog (ADR-0031): it records, so the app needs no microphone permission.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.simpul.simpul/speech")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "available" -> result.success(speechIntent().resolveActivity(packageManager) != null)
                    "listen" -> listen(call.arguments as? String, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun speechIntent() = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)

    private fun listen(language: String?, result: MethodChannel.Result) {
        if (speechResult != null) {
            result.error("busy", null, null)
            return
        }
        val intent = speechIntent()
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, language)
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
        speechResult = result
        try {
            startActivityForResult(intent, SPEECH_REQUEST)
        } catch (e: ActivityNotFoundException) {
            speechResult = null
            result.error("unavailable", null, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != SPEECH_REQUEST) return
        val result = speechResult ?: return
        speechResult = null
        when (resultCode) {
            Activity.RESULT_OK ->
                result.success(data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull())
            Activity.RESULT_CANCELED, RecognizerIntent.RESULT_NO_MATCH -> result.success(null)
            else -> result.error("failed", null, null)
        }
    }

    private companion object {
        const val SPEECH_REQUEST = 4731
    }
}
