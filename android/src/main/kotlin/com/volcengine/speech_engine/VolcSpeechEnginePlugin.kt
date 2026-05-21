package com.volcengine.speech_engine

import android.content.Context
import androidx.annotation.NonNull
import com.bytedance.speech.speechengine.SpeechEngine
import com.bytedance.speech.speechengine.SpeechEngineDefines
import com.bytedance.speech.speechengine.SpeechEngineGenerator
import com.bytedance.speech.speechengine.SpeechEngineListener
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Flutter plugin bridge for Volcengine Speech Engine Android SDK.
 *
 * This plugin provides MethodChannel and EventChannel interfaces to
 * expose the native SpeechEngine API to Dart code.
 */
class VolcSpeechEnginePlugin : FlutterPlugin, MethodCallHandler, ActivityAware {

    companion object {
        private const val METHOD_CHANNEL = "com.volcengine.speech_engine/methods"
        private const val EVENT_CHANNEL = "com.volcengine.speech_engine/events"
    }

    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var eventSink: EventChannel.EventSink? = null

    private var applicationContext: Context? = null
    private var engine: SpeechEngine? = null
    private var isInitialized = AtomicBoolean(false)

    // ---------------------------------------------------------------
    // FlutterPlugin
    // ---------------------------------------------------------------

    override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL)
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL)
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })

        applicationContext = binding.applicationContext
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        destroyEngineInternal()
        applicationContext = null
    }

    // ---------------------------------------------------------------
    // ActivityAware
    // ---------------------------------------------------------------

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        // Activity attached - context available via binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        // Configuration changed
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        // Reattached after config change
    }

    override fun onDetachedFromActivity() {
        // Activity detached
    }

    // ---------------------------------------------------------------
    // MethodCallHandler
    // ---------------------------------------------------------------

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "prepareEnvironment" -> handlePrepareEnvironment(result)
            "createEngine" -> handleCreateEngine(result)
            "setOptions" -> handleSetOptions(call, result)
            "initEngine" -> handleInitEngine(result)
            "sendDirective" -> handleSendDirective(call, result)
            "feedAudio" -> handleFeedAudio(call, result)
            "destroyEngine" -> handleDestroyEngine(result)
            else -> result.notImplemented()
        }
    }

    // ---------------------------------------------------------------
    // Method Handlers
    // ---------------------------------------------------------------

    private fun handlePrepareEnvironment(result: Result) {
        try {
            val context = applicationContext
                ?: return result.error("NO_CONTEXT", "Application context not available", null)

            SpeechEngineGenerator.PrepareEnvironment(context, null)
            result.success(null)
        } catch (e: Exception) {
            result.error("PREPARE_ERROR", e.message, e.stackTraceToString())
        }
    }

    private fun handleCreateEngine(result: Result) {
        try {
            if (engine != null) {
                return result.error(
                    "ENGINE_EXISTS",
                    "Engine already created. Destroy first.",
                    null
                )
            }
            engine = SpeechEngineGenerator.getInstance()
            engine?.createEngine()
            result.success(null)
        } catch (e: Exception) {
            result.error("CREATE_ERROR", e.message, e.stackTraceToString())
        }
    }

    private fun handleSetOptions(call: MethodCall, result: Result) {
        try {
            val options = call.arguments<Map<String, Any>>()
                ?: return result.error("INVALID_ARGS", "Options map is null", null)

            val eng = engine ?: return result.error("NO_ENGINE", "Engine not created", null)

            options.forEach { (key, value) ->
                when (value) {
                    is String -> eng.setOptionString(key, value)
                    is Int -> eng.setOptionInt(key, value)
                    is Boolean -> eng.setOptionBoolean(key, value)
                    is Long -> eng.setOptionInt(key, value.toInt())
                    is Double -> eng.setOptionInt(key, value.toInt())
                    else -> {
                        // Skip unsupported types or convert to string
                        eng.setOptionString(key, value.toString())
                    }
                }
            }

            result.success(null)
        } catch (e: Exception) {
            result.error("SET_OPTIONS_ERROR", e.message, e.stackTraceToString())
        }
    }

    private fun handleInitEngine(result: Result) {
        try {
            val eng = engine ?: return result.error("NO_ENGINE", "Engine not created", null)
            val context = applicationContext
                ?: return result.error("NO_CONTEXT", "Application context not available", null)

            val ret = eng.initEngine()
            if (ret != SpeechEngineDefines.ERR_NO_ERROR) {
                return result.success(ret)
            }

            eng.setContext(context)
            eng.setListener(object : SpeechEngineListener {
                override fun onSpeechMessage(type: Int, data: ByteArray?, len: Int) {
                    val safeData = data?.copyOf(len) ?: ByteArray(0)
                    val eventMap = mapOf(
                        "type" to type,
                        "data" to safeData.toList()
                    )
                    // Post to main thread for EventChannel
                    eventSink?.success(eventMap)
                }
            })

            isInitialized.set(true)
            result.success(ret)
        } catch (e: Exception) {
            result.error("INIT_ERROR", e.message, e.stackTraceToString())
        }
    }

    private fun handleSendDirective(call: MethodCall, result: Result) {
        try {
            val directive = call.argument<String>("directive")
                ?: return result.error("INVALID_ARGS", "Directive is null", null)
            val params = call.argument<String>("params") ?: ""

            val eng = engine ?: return result.error("NO_ENGINE", "Engine not created", null)

            val ret = eng.sendDirective(directive, params)
            result.success(ret)
        } catch (e: Exception) {
            result.error("DIRECTIVE_ERROR", e.message, e.stackTraceToString())
        }
    }

    private fun handleFeedAudio(call: MethodCall, result: Result) {
        try {
            val buffer = call.argument<ByteArray>("buffer")
                ?: return result.error("INVALID_ARGS", "Buffer is null", null)

            val eng = engine ?: return result.error("NO_ENGINE", "Engine not created", null)

            val ret = eng.feedAudio(buffer, buffer.size)
            result.success(ret)
        } catch (e: Exception) {
            result.error("FEED_AUDIO_ERROR", e.message, e.stackTraceToString())
        }
    }

    private fun handleDestroyEngine(result: Result) {
        destroyEngineInternal()
        result.success(null)
    }

    // ---------------------------------------------------------------
    // Internal
    // ---------------------------------------------------------------

    private fun destroyEngineInternal() {
        try {
            isInitialized.set(false)
            engine?.destroyEngine()
        } catch (_: Exception) {
            // Ignore cleanup errors
        } finally {
            engine = null
            eventSink = null
        }
    }
}
