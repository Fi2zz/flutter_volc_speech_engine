import 'dart:convert';

/// Configuration for sending a text query (non-voice input).
///
/// Corresponds to the ChatTextQuery client event in the API documentation.
/// This allows triggering voice responses via text input instead of
/// voice input.
///
/// Example:
/// ```dart
/// final query = ChatTextQueryConfig(content: '1+1等于几');
/// ```
class ChatTextQueryConfig {
  /// The text content to send as query.
  final String content;

  /// Optional additional parameters.
  final Map<String, dynamic>? extraParams;

  const ChatTextQueryConfig({
    required this.content,
    this.extraParams,
  });

  /// Converts to JSON string for native SDK.
  String toJsonString() {
    final Map<String, dynamic> json = {'content': content};
    if (extraParams != null) json.addAll(extraParams!);
    return jsonEncode(json);
  }

  @override
  String toString() => 'ChatTextQueryConfig(content: $content)';
}
