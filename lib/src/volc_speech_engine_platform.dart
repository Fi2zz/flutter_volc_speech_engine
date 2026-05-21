import 'dart:async';

import 'package:flutter/services.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'speech_engine_defines.dart';

/// The interface that implementations of volc_speech_engine must implement.
abstract class VolcSpeechEnginePlatform extends PlatformInterface {
  VolcSpeechEnginePlatform() : super(token: _token);

  static final Object _token = Object();

  static VolcSpeechEnginePlatform _instance = _MethodChannelVolcSpeechEngine();

  /// The default instance of [VolcSpeechEnginePlatform].
  static VolcSpeechEnginePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [VolcSpeechEnginePlatform].
  static set instance(VolcSpeechEnginePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Stream of native events from the speech engine.
  Stream<Map<dynamic, dynamic>> get eventStream;

  /// Initialize environment dependencies.
  /// Must be called once per app lifecycle before creating engine.
  Future<void> prepareEnvironment();

  /// Create the speech engine instance.
  Future<void> createEngine();

  /// Apply configuration options to the engine.
  Future<void> setOptions(Map<String, dynamic> options);

  /// Initialize the engine with applied options.
  Future<int> initEngine();

  /// Send a directive to the engine.
  Future<int> sendDirective(String directive, String params);

  /// Feed custom audio data into the engine.
  Future<int> feedAudio(Uint8List buffer);

  /// Destroy the engine instance and release resources.
  Future<void> destroyEngine();
}

// ============================================================
// MethodChannel Implementation
// ============================================================

class _MethodChannelVolcSpeechEngine extends VolcSpeechEnginePlatform {
  static const MethodChannel _methodChannel =
      MethodChannel('com.volcengine.speech_engine/methods');

  static const EventChannel _eventChannel =
      EventChannel('com.volcengine.speech_engine/events');

  Stream<Map<dynamic, dynamic>>? _eventStream;

  @override
  Stream<Map<dynamic, dynamic>> get eventStream {
    _eventStream ??= _eventChannel
        .receiveBroadcastStream()
        .cast<Map<dynamic, dynamic>>();
    return _eventStream!;
  }

  @override
  Future<void> prepareEnvironment() async {
    await _methodChannel.invokeMethod<void>('prepareEnvironment');
  }

  @override
  Future<void> createEngine() async {
    await _methodChannel.invokeMethod<void>('createEngine');
  }

  @override
  Future<void> setOptions(Map<String, dynamic> options) async {
    await _methodChannel.invokeMethod<void>('setOptions', options);
  }

  @override
  Future<int> initEngine() async {
    final result = await _methodChannel.invokeMethod<int>('initEngine');
    return result ?? SpeechEngineDefines.errNoError;
  }

  @override
  Future<int> sendDirective(String directive, String params) async {
    final result = await _methodChannel.invokeMethod<int>('sendDirective', {
      'directive': directive,
      'params': params,
    });
    return result ?? SpeechEngineDefines.errNoError;
  }

  @override
  Future<int> feedAudio(Uint8List buffer) async {
    final result =
        await _methodChannel.invokeMethod<int>('feedAudio', {
      'buffer': buffer,
    });
    return result ?? -1;
  }

  @override
  Future<void> destroyEngine() async {
    await _methodChannel.invokeMethod<void>('destroyEngine');
  }
}
