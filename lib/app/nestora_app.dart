import 'package:flutter/material.dart';
import '../src/app/nestora_splash_screen.dart';
import '../src/core/theme/nestora_theme.dart';
import '../src/features/home/presentation/home_screen.dart';

class NestoraApp extends StatelessWidget {
  const NestoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NESTORA',
      debugShowCheckedModeBanner: false,
      theme: NestoraTheme.light,
      darkTheme: NestoraTheme.dark,
      themeMode: ThemeMode.system,
      home: const _AppEntry(),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return NestoraSplashScreen(
        onFinished: () {
          if (mounted) setState(() => _showSplash = false);
        },
      );
    }
    return const HomeScreen();
  }
}
