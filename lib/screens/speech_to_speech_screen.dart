import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../widgets/chat_bubble.dart';

class SpeechToSpeechScreen extends StatefulWidget {
  const SpeechToSpeechScreen({super.key});

  @override
  State<SpeechToSpeechScreen> createState() => _SpeechToSpeechScreenState();
}

class _SpeechToSpeechScreenState extends State<SpeechToSpeechScreen> {
  final AIService _aiService = AIService();
  final List<ChatMessage> _messages = [];

  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isLoading = false;
  String _currentTranscription = "";

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    await _aiService.init();

    // Wire up TTS handlers to update the UI state automatically
    _aiService.tts.setStartHandler(() => setState(() => _isSpeaking = true));
    _aiService.tts.setCompletionHandler(() => setState(() => _isSpeaking = false));
    _aiService.tts.setErrorHandler((msg) => setState(() => _isSpeaking = false));
  }

  @override
  void dispose() {
    // Standard cleanup to prevent memory leaks or background audio usage
    _aiService.speech.stop();
    _aiService.tts.stop();
    super.dispose();
  }

  Future<void> _toggleConversation() async {
    // Priority 1: If AI is talking, stop it immediately (User interruption)
    if (_isSpeaking) {
      await _aiService.tts.stop();
      setState(() => _isSpeaking = false);
      return;
    }

    // Priority 2: Toggle Listening state
    if (_isListening) {
      await _aiService.speech.stop();
      setState(() => _isListening = false);
      if (_currentTranscription.isNotEmpty) {
        _processVoiceInput(_currentTranscription);
      }
    } else {
      setState(() {
        _isListening = true;
        _currentTranscription = "";
      });
      await _aiService.speech.listen(
        onResult: (val) => setState(() => _currentTranscription = val.recognizedWords),
      );
    }
  }

  Future<void> _processVoiceInput(String text) async {
    setState(() {
      _messages.insert(0, ChatMessage(text: text, type: MessageType.user));
      _isLoading = true;
    });

    final aiResponse = await _aiService.getAIResponse(text);

    setState(() {
      _messages.insert(0, ChatMessage(text: aiResponse, type: MessageType.ai));
      _isLoading = false;
      _currentTranscription = ""; // Clear transcription after processing
    });

    // Trigger the speech part of Speech-to-Speech
    await _aiService.tts.speak(aiResponse);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Voice Mode"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(child: Text("Say 'Hello' to start!", style: theme.textTheme.bodyLarge))
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) => ChatBubble(message: _messages[index]),
                  ),
          ),
          _buildControlPanel(theme),
        ],
      ),
    );
  }

  Widget _buildControlPanel(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isLoading) const LinearProgressIndicator(),
          const SizedBox(height: 10),
          Text(
            _isSpeaking ? "AI is speaking..." : (_isListening ? "I'm listening..." : "Ready"),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _isLoading ? null : _toggleConversation,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isListening
                    ? theme.colorScheme.error
                    : (_isSpeaking ? Colors.orange : theme.colorScheme.primary),
                boxShadow: [
                  if (_isListening || _isSpeaking)
                    BoxShadow(
                      color: (_isListening ? theme.colorScheme.error : Colors.orange).withOpacity(
                        0.4,
                      ),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                ],
              ),
              child: Icon(
                _isSpeaking
                    ? Icons.volume_off_rounded
                    : (_isListening ? Icons.stop_rounded : Icons.mic_rounded),
                size: 40,
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _currentTranscription.isEmpty ? "..." : _currentTranscription,
            style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
