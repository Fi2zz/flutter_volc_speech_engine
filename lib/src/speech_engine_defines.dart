/// Constants definitions for Volcengine Speech Engine Dialog SDK.
///
/// This class mirrors [SpeechEngineDefines] from the Android SDK,
/// providing all parameter keys, directive types, message types,
/// error codes, and configuration values as type-safe Dart constants.
class SpeechEngineDefines {
  SpeechEngineDefines._();

  // ============================================================
  // Error Codes
  // ============================================================

  /// Success - no error.
  static const int errNoError = 0;

  // ============================================================
  // Engine Names
  // ============================================================

  /// Dialog engine identifier.
  static const String dialogEngine = 'dialog';

  // ============================================================
  // Log Levels
  // ============================================================

  /// Trace log level (lowest, for development).
  static const String logLevelTrace = 'trace';

  /// Warn log level (for production).
  static const String logLevelWarn = 'warn';

  /// Error log level.
  static const String logLevelError = 'error';

  // ============================================================
  // String Parameter Keys
  // ============================================================

  /// Engine name (required).
  static const String paramsKeyEngineNameString = 'engine_name';

  /// Debug/log file directory path (optional).
  /// SDK creates 'speech_sdk.log' under this directory.
  static const String paramsKeyDebugPathString = 'debug_path';

  /// Log level string (optional).
  /// Use [logLevelTrace] for dev, [logLevelWarn] for production.
  static const String paramsKeyLogLevelString = 'log_level';

  /// Application ID (required).
  static const String paramsKeyAppIdString = 'app_id';

  /// Application Key (required).
  static const String paramsKeyAppKeyString = 'app_key';

  /// Access Token (required).
  static const String paramsKeyAppTokenString = 'app_token';

  /// Resource ID (required).
  /// Set to 'volc.speech.dialog' for dialog service.
  static const String paramsKeyResourceIdString = 'resource_id';

  /// User ID (required).
  /// Used for troubleshooting; provide a fixed string if unavailable.
  static const String paramsKeyUidString = 'uid';

  /// Dialog WebSocket service address (required).
  /// Default: 'wss://openspeech.bytedance.com'
  static const String paramsKeyDialogAddressString = 'dialog_address';

  /// Dialog service URI path (required).
  /// Default: '/api/v3/realtime/dialogue'
  static const String paramsKeyDialogUriString = 'dialog_uri';

  /// AEC model file path (optional but required if AEC enabled).
  /// Path must include filename, e.g., '/xxx/xxx/aec.model'
  static const String paramsKeyAecModelPathString = 'aec_model_path';

  /// Audio source type (optional).
  /// - [recorderTypeRecorder]: device microphone (default)
  /// - [recorderTypeStream]: custom audio input
  static const String paramsKeyRecorderTypeString = 'recorder_type';

  /// Recorder audio file save path (optional).
  /// If non-empty, SDK saves recording as WAV file under this directory.
  static const String paramsKeyDialogRecorderPathString =
      'dialog_recorder_path';

  /// Player audio file save path (optional).
  /// If non-empty, SDK saves playback as WAV file under this directory.
  static const String paramsKeyDialogPlayerPathString = 'dialog_player_path';

  // ============================================================
  // Integer Parameter Keys
  // ============================================================

  /// Dialog work mode (optional).
  /// - [dialogWorkModeNormal]: normal mode (default)
  /// - [dialogWorkModeDelegateChatTtsText]: delegate TTS text mode
  static const String paramsKeyDialogWorkModeInt = 'dialog_work_mode';

  /// Custom audio sample rate (optional).
  /// Used when enabling internal resampler.
  static const String paramsKeyCustomSampleRateInt = 'custom_sample_rate';

  /// Custom audio channel count (optional).
  /// Used when enabling internal resampler.
  static const String paramsKeyCustomChannelInt = 'custom_channel';

  // ============================================================
  // Boolean Parameter Keys
  // ============================================================

  /// Whether to enable AEC (Acoustic Echo Cancellation).
  /// Default: false. Must enable when using both recorder and player.
  static const String paramsKeyEnableAecBool = 'enable_aec';

  /// Whether to enable internal resampler.
  /// Default: false. Enable when input sample rate != 16k or channels != 1.
  static const String paramsKeyEnableResamplerBool = 'enable_resampler';

  /// Whether to enable player (audio output).
  /// Default: true. Set to false for custom audio output.
  static const String paramsKeyDialogEnablePlayerBool =
      'dialog_enable_player';

  /// Whether to enable player audio data callback.
  /// Default: false. Callback follows real-time playback progress (100ms chunks).
  static const String paramsKeyDialogEnablePlayerAudioCallbackBool =
      'dialog_enable_player_audio_callback';

  /// Whether to enable decoder audio data callback.
  /// Default: false. Callback fires immediately after decode (no playback wait).
  static const String paramsKeyDialogEnableDecoderAudioCallbackBool =
      'dialog_enable_decoder_audio_callback';

  /// Whether to enable recorder audio data callback.
  /// Default: false. Callback delivers audio via
  /// [messageTypeDialogRecorderAudio].
  static const String paramsKeyDialogEnableRecorderAudioCallbackBool =
      'dialog_enable_recorder_audio_callback';

  // ============================================================
  // Recorder Types
  // ============================================================

  /// Use device microphone for audio input (default).
  static const String recorderTypeRecorder = 'recorder';

  /// Use custom audio stream input via [feedAudio].
  static const String recorderTypeStream = 'stream';

  // ============================================================
  // Dialog Work Modes
  // ============================================================

  /// Normal dialog mode (default).
  static const int dialogWorkModeNormal = 0;

  /// Delegate chat TTS text mode.
  /// In this mode, you must trigger TTS manually via directives.
  static const int dialogWorkModeDelegateChatTtsText = 1;

  // ============================================================
  // Directives (sendDirective types)
  // ============================================================

  /// Synchronously stop the engine.
  /// Blocks until all callbacks complete; do NOT call from callback thread.
  static const String directiveSyncStopEngine = 'sync_stop_engine';

  /// Start the dialog engine.
  /// Parameters: JSON string with StartSession config.
  static const String directiveStartEngine = 'start_engine';

  /// Say hello (play greeting message).
  /// Parameters: JSON string with SayHello config.
  static const String directiveEventSayHello = 'say_hello';

  /// Send chat TTS text (custom reply).
  /// Only available in [dialogWorkModeDelegateChatTtsText] mode.
  /// Parameters: JSON string with ChatTTSText config.
  static const String directiveDialogChatTtsText = 'chat_tts_text';

  /// Use client-triggered TTS for current round.
  /// Only available in [dialogWorkModeDelegateChatTtsText] mode.
  static const String directiveDialogUseClientTriggerTts =
      'use_client_trigger_tts';

  /// Use server-triggered TTS for current round.
  /// Only available in [dialogWorkModeDelegateChatTtsText] mode.
  static const String directiveDialogUseServerTriggerTts =
      'use_server_trigger_tts';

  /// Send text query (non-voice input).
  /// Parameters: JSON string with ChatTextQuery config.
  static const String directiveEventChatTextQuery = 'chat_text_query';

  /// Send RAG (Retrieval-Augmented Generation) query.
  /// Parameters: JSON string with ChatRAGText config.
  static const String directiveEventChatRagText = 'chat_rag_text';

  /// Client interrupt - stop current playback/recognition.
  /// Parameters: empty JSON '{}'
  static const String directiveEventClientInterrupt = 'client_interrupt';

  /// Update configuration during active session.
  /// Parameters: JSON string with partial config.
  static const String directiveEventUpdateConfig = 'update_config';

  /// Pause audio player.
  static const String directivePausePlayer = 'pause_player';

  /// Resume audio player.
  static const String directiveResumePlayer = 'resume_player';

  /// Pause microphone recorder.
  /// Requires 'dialog.extra.input_mode' set to 'keep_alive' on start.
  static const String directivePauseRecorder = 'pause_recorder';

  /// Resume microphone recorder.
  static const String directiveResumeRecorder = 'resume_recorder';

  // ============================================================
  // Message Types (callback types from onSpeechMessage)
  // ============================================================

  /// Engine started successfully.
  static const int messageTypeEngineStart = 1000;

  /// Engine stopped. Guaranteed to be the last message after successful start.
  static const int messageTypeEngineStop = 1001;

  /// Engine error occurred.
  static const int messageTypeEngineError = 1002;

  /// ASR recognition started (user began speaking).
  static const int messageTypeDialogAsrInfo = 2000;

  /// ASR recognition result (intermediate/final transcript).
  static const int messageTypeDialogAsrResponse = 2001;

  /// ASR recognition ended (user stopped speaking).
  static const int messageTypeDialogAsrEnded = 2002;

  /// Chat response text (LLM output).
  static const int messageTypeDialogChatResponse = 2003;

  /// Chat response ended.
  static const int messageTypeDialogChatEnded = 2004;

  /// Player audio data callback (follows playback progress, ~100ms chunks).
  static const int messageTypePlayerAudioData = 3000;

  /// Decoder audio data callback (immediately after decode).
  static const int messageTypeDecoderAudioData = 3001;

  /// Recorder audio data callback (microphone input).
  static const int messageTypeDialogRecorderAudio = 3002;

  /// Audio codec type info (negotiated codec).
  static const int messageTypeAudioCodecType = 4000;

  /// Connection info (WebSocket connection status).
  static const int messageTypeConnectionInfo = 5000;
}
