import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/data_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataManager.instance.initialize();
  runApp(const AngerClickApp());
}

class AngerClickApp extends StatelessWidget {
  const AngerClickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Anger Click',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFF43F5E),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF43F5E),
          primary: const Color(0xFFF43F5E),
          secondary: const Color(0xFFFECDD3),
        ),
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

