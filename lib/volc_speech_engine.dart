/// Flutter plugin for Volcengine Speech Engine (Dialog).
///
/// Provides real-time end-to-end voice dialogue capabilities based on
/// the Doubao speech model with low-latency bidirectional streaming
/// voice interaction.
///
/// ## Quick Start
///
/// ```dart
/// import 'package:volc_speech_engine/volc_speech_engine.dart';
///
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///
///   // 1. Prepare environment (once per app lifecycle)
///   await SpeechEngineGenerator.prepareEnvironment();
///
///   // 2. Create and initialize engine
///   final engine = SpeechEngine();
///   await engine.createEngine();
///
///   final config = SpeechConfig(
///     appId: 'YOUR_APP_ID',
///     appKey: 'YOUR_APP_KEY',
///     token: 'YOUR_ACCESS_TOKEN',
///     uid: 'user-123',
///   );
///   await engine.initialize(config);
///
///   // 3. Set up listener
///   engine.setListener(MySpeechListener());
///
///   // 4. Start dialog session
///   await engine.startSession(StartSessionConfig(botName: '豆包'));
/// }
/// ```
///
/// ## Features
///
/// - Real-time bidirectional voice dialogue
/// - ASR (Automatic Speech Recognition) with streaming results
/// - LLM-powered chat responses with TTS output
/// - Custom audio input/output support
/// - RAG (Retrieval-Augmented Generation) queries
/// - Client-side interruption (barge-in)
/// - AEC (Acoustic Echo Cancellation)
library volc_speech_engine;

export 'src/speech_engine.dart';
export 'src/speech_engine_defines.dart';
export 'src/speech_engine_generator.dart';
export 'src/speech_engine_listener.dart';
export 'src/models/speech_config.dart';
export 'src/models/start_session_config.dart';
export 'src/models/say_hello_config.dart';
export 'src/models/chat_tts_text_config.dart';
export 'src/models/chat_text_query_config.dart';
export 'src/models/chat_rag_text_config.dart';
export 'src/models/update_config.dart';
export 'src/models/speech_message.dart';
export 'src/exceptions/speech_engine_exception.dart';
