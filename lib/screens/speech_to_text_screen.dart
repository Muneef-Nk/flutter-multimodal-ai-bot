import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../widgets/chat_bubble.dart';

class SpeechToTextScreen extends StatefulWidget {
  const SpeechToTextScreen({super.key});

  @override
  State<SpeechToTextScreen> createState() => _SpeechToTextScreenState();
}

class _SpeechToTextScreenState extends State<SpeechToTextScreen> {
  final AIService _aiService = AIService();
  final List<ChatMessage> _messages = [];

  bool _isListening = false;
  bool _isAiLoading = false;
  String _currentWords = "";

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  /// Initialize the speech engine via Service
  void _initSpeech() async {
    await _aiService.init();
    if (mounted) setState(() {});
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      // Stop listening and trigger AI logic
      await _aiService.speech.stop();
      setState(() => _isListening = false);
      if (_currentWords.isNotEmpty) {
        _handleSendMessage(_currentWords);
      }
    } else {
      // Start listening
      setState(() {
        _isListening = true;
        _currentWords = "";
      });

      await _aiService.speech.listen(
        onResult: (result) {
          setState(() {
            _currentWords = result.recognizedWords;
          });
        },
      );
    }
  }

  Future<void> _handleSendMessage(String text) async {
    setState(() {
      _messages.insert(0, ChatMessage(text: text, type: MessageType.user));
      _isAiLoading = true;
    });

    try {
      final aiResponse = await _aiService.getAIResponse(text);
      setState(() {
        _messages.insert(0, ChatMessage(text: aiResponse, type: MessageType.ai));
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() {
        _isAiLoading = false;
        _currentWords = "";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Voice Chat"), centerTitle: true),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true, // Newest messages at the bottom
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) => ChatBubble(message: _messages[index]),
            ),
          ),
          _buildVoiceInputArea(),
        ],
      ),
    );
  }

  Widget _buildVoiceInputArea() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isListening
                  ? "Listening..."
                  : (_isAiLoading ? "AI is thinking..." : "Tap the mic to speak"),
              style: TextStyle(color: theme.colorScheme.outline, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Text(
              _currentWords.isEmpty ? "Ready to hear you" : _currentWords,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _isAiLoading ? null : _toggleListening,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: _isListening
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  child: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: theme.colorScheme.onPrimary,
                    size: 30,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
