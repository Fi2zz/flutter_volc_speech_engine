import 'dart:async';
import 'dart:typed_data';

import 'package:meta/meta.dart' show visibleForTesting;

import 'exceptions/speech_engine_exception.dart';
import 'models/chat_rag_text_config.dart';
import 'models/chat_text_query_config.dart';
import 'models/chat_tts_text_config.dart';
import 'models/say_hello_config.dart';
import 'models/speech_config.dart';
import 'models/speech_message.dart';
import 'models/start_session_config.dart';
import 'models/update_config.dart';
import 'speech_engine_defines.dart';
import 'speech_engine_listener.dart';
import 'volc_speech_engine_platform.dart';

/// The main interface for Volcengine Speech Dialog Engine.
///
/// This class provides a type-safe, async Dart API over the native
/// Android/iOS speech engine SDK. It handles all MethodChannel
/// communication and converts native events to structured Dart objects.
///
/// ## Usage
///
/// ```dart
/// // 1. Create engine
/// final engine = SpeechEngine();
///
/// // 2. Set up listener
/// engine.setListener(MyListener());
///
/// // 3. Initialize
/// final config = SpeechConfig(appId: '...', appKey: '...', token: '...', uid: '...');
/// await engine.initialize(config);
///
/// // 4. Start session
/// await engine.startSession(StartSessionConfig(botName: '豆包'));
/// ```
class SpeechEngine {
  SpeechEngine._internal();

  static SpeechEngine? _instance;

  /// Gets the singleton instance of the speech engine.
  ///
  /// Returns the existing instance if one has been created,
  /// or creates a new one otherwise.
  factory SpeechEngine() {
    _instance ??= SpeechEngine._internal();
    return _instance!;
  }

  /// Checks whether an engine instance already exists.
  static bool get hasInstance => _instance != null;

  /// Resets the singleton (for testing purposes).
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  final VolcSpeechEnginePlatform _platform = VolcSpeechEnginePlatform.instance;

  SpeechEngineListener? _listener;
  StreamSubscription<Map<dynamic, dynamic>>? _eventSubscription;

  bool _isEngineCreated = false;
  bool _isInitialized = false;
  bool _isRunning = false;

  // ---------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------

  /// Whether the engine instance has been created.
  bool get isEngineCreated => _isEngineCreated;

  /// Whether the engine has been initialized successfully.
  bool get isInitialized => _isInitialized;

  /// Whether the engine is currently running (session active).
  bool get isRunning => _isRunning;

  /// Creates the native engine instance.
  ///
  /// Must be called after [prepareEnvironment] and before [initialize].
  ///
  /// Throws [InvalidEngineStateException] if called multiple times
  /// without destroying first.
  Future<void> createEngine() async {
    if (_isEngineCreated) {
      throw const InvalidEngineStateException(
        'Engine already created. Call destroyEngine() first.',
      );
    }
    await _platform.createEngine();
    _isEngineCreated = true;
  }

  /// Initializes the engine with the given configuration.
  ///
  /// Applies all config options, initializes the engine, and starts
  /// listening for native events.
  ///
  /// Returns normally on success. Throws [SpeechEngineException] on failure.
  ///
  /// Must call [createEngine] before this method.
  Future<void> initialize(SpeechConfig config) async {
    if (!_isEngineCreated) {
      throw const InvalidEngineStateException(
        'Engine not created. Call createEngine() first.',
      );
    }
    if (_isInitialized) {
      throw const InvalidEngineStateException(
        'Engine already initialized. Call destroyEngine() first.',
      );
    }

    // Apply all configuration options
    await _platform.setOptions(config.toNativeMap());

    // Initialize engine
    final int result = await _platform.initEngine();
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to initialize speech engine',
      );
    }

    _isInitialized = true;

    // Start listening to native events
    _startListening();
  }

  /// Sets the callback listener for engine events.
  ///
  /// [listener] receives all [SpeechMessage] events from the engine.
  /// Set to null to remove listener.
  void setListener(SpeechEngineListener? listener) {
    _listener = listener;
  }

  /// Destroys the engine instance and releases all resources.
  ///
  /// This internally performs a synchronous stop. Do NOT call from
  /// within a callback listener.
  ///
  /// After calling this method, the engine instance is invalid and
  /// a new one must be created via [createEngine].
  Future<void> destroyEngine() async {
    _isRunning = false;
    _isInitialized = false;
    _isEngineCreated = false;
    await _eventSubscription?.cancel();
    _eventSubscription = null;
    _listener = null;
    await _platform.destroyEngine();
    resetInstance();
  }

  // ---------------------------------------------------------------
  // Directives
  // ---------------------------------------------------------------

  /// Starts a dialog session.
  ///
  /// [config] specifies bot name, voice, and other session parameters.
  ///
  /// Throws [SpeechEngineException] if the engine fails to start.
  Future<void> startSession(StartSessionConfig config) async {
    _assertReady();

    // Always stop first to avoid async thread issues
    await _platform.sendDirective(
      SpeechEngineDefines.directiveSyncStopEngine,
      '',
    );

    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveStartEngine,
      config.toJsonString(),
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to start engine session',
      );
    }
    _isRunning = true;
  }

  /// Plays a greeting message.
  ///
  /// [config] contains the greeting text content.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> sayHello(SayHelloConfig config) async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveEventSayHello,
      config.toJsonString(),
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to say hello',
      );
    }
  }

  /// Sends a custom TTS text for the assistant to speak.
  ///
  /// Only available in [SpeechEngineDefines.dialogWorkModeDelegateChatTtsText]
  /// mode. Supports streaming via the start/end flags in [config].
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> sendChatTtsText(ChatTtsTextConfig config) async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveDialogChatTtsText,
      config.toJsonString(),
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to send chat TTS text',
      );
    }
  }

  /// Signals to use client-triggered TTS for the current dialog round.
  ///
  /// Only available in [SpeechEngineDefines.dialogWorkModeDelegateChatTtsText]
  /// mode. Call this after receiving [AsrStartMessage] to indicate that
  /// TTS will be provided via [sendChatTtsText] or [sayHello].
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> useClientTriggerTts() async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveDialogUseClientTriggerTts,
      '',
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to set client trigger TTS',
      );
    }
  }

  /// Signals to use server-triggered (auto-generated) TTS for the
  /// current dialog round.
  ///
  /// Only available in [SpeechEngineDefines.dialogWorkModeDelegateChatTtsText]
  /// mode. Call this after receiving [AsrStartMessage] to let the
  /// server automatically generate TTS responses.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> useServerTriggerTts() async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveDialogUseServerTriggerTts,
      '',
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to set server trigger TTS',
      );
    }
  }

  /// Sends a text query (non-voice input).
  ///
  /// This allows triggering voice responses via text input instead
  /// of speaking.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> sendTextQuery(ChatTextQueryConfig config) async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveEventChatTextQuery,
      config.toJsonString(),
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to send text query',
      );
    }
  }

  /// Sends a RAG (Retrieval-Augmented Generation) query.
  ///
  /// The model will summarize and rephrase the provided documents
  /// into spoken audio output.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> sendRagQuery(ChatRagTextConfig config) async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveEventChatRagText,
      config.toJsonString(),
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to send RAG query',
      );
    }
  }

  /// Interrupts the current playback and recognition.
  ///
  /// Use this to implement a client-side barge-in feature.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> clientInterrupt() async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveEventClientInterrupt,
      '{}',
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to send client interrupt',
      );
    }
  }

  /// Updates configuration during an active session.
  ///
  /// [config] contains the parameters to update (e.g., bot name).
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> updateConfig(UpdateConfig config) async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveEventUpdateConfig,
      config.toJsonString(),
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to update config',
      );
    }
  }

  /// Pauses the audio player.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> pausePlayer() async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directivePausePlayer,
      '',
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to pause player',
      );
    }
  }

  /// Resumes the audio player.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> resumePlayer() async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveResumePlayer,
      '',
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to resume player',
      );
    }
  }

  /// Pauses the microphone recorder.
  ///
  /// This also interrupts the current ASR task.
  /// Requires 'dialog.extra.input_mode' set to 'keep_alive' when
  /// starting the session.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> pauseRecorder() async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directivePauseRecorder,
      '',
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to pause recorder',
      );
    }
  }

  /// Resumes the microphone recorder.
  ///
  /// Throws [SpeechEngineException] on failure.
  Future<void> resumeRecorder() async {
    _assertReady();
    final int result = await _platform.sendDirective(
      SpeechEngineDefines.directiveResumeRecorder,
      '',
    );
    if (result != SpeechEngineDefines.errNoError) {
      throw SpeechEngineException(
        code: result,
        message: 'Failed to resume recorder',
      );
    }
  }

  /// Synchronously stops the engine.
  ///
  /// Blocks until all callbacks complete. Do NOT call from within
  /// a callback listener.
  ///
  /// After stopping, [EngineStopMessage] is guaranteed to be delivered
  /// as the final message.
  Future<void> stopEngine() async {
    _assertReady();
    _isRunning = false;
    await _platform.sendDirective(
      SpeechEngineDefines.directiveSyncStopEngine,
      '',
    );
  }

  // ---------------------------------------------------------------
  // Custom Audio Input
  // ---------------------------------------------------------------

  /// Feeds custom PCM audio data into the engine.
  ///
  /// Only valid when [SpeechConfig.recorderType] is set to
  /// [SpeechEngineDefines.recorderTypeStream].
  ///
  /// [buffer] must be PCM 16-bit audio. Preferred format:
  /// - Sample rate: 16kHz
  /// - Channels: 1 (mono)
  ///
  /// If sample rate != 16kHz or channels != 1, enable the internal
  /// resampler in [SpeechConfig].
  ///
  /// Returns the native SDK result code (0 for success).
  Future<int> feedAudio(Uint8List buffer) async {
    _assertReady();
    return _platform.feedAudio(buffer);
  }

  // ---------------------------------------------------------------
  // Internal
  // ---------------------------------------------------------------

  void _assertReady() {
    if (!_isEngineCreated) {
      throw const InvalidEngineStateException(
        'Engine not created. Call createEngine() first.',
      );
    }
    if (!_isInitialized) {
      throw const InvalidEngineStateException(
        'Engine not initialized. Call initialize() first.',
      );
    }
  }

  void _startListening() {
    _eventSubscription = _platform.eventStream.listen(
      (Map<dynamic, dynamic> event) {
        final int type = event['type'] as int;
        final Uint8List? data = event['data'] != null
            ? Uint8List.fromList((event['data'] as List<dynamic>).cast<int>())
            : null;

        final message = SpeechMessage.fromNative(type, data);

        // Update state based on lifecycle messages
        if (message is EngineStartMessage) {
          _isRunning = true;
        } else if (message is EngineStopMessage) {
          _isRunning = false;
        }

        _listener?.onMessage(message);
      },
      onError: (Object error) {
        _listener?.onMessage(
          EngineErrorMessage(
            errorCode: -1,
            errorMessage: 'Event stream error: $error',
          ),
        );
      },
    );
  }
}
