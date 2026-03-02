import 'package:ai_chatbot/screens/voice_ai_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Bot',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const VoiceAIHomeScreen(),
    );
  }
}
