import 'dart:convert';

import '../speech_engine_defines.dart';

/// Configuration for the Volcengine Speech Dialog Engine.
///
/// This class encapsulates all parameters needed to initialize and configure
/// the speech engine, including authentication, network settings, audio
/// processing options, and feature flags.
///
/// Example:
/// ```dart
/// final config = SpeechConfig(
///   appId: 'your-app-id',
///   appKey: 'your-app-key',
///   token: 'your-access-token',
///   uid: 'user-123',
/// );
/// ```
class SpeechConfig {
  // -------------------- Required Fields --------------------

  /// Application ID from Volcengine console.
  final String appId;

  /// Application Key from Volcengine console.
  final String appKey;

  /// Access Token for authentication.
  final String token;

  /// User ID for troubleshooting assistance.
  final String uid;

  // -------------------- Optional Fields --------------------

  /// Resource ID for the dialog service.
  ///
  /// Defaults to 'volc.speech.dialog'.
  final String resourceId;

  /// WebSocket service address.
  ///
  /// Defaults to 'wss://openspeech.bytedance.com'.
  final String dialogAddress;

  /// Service URI path.
  ///
  /// Defaults to '/api/v3/realtime/dialogue'.
  final String dialogUri;

  /// Local directory path for log files.
  ///
  /// SDK creates 'speech_sdk.log' under this directory.
  /// Empty string disables file logging. Set in development only.
  final String debugPath;

  /// Log level for SDK logging.
  ///
  /// Use [SpeechEngineDefines.logLevelTrace] for development
  /// and [SpeechEngineDefines.logLevelWarn] for production.
  final String logLevel;

  /// Whether to enable AEC (Acoustic Echo Cancellation).
  ///
  /// Must be enabled when both recording and playback are active.
  /// Defaults to false.
  final bool enableAec;

  /// File path to the AEC model (required if AEC is enabled).
  ///
  /// Path must include filename, e.g., '/assets/aec.model'.
  final String? aecModelPath;

  /// Audio input source type.
  ///
  /// - [SpeechEngineDefines.recorderTypeRecorder] - device microphone (default)
  /// - [SpeechEngineDefines.recorderTypeStream] - custom audio via [feedAudio]
  final String recorderType;

  /// Directory path to save recorder audio as WAV files.
  ///
  /// Empty string disables recording. Defaults to empty.
  final String recorderSavePath;

  /// Whether to enable recorder audio data callback.
  ///
  /// When enabled, microphone audio is delivered via
  /// [SpeechEngineDefines.messageTypeDialogRecorderAudio] callbacks.
  final bool enableRecorderAudioCallback;

  /// Whether to enable the audio player.
  ///
  /// Set to false when using custom audio output.
  /// Defaults to true.
  final bool enablePlayer;

  /// Whether to enable player audio data callback.
  ///
  /// Callback follows real-time playback progress (~100ms chunks).
  final bool enablePlayerAudioCallback;

  /// Whether to enable decoder audio data callback.
  ///
  /// Callback fires immediately after decode, without waiting for playback.
  final bool enableDecoderAudioCallback;

  /// Directory path to save player audio as WAV files.
  ///
  /// Empty string disables saving. Defaults to empty.
  final String playerSavePath;

  /// Dialog work mode.
  ///
  /// - [SpeechEngineDefines.dialogWorkModeNormal] - normal (default)
  /// - [SpeechEngineDefines.dialogWorkModeDelegateChatTtsText] - manual TTS
  final int dialogWorkMode;

  /// Whether to enable internal resampler.
  ///
  /// Enable when input audio sample rate != 16k or channels != 1.
  final bool enableResampler;

  /// Custom input audio sample rate in Hz.
  ///
  /// Only used when resampler is enabled.
  final int? customSampleRate;

  /// Custom input audio channel count.
  ///
  /// Only used when resampler is enabled.
  final int? customChannel;

  /// Creates a [SpeechConfig] with the given parameters.
  ///
  /// [appId], [appKey], [token], and [uid] are required.
  /// All other parameters have sensible defaults.
  const SpeechConfig({
    required this.appId,
    required this.appKey,
    required this.token,
    required this.uid,
    this.resourceId = 'volc.speech.dialog',
    this.dialogAddress = 'wss://openspeech.bytedance.com',
    this.dialogUri = '/api/v3/realtime/dialogue',
    this.debugPath = '',
    this.logLevel = SpeechEngineDefines.logLevelWarn,
    this.enableAec = false,
    this.aecModelPath,
    this.recorderType = SpeechEngineDefines.recorderTypeRecorder,
    this.recorderSavePath = '',
    this.enableRecorderAudioCallback = false,
    this.enablePlayer = true,
    this.enablePlayerAudioCallback = false,
    this.enableDecoderAudioCallback = false,
    this.playerSavePath = '',
    this.dialogWorkMode = SpeechEngineDefines.dialogWorkModeNormal,
    this.enableResampler = false,
    this.customSampleRate,
    this.customChannel,
  });

  /// Creates a copy of this config with the given fields replaced.
  SpeechConfig copyWith({
    String? appId,
    String? appKey,
    String? token,
    String? uid,
    String? resourceId,
    String? dialogAddress,
    String? dialogUri,
    String? debugPath,
    String? logLevel,
    bool? enableAec,
    String? aecModelPath,
    String? recorderType,
    String? recorderSavePath,
    bool? enableRecorderAudioCallback,
    bool? enablePlayer,
    bool? enablePlayerAudioCallback,
    bool? enableDecoderAudioCallback,
    String? playerSavePath,
    int? dialogWorkMode,
    bool? enableResampler,
    int? customSampleRate,
    int? customChannel,
  }) {
    return SpeechConfig(
      appId: appId ?? this.appId,
      appKey: appKey ?? this.appKey,
      token: token ?? this.token,
      uid: uid ?? this.uid,
      resourceId: resourceId ?? this.resourceId,
      dialogAddress: dialogAddress ?? this.dialogAddress,
      dialogUri: dialogUri ?? this.dialogUri,
      debugPath: debugPath ?? this.debugPath,
      logLevel: logLevel ?? this.logLevel,
      enableAec: enableAec ?? this.enableAec,
      aecModelPath: aecModelPath ?? this.aecModelPath,
      recorderType: recorderType ?? this.recorderType,
      recorderSavePath: recorderSavePath ?? this.recorderSavePath,
      enableRecorderAudioCallback:
          enableRecorderAudioCallback ?? this.enableRecorderAudioCallback,
      enablePlayer: enablePlayer ?? this.enablePlayer,
      enablePlayerAudioCallback:
          enablePlayerAudioCallback ?? this.enablePlayerAudioCallback,
      enableDecoderAudioCallback:
          enableDecoderAudioCallback ?? this.enableDecoderAudioCallback,
      playerSavePath: playerSavePath ?? this.playerSavePath,
      dialogWorkMode: dialogWorkMode ?? this.dialogWorkMode,
      enableResampler: enableResampler ?? this.enableResampler,
      customSampleRate: customSampleRate ?? this.customSampleRate,
      customChannel: customChannel ?? this.customChannel,
    );
  }

  /// Converts this config to a flat map for native SDK consumption.
  ///
  /// Keys match [SpeechEngineDefines] parameter key constants.
  Map<String, dynamic> toNativeMap() {
    return <String, dynamic>{
      // String params
      SpeechEngineDefines.paramsKeyEngineNameString:
          SpeechEngineDefines.dialogEngine,
      SpeechEngineDefines.paramsKeyAppIdString: appId,
      SpeechEngineDefines.paramsKeyAppKeyString: appKey,
      SpeechEngineDefines.paramsKeyAppTokenString: token,
      SpeechEngineDefines.paramsKeyResourceIdString: resourceId,
      SpeechEngineDefines.paramsKeyUidString: uid,
      SpeechEngineDefines.paramsKeyDialogAddressString: dialogAddress,
      SpeechEngineDefines.paramsKeyDialogUriString: dialogUri,
      SpeechEngineDefines.paramsKeyDebugPathString: debugPath,
      SpeechEngineDefines.paramsKeyLogLevelString: logLevel,
      SpeechEngineDefines.paramsKeyRecorderTypeString: recorderType,
      SpeechEngineDefines.paramsKeyDialogRecorderPathString: recorderSavePath,
      SpeechEngineDefines.paramsKeyDialogPlayerPathString: playerSavePath,
      if (aecModelPath != null)
        SpeechEngineDefines.paramsKeyAecModelPathString: aecModelPath!,

      // Boolean params
      SpeechEngineDefines.paramsKeyEnableAecBool: enableAec,
      SpeechEngineDefines.paramsKeyDialogEnablePlayerBool: enablePlayer,
      SpeechEngineDefines.paramsKeyDialogEnablePlayerAudioCallbackBool:
          enablePlayerAudioCallback,
      SpeechEngineDefines.paramsKeyDialogEnableDecoderAudioCallbackBool:
          enableDecoderAudioCallback,
      SpeechEngineDefines.paramsKeyDialogEnableRecorderAudioCallbackBool:
          enableRecorderAudioCallback,
      SpeechEngineDefines.paramsKeyEnableResamplerBool: enableResampler,

      // Integer params
      SpeechEngineDefines.paramsKeyDialogWorkModeInt: dialogWorkMode,
      if (customSampleRate != null)
        SpeechEngineDefines.paramsKeyCustomSampleRateInt: customSampleRate!,
      if (customChannel != null)
        SpeechEngineDefines.paramsKeyCustomChannelInt: customChannel!,
    };
  }

  /// Creates a [SpeechConfig] from a JSON map.
  factory SpeechConfig.fromJson(Map<String, dynamic> json) {
    return SpeechConfig(
      appId: json['appId'] as String,
      appKey: json['appKey'] as String,
      token: json['token'] as String,
      uid: json['uid'] as String,
      resourceId: json['resourceId'] as String? ?? 'volc.speech.dialog',
      dialogAddress:
          json['dialogAddress'] as String? ?? 'wss://openspeech.bytedance.com',
      dialogUri: json['dialogUri'] as String? ?? '/api/v3/realtime/dialogue',
      debugPath: json['debugPath'] as String? ?? '',
      logLevel: json['logLevel'] as String? ?? SpeechEngineDefines.logLevelWarn,
      enableAec: json['enableAec'] as bool? ?? false,
      aecModelPath: json['aecModelPath'] as String?,
      recorderType:
          json['recorderType'] as String? ?? SpeechEngineDefines.recorderTypeRecorder,
      recorderSavePath: json['recorderSavePath'] as String? ?? '',
      enableRecorderAudioCallback:
          json['enableRecorderAudioCallback'] as bool? ?? false,
      enablePlayer: json['enablePlayer'] as bool? ?? true,
      enablePlayerAudioCallback:
          json['enablePlayerAudioCallback'] as bool? ?? false,
      enableDecoderAudioCallback:
          json['enableDecoderAudioCallback'] as bool? ?? false,
      playerSavePath: json['playerSavePath'] as String? ?? '',
      dialogWorkMode: json['dialogWorkMode'] as int? ??
          SpeechEngineDefines.dialogWorkModeNormal,
      enableResampler: json['enableResampler'] as bool? ?? false,
      customSampleRate: json['customSampleRate'] as int?,
      customChannel: json['customChannel'] as int?,
    );
  }

  /// Converts this config to a JSON map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'appId': appId,
      'appKey': appKey,
      'token': token,
      'uid': uid,
      'resourceId': resourceId,
      'dialogAddress': dialogAddress,
      'dialogUri': dialogUri,
      'debugPath': debugPath,
      'logLevel': logLevel,
      'enableAec': enableAec,
      'aecModelPath': aecModelPath,
      'recorderType': recorderType,
      'recorderSavePath': recorderSavePath,
      'enableRecorderAudioCallback': enableRecorderAudioCallback,
      'enablePlayer': enablePlayer,
      'enablePlayerAudioCallback': enablePlayerAudioCallback,
      'enableDecoderAudioCallback': enableDecoderAudioCallback,
      'playerSavePath': playerSavePath,
      'dialogWorkMode': dialogWorkMode,
      'enableResampler': enableResampler,
      'customSampleRate': customSampleRate,
      'customChannel': customChannel,
    };
  }

  @override
  String toString() => 'SpeechConfig(${jsonEncode(toJson())})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpeechConfig &&
          runtimeType == other.runtimeType &&
          appId == other.appId &&
          appKey == other.appKey &&
          token == other.token &&
          uid == other.uid &&
          resourceId == other.resourceId;

  @override
  int get hashCode =>
      appId.hashCode ^
      appKey.hashCode ^
      token.hashCode ^
      uid.hashCode ^
      resourceId.hashCode;
}
