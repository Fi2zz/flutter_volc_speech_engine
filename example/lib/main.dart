import 'dart:async';

import 'package:flutter/material.dart';
import 'package:volc_speech_engine/volc_speech_engine.dart';

/// Replace with your actual credentials from Volcengine console.
const String _appId = 'YOUR_APP_ID';
const String _appKey = 'YOUR_APP_KEY';
const String _token = 'YOUR_ACCESS_TOKEN';
const String _uid = 'flutter-demo-user';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Prepare speech engine environment (once per app lifecycle)
  await SpeechEngineGenerator.prepareEnvironment();

  runApp(const SpeechEngineDemoApp());
}

/// Main demo application.
class SpeechEngineDemoApp extends StatelessWidget {
  const SpeechEngineDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Volcengine Speech Engine Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DialogPage(),
    );
  }
}

/// Main dialog interaction page.
class DialogPage extends StatefulWidget {
  const DialogPage({super.key});

  @override
  State<DialogPage> createState() => _DialogPageState();
}

class _DialogPageState extends State<DialogPage> implements SpeechEngineListener {
  SpeechEngine? _engine;
  final List<DialogMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();

  bool _isEngineCreated = false;
  bool _isInitialized = false;
  bool _isRunning = false;
  bool _isUserSpeaking = false;
  String _currentTranscript = '';
  String _currentResponse = '';
  String _statusText = 'Tap "Init Engine" to begin';

  // ---------------------------------------------------------------
  // UI Build
  // ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('语音对话 Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Status indicator
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: _buildStatusDot(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Status bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey.shade100,
            child: Text(
              _statusText,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),

          // Message list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),

          // Real-time transcript / response
          if (_isUserSpeaking || _currentResponse.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: _isUserSpeaking ? Colors.blue.shade50 : Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _isUserSpeaking ? '👤 $_currentTranscript' : '🤖 $_currentResponse',
                style: TextStyle(
                  fontSize: 14,
                  color: _isUserSpeaking ? Colors.blue.shade800 : Colors.green.shade800,
                ),
              ),
            ),

          // Control buttons
          _buildControlPanel(),
        ],
      ),
    );
  }

  Widget _buildStatusDot() {
    Color color;
    if (_isRunning) {
      color = Colors.green;
    } else if (_isInitialized) {
      color = Colors.orange;
    } else if (_isEngineCreated) {
      color = Colors.yellow;
    } else {
      color = Colors.grey;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          _isRunning ? 'Running' : _isInitialized ? 'Ready' : 'Idle',
          style: TextStyle(fontSize: 12, color: color),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(DialogMessage message) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue.shade100 : Colors.green.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            fontSize: 14,
            color: isUser ? Colors.blue.shade900 : Colors.green.shade900,
          ),
        ),
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            // Engine lifecycle
            _buildButton('Init Engine', _initEngine, enabled: !_isInitialized),
            _buildButton('Start Engine', _startEngine, enabled: _isInitialized && !_isRunning),
            _buildButton('Stop Engine', _stopEngine, enabled: _isRunning),
            _buildButton('Destroy', _destroyEngine, enabled: _isEngineCreated),

            const Divider(height: 24, indent: 40, endIndent: 40),

            // Dialog actions
            _buildButton('Say Hello', _sayHello, enabled: _isRunning),
            _buildButton('Interrupt', _interrupt, enabled: _isRunning),
            _buildButton('Text Query', _sendTextQuery, enabled: _isRunning),
            _buildButton('RAG Query', _sendRagQuery, enabled: _isRunning),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String label, VoidCallback onPressed, {required bool enabled}) {
    return ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: const TextStyle(fontSize: 13),
      ),
      child: Text(label),
    );
  }

  // ---------------------------------------------------------------
  // SpeechEngineListener
  // ---------------------------------------------------------------

  @override
  void onMessage(SpeechMessage message) {
    if (!mounted) return;

    setState(() {
      switch (message) {
        case EngineStartMessage(:final info):
          _statusText = 'Engine started: ${info ?? ''}';
          _isRunning = true;

        case EngineStopMessage(:final info):
          _statusText = 'Engine stopped: ${info ?? ''}';
          _isRunning = false;
          _isUserSpeaking = false;
          _currentTranscript = '';
          _currentResponse = '';

        case EngineErrorMessage(:final errorCode, :final errorMessage):
          _statusText = 'Error ($errorCode): $errorMessage';

        case AsrStartMessage():
          _isUserSpeaking = true;
          _currentTranscript = '';
          _statusText = 'Listening...';

        case AsrResultMessage(:final transcript):
          _currentTranscript = transcript;

        case AsrEndMessage():
          if (_currentTranscript.isNotEmpty) {
            _messages.add(DialogMessage.user(_currentTranscript));
          }
          _isUserSpeaking = false;
          _currentResponse = '';
          _statusText = 'Processing...';
          _scrollToBottom();

        case ChatResponseMessage(:final content):
          _currentResponse += content;
          _statusText = 'Responding...';

        case ChatEndMessage():
          if (_currentResponse.isNotEmpty) {
            _messages.add(DialogMessage.bot(_currentResponse));
          }
          _currentResponse = '';
          _statusText = 'Ready';
          _scrollToBottom();

        case PlayerAudioDataMessage(:final audioData):
          // Received player audio data - could route to custom audio player
          _statusText = 'Playing audio (${audioData.length} bytes)';

        case DecoderAudioDataMessage():
          // Received decoded audio data
          break;

        case RecorderAudioDataMessage():
          // Received recorder audio data
          break;

        case UnknownMessage(:final type):
          _statusText = 'Unknown message type: $type';
      }
    });
  }

  // ---------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------

  Future<void> _initEngine() async {
    try {
      setState(() => _statusText = 'Creating engine...');

      _engine = SpeechEngine();
      await _engine!.createEngine();
      _isEngineCreated = true;

      setState(() => _statusText = 'Initializing...');

      final config = const SpeechConfig(
        appId: _appId,
        appKey: _appKey,
        token: _token,
        uid: _uid,
        debugPath: '/tmp/speech_logs',
        logLevel: SpeechEngineDefines.logLevelTrace,
      );

      await _engine!.initialize(config);
      _engine!.setListener(this);
      _isInitialized = true;

      setState(() => _statusText = 'Engine initialized');
    } catch (e) {
      setState(() => _statusText = 'Init error: $e');
    }
  }

  Future<void> _startEngine() async {
    try {
      setState(() => _statusText = 'Starting session...');

      await _engine!.startSession(
        const StartSessionConfig(botName: '豆包'),
      );
    } catch (e) {
      setState(() => _statusText = 'Start error: $e');
    }
  }

  Future<void> _stopEngine() async {
    try {
      setState(() => _statusText = 'Stopping...');
      await _engine!.stopEngine();
    } catch (e) {
      setState(() => _statusText = 'Stop error: $e');
    }
  }

  Future<void> _destroyEngine() async {
    try {
      setState(() => _statusText = 'Destroying...');
      await _engine!.destroyEngine();
      _isEngineCreated = false;
      _isInitialized = false;
      _isRunning = false;
      _messages.clear();
    } catch (e) {
      setState(() => _statusText = 'Destroy error: $e');
    }
  }

  Future<void> _sayHello() async {
    try {
      await _engine!.sayHello(
        const SayHelloConfig(content: '我是你的AI助手，请问有什么可以帮你。'),
      );
    } catch (e) {
      setState(() => _statusText = 'SayHello error: $e');
    }
  }

  Future<void> _interrupt() async {
    try {
      await _engine!.clientInterrupt();
      setState(() => _statusText = 'Interrupted by client');
    } catch (e) {
      setState(() => _statusText = 'Interrupt error: $e');
    }
  }

  Future<void> _sendTextQuery() async {
    final text = await _showInputDialog('Enter text query');
    if (text == null || text.isEmpty) return;

    try {
      await _engine!.sendTextQuery(ChatTextQueryConfig(content: text));
      _messages.add(DialogMessage.user(text));
      _scrollToBottom();
    } catch (e) {
      setState(() => _statusText = 'Text query error: $e');
    }
  }

  Future<void> _sendRagQuery() async {
    try {
      await _engine!.sendRagQuery(
        const ChatRagTextConfig(
          documents: [
            RagDocument(
              title: 'Dialog语音SDK',
              content:
                  'Dialog语音对话SDK是基于豆包端到端实时语音大模型，使用设备自身的录音机与播放器，提供低延迟、双向流式语音交互能力，可用于构建语音到语音的对话工具。',
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() => _statusText = 'RAG query error: $e');
    }
  }

  // ---------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------

  Future<String?> _showInputDialog(String title) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Type your query...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _engine?.destroyEngine();
    _scrollController.dispose();
    super.dispose();
  }
}

// ---------------------------------------------------------------
// Dialog Message Model
// ---------------------------------------------------------------

class DialogMessage {
  final String text;
  final bool isUser;

  const DialogMessage._(this.text, this.isUser);

  factory DialogMessage.user(String text) => DialogMessage._(text, true);
  factory DialogMessage.bot(String text) => DialogMessage._(text, false);
}
