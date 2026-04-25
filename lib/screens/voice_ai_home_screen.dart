import 'package:flutter/material.dart';

// Standardized imports pointing to your new folder structure
import 'face_detection_screen.dart';
import 'snake_screen.dart';
import 'text_to_text_screen.dart';
import 'speech_to_text_screen.dart';
import 'speech_to_speech_screen.dart';

class VoiceAIHomeScreen extends StatelessWidget {
  const VoiceAIHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Using Material 3 Design principles
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Communication"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          const SizedBox(height: 10),
          _MenuButton(
            title: "Text to Text",
            subtitle: "Chat with the AI model",
            icon: Icons.chat_bubble_outline_rounded,
            screen: const TextToTextScreen(),
          ),
          _MenuButton(
            title: "Speech to Text",
            subtitle: "Voice recognition & chat",
            icon: Icons.mic_none_rounded,
            screen: const SpeechToTextScreen(),
          ),
          _MenuButton(
            title: "Speech to Speech",
            subtitle: "Full vocal AI conversation",
            icon: Icons.record_voice_over_outlined,
            screen: const SpeechToSpeechScreen(),
          ),
          _MenuButton(
            title: "Face Detection",
            subtitle: "Real-time facial analysis",
            icon: Icons.face_unlock_outlined,
            screen: const FaceDetectionScreen(),
          ),
          _MenuButton(
            title: "Snake",
            subtitle: "Classic grid game",
            icon: Icons.videogame_asset_outlined,
            screen: const SnakeScreen(),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget screen;

  const _MenuButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.screen,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      // Standard Material 3 Container styling
      color: colorScheme.surfaceVariant.withOpacity(0.3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: colorScheme.onPrimaryContainer, size: 26),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: -0.2),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(subtitle, style: TextStyle(color: colorScheme.onSurfaceVariant)),
        ),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: colorScheme.outline),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
        },
      ),
    );
  }
}
