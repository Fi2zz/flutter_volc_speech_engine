# Changelog

## 1.0.0

- Initial release.
- Full Flutter plugin wrapping Volcengine Speech Engine Dialog Android SDK.
- Complete Dart API mirroring all native SDK features:
  - Engine lifecycle management (create, init, destroy)
  - Real-time bidirectional voice dialogue
  - ASR streaming recognition
  - LLM chat with TTS output
  - Custom audio input/output (PCM 16-bit, 16kHz)
  - RAG (Retrieval-Augmented Generation) queries
  - Text-based queries (non-voice input)
  - Client interrupt / barge-in
  - AEC (Acoustic Echo Cancellation) support
  - Delegated TTS mode for custom responses
  - Player/recorder pause and resume controls
- Type-safe Dart models for all configurations and messages.
- Structured exceptions: `SpeechEngineException`, `InvalidEngineStateException`, `ConfigurationException`.
- Event-driven callback system via `SpeechEngineListener` with sealed `SpeechMessage` classes.
- Android support (API 21+) via MethodChannel/EventChannel bridge.
- Complete example app demonstrating all features.
