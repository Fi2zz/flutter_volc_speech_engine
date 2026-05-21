import 'models/speech_message.dart';

/// Listener interface for receiving speech engine callbacks.
///
/// Implement this interface and register it via
/// [SpeechEngine.setListener] to receive events from the SDK.
///
/// **Thread Safety:** All callbacks are delivered on a background thread.
/// Do NOT call engine methods (especially [sendDirective]) directly from
/// within callbacks - use [Future.microtask] or a [StreamController] to
/// offload to another context.
///
/// Example:
/// ```dart
/// class MyListener implements SpeechEngineListener {
///   @override
///   void onMessage(SpeechMessage message) {
///     switch (message) {
///       case EngineStartMessage():
///         print('Engine started!');
///       case AsrResultMessage(:final transcript):
///         print('User said: $transcript');
///       case ChatResponseMessage(:final content):
///         print('Bot replied: $content');
///       case EngineErrorMessage(:final errorMessage):
///         print('Error: $errorMessage');
///       default:
///         break;
///     }
///   }
/// }
/// ```
abstract interface class SpeechEngineListener {
  /// Called when a message is received from the speech engine.
  ///
  /// [message] is a sealed class - use pattern matching to handle
  /// different message types. See [SpeechMessage] for all variants.
  void onMessage(SpeechMessage message);
}
