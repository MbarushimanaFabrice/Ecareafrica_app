import 'package:flutter/material.dart';
import 'package:netrack_chatroom/chatroom.dart';
// LaunchScreen and AppTheme are exported via chatroom.dart

const _apiBaseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://backend.ecareafrica.net',
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ChatroomService.initialize(
    apiBaseUrl: _apiBaseUrl,
    firebaseOptions: null,
  );

  runApp(const TestShellApp());
}

class TestShellApp extends StatelessWidget {
  const TestShellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ECA Chatroom',
      debugShowCheckedModeBanner: false,
      navigatorKey: ChatroomService.navigatorKey,
      theme: AppTheme.light,
      home: const LaunchScreen(),
    );
  }
}
