import 'dart:convert';

/// Configuration for starting a dialog session.
///
/// Corresponds to the StartSession client event in the API documentation.
///
/// Example:
/// ```dart
/// final config = StartSessionConfig(
///   botName: '豆包',
///   voiceId: 'zh_female_qingxin',
/// );
/// ```
class StartSessionConfig {
  /// Bot name displayed in the conversation.
  final String? botName;

  /// Voice ID for TTS output.
  final String? voiceId;

  /// Additional parameters for the dialog session.
  final Map<String, dynamic>? extraParams;

  const StartSessionConfig({
    this.botName,
    this.voiceId,
    this.extraParams,
  });

  /// Converts this config to the JSON string format expected by the native SDK.
  String toJsonString() {
    final Map<String, dynamic> dialog = <String, dynamic>{};
    if (botName != null) dialog['bot_name'] = botName;
    if (voiceId != null) dialog['voice_id'] = voiceId;
    if (extraParams != null) dialog.addAll(extraParams!);

    return jsonEncode({'dialog': dialog});
  }

  /// Creates a copy with the given fields replaced.
  StartSessionConfig copyWith({
    String? botName,
    String? voiceId,
    Map<String, dynamic>? extraParams,
  }) {
    return StartSessionConfig(
      botName: botName ?? this.botName,
      voiceId: voiceId ?? this.voiceId,
      extraParams: extraParams ?? this.extraParams,
    );
  }

  @override
  String toString() => 'StartSessionConfig(botName: $botName, voiceId: $voiceId)';
}
