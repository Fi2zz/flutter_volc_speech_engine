import 'dart:convert';

/// Configuration for the SayHello directive (greeting message).
///
/// Corresponds to the SayHello client event in the API documentation.
///
/// Example:
/// ```dart
/// final config = SayHelloConfig(
///   content: '我是你的AI助手，请问有什么可以帮你。',
/// );
/// ```
class SayHelloConfig {
  /// The greeting text content to be spoken.
  final String content;

  /// Optional voice ID override for this greeting.
  final String? voiceId;

  const SayHelloConfig({
    required this.content,
    this.voiceId,
  });

  /// Converts to JSON string for native SDK.
  String toJsonString() {
    final Map<String, dynamic> json = {'content': content};
    if (voiceId != null) json['voice_id'] = voiceId;
    return jsonEncode(json);
  }

  @override
  String toString() => 'SayHelloConfig(content: $content)';
}
