import 'dart:convert';

/// Configuration for ChatTTS text directive (custom TTS reply).
///
/// Only available when [SpeechConfig.dialogWorkMode] is set to
/// [SpeechEngineDefines.dialogWorkModeDelegateChatTtsText].
///
/// Supports streaming: send multiple packets with start/end flags.
///
/// Example - first packet:
/// ```dart
/// final first = ChatTtsTextConfig(
///   content: '这里是自定义回复内容',
///   start: true,
///   end: false,
/// );
/// ```
///
/// Example - last packet:
/// ```dart
/// final last = ChatTtsTextConfig(
///   content: '',
///   start: false,
///   end: true,
/// );
/// ```
class ChatTtsTextConfig {
  /// The text content to synthesize and play.
  final String content;

  /// Whether this is the first packet in the stream.
  final bool start;

  /// Whether this is the last packet in the stream.
  final bool end;

  const ChatTtsTextConfig({
    required this.content,
    required this.start,
    required this.end,
  });

  /// Creates the first packet of a streaming TTS sequence.
  factory ChatTtsTextConfig.first(String content) {
    return ChatTtsTextConfig(content: content, start: true, end: false);
  }

  /// Creates an intermediate packet of a streaming TTS sequence.
  factory ChatTtsTextConfig.middle(String content) {
    return ChatTtsTextConfig(content: content, start: false, end: false);
  }

  /// Creates the last packet of a streaming TTS sequence.
  factory ChatTtsTextConfig.last([String content = '']) {
    return ChatTtsTextConfig(content: content, start: false, end: true);
  }

  /// Converts to JSON string for native SDK.
  String toJsonString() => jsonEncode({
        'start': start,
        'content': content,
        'end': end,
      });

  @override
  String toString() =>
      'ChatTtsTextConfig(start: $start, end: $end, contentLength: ${content.length})';
}
