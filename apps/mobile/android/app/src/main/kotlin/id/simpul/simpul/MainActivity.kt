package id.simpul.simpul

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.media.AudioAttributes
import android.media.SoundPool
import android.os.Build
import android.speech.RecognizerIntent
import android.view.WindowManager
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException

class MainActivity : FlutterActivity() {
    private var speechResult: MethodChannel.Result? = null

    // Loaded sounds by asset, and the rate each waits to be played at while it loads.
    private val sounds = mutableMapOf<String, Int>()
    private val waiting = mutableMapOf<Int, Float>()
    private val ready = mutableSetOf<Int>()
    private var soundPool: SoundPool? = null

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
                    "listen" -> listen(call.argument("languages") ?: listOf("id-ID"), call.argument("names") ?: listOf(), result)
                    else -> result.notImplemented()
                }
            }
        // Short sounds of the app's own (ADR-0058).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.simpul.simpul/sound")
            .setMethodCallHandler { call, result ->
                val asset = call.argument<String>("asset")
                when (call.method) {
                    "prepare" -> asset?.let(::sound)
                    "play" -> asset?.let(::sound)?.let { play(it, call.argument<Double>("rate")?.toFloat() ?: 1f) }
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                result.success(null)
            }
    }

    // As a system sound, so a phone on silent or vibrate stays silent.
    private fun pool() = soundPool ?: SoundPool.Builder()
        .setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build(),
        )
        .build()
        .also {
            it.setOnLoadCompleteListener { pool, id, status ->
                val rate = waiting.remove(id)
                if (status == 0) {
                    ready += id
                    if (rate != null) pool.play(id, 1f, 1f, 1, 0, rate)
                }
            }
            soundPool = it
        }

    private fun sound(asset: String): Int? = sounds[asset] ?: try {
        val key = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(asset)
        assets.openFd(key).use { pool().load(it, 1) }.also { sounds[asset] = it }
    } catch (e: IOException) {
        null
    }

    private fun play(id: Int, rate: Float) {
        if (id in ready) pool().play(id, 1f, 1f, 1, 0, rate) else waiting[id] = rate
    }

    override fun onDestroy() {
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }

    private fun speechIntent() = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)

    private fun listen(languages: List<String>, names: List<String>, result: MethodChannel.Result) {
        if (speechResult != null) {
            result.error("busy", null, null)
            return
        }
        val intent = speechIntent()
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE, languages.first())
            .putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 5)
        // Newer phones expect names and may change language within a sentence (ADR-0076); others ignore it.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.putStringArrayListExtra(RecognizerIntent.EXTRA_BIASING_STRINGS, ArrayList(names))
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            intent
                .putExtra(RecognizerIntent.EXTRA_ENABLE_LANGUAGE_SWITCH, RecognizerIntent.LANGUAGE_SWITCH_BALANCED)
                .putStringArrayListExtra(
                    RecognizerIntent.EXTRA_LANGUAGE_SWITCH_ALLOWED_LANGUAGES,
                    ArrayList(languages),
                )
        }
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
                result.success(data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS))
            Activity.RESULT_CANCELED, RecognizerIntent.RESULT_NO_MATCH -> result.success(null)
            else -> result.error("failed", null, null)
        }
    }

    private companion object {
        const val SPEECH_REQUEST = 4731
    }
}
