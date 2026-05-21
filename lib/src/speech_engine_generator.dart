import 'package:meta/meta.dart' show visibleForTesting;

import 'volc_speech_engine_platform.dart';

/// Factory class for creating and managing SpeechEngine instances.
///
/// This class mirrors the Android [SpeechEngineGenerator] and provides
/// the entry point for Flutter applications to use the Volcengine
/// Speech Dialog SDK.
///
/// ## Usage
///
/// ```dart
/// // Call once during app startup (e.g., in main()):
/// await SpeechEngineGenerator.prepareEnvironment();
///
/// // Then anywhere in your app:
/// final engine = SpeechEngine();
/// await engine.createEngine();
/// await engine.initialize(config);
/// ```
class SpeechEngineGenerator {
  SpeechEngineGenerator._();

  static final VolcSpeechEnginePlatform _platform =
      VolcSpeechEnginePlatform.instance;

  static bool _isEnvironmentPrepared = false;

  /// Whether the environment has already been prepared.
  static bool get isEnvironmentPrepared => _isEnvironmentPrepared;

  /// Prepares the native environment dependencies.
  ///
  /// This must be called once per application lifecycle before creating
  /// any engine instances. It sets up network configurations and other
  /// native dependencies.
  ///
  /// Safe to call multiple times - subsequent calls are no-ops.
  ///
  /// Example:
  /// ```dart
  /// void main() async {
  ///   WidgetsFlutterBinding.ensureInitialized();
  ///   await SpeechEngineGenerator.prepareEnvironment();
  ///   runApp(MyApp());
  /// }
  /// ```
  static Future<void> prepareEnvironment() async {
    if (_isEnvironmentPrepared) return;
    await _platform.prepareEnvironment();
    _isEnvironmentPrepared = true;
  }

  /// Resets the environment preparation flag.
  ///
  /// Primarily used for testing. After calling this,
  /// [prepareEnvironment] must be called again before creating engines.
  @visibleForTesting
  static void resetEnvironment() {
    _isEnvironmentPrepared = false;
  }
}
