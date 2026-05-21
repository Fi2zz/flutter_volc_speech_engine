# volc_speech_engine

Flutter plugin for [Volcengine Speech Engine Dialog SDK](https://www.volcengine.com/docs/6561/1597643). Provides real-time end-to-end voice dialogue capabilities based on the Doubao (豆包) speech model with low-latency bidirectional streaming voice interaction.

## Features

| Feature | Description |
|---------|-------------|
| **Real-time Voice Dialogue** | Full-duplex voice-to-voice conversation with streaming ASR and TTS |
| **ASR Streaming** | Real-time speech recognition with intermediate and final transcripts |
| **LLM Chat** | AI-powered responses via Doubao end-to-end speech model |
| **Custom Audio I/O** | Feed custom PCM audio or receive raw audio callbacks |
| **RAG Support** | Retrieval-Augmented Generation queries with document context |
| **Text Query** | Send text queries to trigger voice responses |
| **Client Interrupt** | Barge-in support for user interruption |
| **AEC** | Acoustic Echo Cancellation for simultaneous record/playback |
| **TTS Delegation** | Manual control over TTS responses in delegate mode |

## Platform Support

| Platform | Status |
|----------|--------|
| Android | ✅ Supported (API 21+) |
| iOS | 📝 Planned (structure ready) |

## Prerequisites

1. A [Volcengine](https://www.volcengine.com/) account
2. Valid `APPID`, `APPKEY`, and `ACCESS TOKEN` from the console
3. Android project with `minSdkVersion >= 21`

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  volc_speech_engine: ^1.0.0
```

### Android Setup

Add the Volcengine Maven repository to your **project-level** `android/build.gradle` or `settings.gradle`:

```gradle
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url "https://artifact.bytedance.com/repository/Volcengine/" }
    }
}
```

Add required permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

## Quick Start

```dart
import 'package:volc_speech_engine/volc_speech_engine.dart';

// 1. Call once during app startup
await SpeechEngineGenerator.prepareEnvironment();

// 2. Create engine
final engine = SpeechEngine();
await engine.createEngine();

// 3. Initialize with your credentials
final config = SpeechConfig(
  appId: 'YOUR_APP_ID',
  appKey: 'YOUR_APP_KEY',
  token: 'YOUR_ACCESS_TOKEN',
  uid: 'user-123',          // Used for troubleshooting
);
await engine.initialize(config);

// 4. Set up event listener
engine.setListener(MyListener());

// 5. Start a dialog session
await engine.startSession(StartSessionConfig(botName: '豆包'));

// 6. The engine is now listening - speak and the AI will respond!
```

### Event Listener

```dart
class MyListener implements SpeechEngineListener {
  @override
  void onMessage(SpeechMessage message) {
    switch (message) {
      case EngineStartMessage():
        print('✅ Engine started');

      case AsrStartMessage():
        print('🎤 User started speaking');

      case AsrResultMessage(:final transcript):
        print('📝 Recognized: $transcript');

      case AsrEndMessage():
        print('✋ User stopped speaking');

      case ChatResponseMessage(:final content):
        print('🤖 Response: $content');

      case ChatEndMessage():
        print('✅ Response complete');

      case EngineErrorMessage(:final errorMessage):
        print('❌ Error: $errorMessage');

      default:
        break;
    }
  }
}
```

## API Reference

### SpeechEngineGenerator

| Method | Description |
|--------|-------------|
| `prepareEnvironment()` | Initialize native dependencies (call once) |

### SpeechEngine

#### Lifecycle

| Method | Description |
|--------|-------------|
| `createEngine()` | Create native engine instance |
| `initialize(config)` | Apply config and initialize |
| `setListener(listener)` | Set callback listener |
| `destroyEngine()` | Destroy and release resources |

#### Session Control

| Method | Description |
|--------|-------------|
| `startSession(config)` | Start a dialog session |
| `stopEngine()` | Synchronously stop the engine |

#### Dialog Actions

| Method | Description |
|--------|-------------|
| `sayHello(config)` | Play greeting message |
| `sendChatTtsText(config)` | Send custom TTS text (streaming supported) |
| `useClientTriggerTts()` | Use client-side TTS for current round |
| `useServerTriggerTts()` | Use server-generated TTS for current round |
| `sendTextQuery(config)` | Send text query (non-voice input) |
| `sendRagQuery(config)` | Send RAG query with documents |
| `clientInterrupt()` | Interrupt current playback/recognition |
| `updateConfig(config)` | Update session config mid-conversation |
| `pausePlayer()` / `resumePlayer()` | Player control |
| `pauseRecorder()` / `resumeRecorder()` | Recorder control |

#### Custom Audio

| Method | Description |
|--------|-------------|
| `feedAudio(buffer)` | Feed PCM 16-bit audio data (for STREAM mode) |

### Configuration Classes

```dart
// Main configuration
SpeechConfig(
  appId: '...',
  appKey: '...',
  token: '...',
  uid: '...',
  enableAec: true,
  aecModelPath: '/assets/aec.model',
  recorderType: SpeechEngineDefines.recorderTypeRecorder,
  enablePlayer: true,
  dialogWorkMode: SpeechEngineDefines.dialogWorkModeNormal,
)

// Session start config
StartSessionConfig(
  botName: '豆包',
  voiceId: 'zh_female_qingxin',
)

// Say hello config
SayHelloConfig(content: 'Hello, how can I help?')

// Streaming TTS (send multiple packets)
ChatTtsTextConfig.first('Hello, this is the ')
ChatTtsTextConfig.middle('first part of the response. ')
ChatTtsTextConfig.last('This is the end.')

// Text query
ChatTextQueryConfig(content: 'What is the weather?')

// RAG query
ChatRagTextConfig(
  documents: [
    RagDocument(title: 'Doc 1', content: '...'),
    RagDocument(title: 'Doc 2', content: '...'),
  ],
)

// Mid-session config update
UpdateConfig(botName: 'New Bot Name')
```

### Speech Messages (Callbacks)

| Message | Description |
|---------|-------------|
| `EngineStartMessage` | Engine started successfully |
| `EngineStopMessage` | Engine stopped (final message) |
| `EngineErrorMessage` | Error occurred |
| `AsrStartMessage` | User started speaking |
| `AsrResultMessage` | Speech recognition result |
| `AsrEndMessage` | User stopped speaking |
| `ChatResponseMessage` | AI response text |
| `ChatEndMessage` | AI response complete |
| `PlayerAudioDataMessage` | Player audio data (PCM) |
| `DecoderAudioDataMessage` | Decoded audio data (PCM) |
| `RecorderAudioDataMessage` | Microphone audio data (PCM) |

## Audio Specifications

| Parameter | Value |
|-----------|-------|
| Format | PCM 16-bit signed integer |
| Sample Rate | 16 kHz (native), auto-resample supported |
| Channels | 1 (mono) |
| Input Mode | Microphone or custom stream |
| Output Mode | Built-in player or custom callback |

## Architecture

```
┌─────────────────────────────────────────────┐
│              Flutter App (Dart)              │
│  ┌─────────────┐      ┌──────────────────┐  │
│  │ SpeechEngine │◄────►│ SpeechEngine     │  │
│  │  (Dart API)  │      │ Listener         │  │
│  └──────┬──────┘      └──────────────────┘  │
└─────────┼────────────────────────────────────┘
          │ MethodChannel / EventChannel
┌─────────┼────────────────────────────────────┐
│  ┌──────▼──────┐      ┌──────────────────┐  │
│  │ VolcSpeech  │      │ SpeechEngine     │  │
│  │ EnginePlugin│◄────►│ (Android SDK)    │  │
│  │   (Kotlin)  │      │ com.bytedance.*  │  │
│  └──────┬──────┘      └──────────────────┘  │
│  Android                                    │
└─────────────────────────────────────────────┘
```

## Error Handling

All engine operations throw typed exceptions:

```dart
try {
  await engine.startSession(config);
} on SpeechEngineException catch (e) {
  print('Engine error ${e.code}: ${e.message}');
} on InvalidEngineStateException catch (e) {
  print('State error: ${e.message}');
} on ConfigurationException catch (e) {
  print('Config error: ${e.message}');
}
```

## ProGuard / R8

Add to your `android/app/proguard-rules.pro`:

```proguard
-keep class com.bytedance.speech.speechengine.SpeechEngineImpl {*;}
```

## License

Copyright (c) 2026 Volcengine. All rights reserved.
