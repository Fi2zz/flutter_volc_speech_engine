import 'dart:convert';

/// Configuration for updating session parameters mid-conversation.
///
/// Corresponds to the UpdateConfig client event in the API documentation.
///
/// Example:
/// ```dart
/// final update = UpdateConfig(
///   botName: 'test',
/// );
/// ```
class UpdateConfig {
  /// Updated bot name.
  final String? botName;

  /// Updated voice ID.
  final String? voiceId;

  /// Any additional parameters to update.
  final Map<String, dynamic>? extraParams;

  const UpdateConfig({
    this.botName,
    this.voiceId,
    this.extraParams,
  });

  /// Converts to JSON string for native SDK.
  String toJsonString() {
    final Map<String, dynamic> dialog = <String, dynamic>{};
    if (botName != null) dialog['bot_name'] = botName;
    if (voiceId != null) dialog['voice_id'] = voiceId;
    if (extraParams != null) dialog.addAll(extraParams!);

    return jsonEncode({'dialog': dialog});
  }

  @override
  String toString() => 'UpdateConfig(botName: $botName, voiceId: $voiceId)';
}
