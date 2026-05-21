import 'dart:typed_data';

import 'package:meta/meta.dart' show immutable;

import '../speech_engine_defines.dart';

/// Base class for all speech engine callback messages.
///
/// Messages are delivered via [SpeechEngineListener.onMessage] callback
/// after starting the engine.
sealed class SpeechMessage {
  /// Raw message type code from the SDK.
  final int type;

  /// Raw binary data payload (may be empty).
  final Uint8List? data;

  const SpeechMessage({required this.type, this.data});

  /// Creates the appropriate [SpeechMessage] subclass from raw SDK data.
  factory SpeechMessage.fromNative(int type, Uint8List? data) {
    final String? textData = data != null ? String.fromCharCodes(data) : null;

    return switch (type) {
      SpeechEngineDefines.messageTypeEngineStart =>
        EngineStartMessage(data: textData),
      SpeechEngineDefines.messageTypeEngineStop =>
        EngineStopMessage(data: textData),
      SpeechEngineDefines.messageTypeEngineError =>
        EngineErrorMessage.fromJson(textData ?? '{}'),
      SpeechEngineDefines.messageTypeDialogAsrInfo =>
        const AsrStartMessage(),
      SpeechEngineDefines.messageTypeDialogAsrResponse =>
        AsrResultMessage(transcript: textData ?? ''),
      SpeechEngineDefines.messageTypeDialogAsrEnded =>
        const AsrEndMessage(),
      SpeechEngineDefines.messageTypeDialogChatResponse =>
        ChatResponseMessage(content: textData ?? ''),
      SpeechEngineDefines.messageTypeDialogChatEnded =>
        const ChatEndMessage(),
      SpeechEngineDefines.messageTypePlayerAudioData =>
        PlayerAudioDataMessage(audioData: data ?? Uint8List(0)),
      SpeechEngineDefines.messageTypeDecoderAudioData =>
        DecoderAudioDataMessage(audioData: data ?? Uint8List(0)),
      SpeechEngineDefines.messageTypeDialogRecorderAudio =>
        RecorderAudioDataMessage(audioData: data ?? Uint8List(0)),
      _ => UnknownMessage(type: type, data: data),
    };
  }
}

// ============================================================
// Engine Lifecycle Messages
// ============================================================

/// Engine started successfully.
@immutable
class EngineStartMessage extends SpeechMessage {
  /// Optional additional info from the SDK.
  final String? info;

  const EngineStartMessage({String? data})
      : info = data,
        super(type: SpeechEngineDefines.messageTypeEngineStart);

  @override
  String toString() => 'EngineStartMessage(info: $info)';
}

/// Engine stopped. Guaranteed to be the last message after a successful start.
@immutable
class EngineStopMessage extends SpeechMessage {
  /// Optional additional info from the SDK.
  final String? info;

  const EngineStopMessage({String? data})
      : info = data,
        super(type: SpeechEngineDefines.messageTypeEngineStop);

  @override
  String toString() => 'EngineStopMessage(info: $info)';
}

/// Engine error occurred.
@immutable
class EngineErrorMessage extends SpeechMessage {
  /// Error code.
  final int errorCode;

  /// Error description.
  final String errorMessage;

  const EngineErrorMessage({
    required this.errorCode,
    required this.errorMessage,
  }) : super(type: SpeechEngineDefines.messageTypeEngineError);

  factory EngineErrorMessage.fromJson(String json) {
    // SDK may send error info as raw string or JSON
    try {
      final int code = int.tryParse(json) ?? -1;
      return EngineErrorMessage(errorCode: code, errorMessage: json);
    } catch (_) {
      return EngineErrorMessage(errorCode: -1, errorMessage: json);
    }
  }

  @override
  String toString() =>
      'EngineErrorMessage(code: $errorCode, message: $errorMessage)';
}

// ============================================================
// ASR (Automatic Speech Recognition) Messages
// ============================================================

/// ASR recognition started (user began speaking).
@immutable
class AsrStartMessage extends SpeechMessage {
  const AsrStartMessage()
      : super(type: SpeechEngineDefines.messageTypeDialogAsrInfo);

  @override
  String toString() => 'AsrStartMessage()';
}

/// ASR recognition result (intermediate or final transcript).
@immutable
class AsrResultMessage extends SpeechMessage {
  /// Recognized speech transcript.
  final String transcript;

  const AsrResultMessage({required this.transcript})
      : super(type: SpeechEngineDefines.messageTypeDialogAsrResponse);

  @override
  String toString() => 'AsrResultMessage(transcript: $transcript)';
}

/// ASR recognition ended (user stopped speaking).
@immutable
class AsrEndMessage extends SpeechMessage {
  const AsrEndMessage()
      : super(type: SpeechEngineDefines.messageTypeDialogAsrEnded);

  @override
  String toString() => 'AsrEndMessage()';
}

// ============================================================
// Chat/Dialog Messages
// ============================================================

/// Chat response content from the LLM.
@immutable
class ChatResponseMessage extends SpeechMessage {
  /// Response text content.
  final String content;

  const ChatResponseMessage({required this.content})
      : super(type: SpeechEngineDefines.messageTypeDialogChatResponse);

  @override
  String toString() => 'ChatResponseMessage(content: $content)';
}

/// Chat response ended.
@immutable
class ChatEndMessage extends SpeechMessage {
  const ChatEndMessage()
      : super(type: SpeechEngineDefines.messageTypeDialogChatEnded);

  @override
  String toString() => 'ChatEndMessage()';
}

// ============================================================
// Audio Data Messages
// ============================================================

/// Player audio data callback.
///
/// Data follows real-time playback progress (~100ms chunks).
/// Format: PCM 16-bit, 16kHz, mono.
@immutable
class PlayerAudioDataMessage extends SpeechMessage {
  /// PCM audio data.
  final Uint8List audioData;

  const PlayerAudioDataMessage({required this.audioData})
      : super(
          type: SpeechEngineDefines.messageTypePlayerAudioData,
          data: audioData,
        );

  @override
  String toString() => 'PlayerAudioDataMessage(length: ${audioData.length})';
}

/// Decoder audio data callback.
///
/// Data fires immediately after decode, without waiting for playback.
/// Format: PCM 16-bit, 16kHz, mono.
@immutable
class DecoderAudioDataMessage extends SpeechMessage {
  /// PCM audio data.
  final Uint8List audioData;

  const DecoderAudioDataMessage({required this.audioData})
      : super(
          type: SpeechEngineDefines.messageTypeDecoderAudioData,
          data: audioData,
        );

  @override
  String toString() => 'DecoderAudioDataMessage(length: ${audioData.length})';
}

/// Recorder (microphone) audio data callback.
///
/// Format: PCM 16-bit, 16kHz, mono.
@immutable
class RecorderAudioDataMessage extends SpeechMessage {
  /// PCM audio data.
  final Uint8List audioData;

  const RecorderAudioDataMessage({required this.audioData})
      : super(
          type: SpeechEngineDefines.messageTypeDialogRecorderAudio,
          data: audioData,
        );

  @override
  String toString() => 'RecorderAudioDataMessage(length: ${audioData.length})';
}

// ============================================================
// Unknown Message
// ============================================================

/// Fallback for unhandled message types.
@immutable
class UnknownMessage extends SpeechMessage {
  const UnknownMessage({required super.type, super.data});

  @override
  String toString() => 'UnknownMessage(type: $type, dataLength: ${data?.length})';
}
