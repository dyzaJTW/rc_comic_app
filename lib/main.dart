import 'package:flutter/material.dart';
import 'package:rc_comic_app/core/theme/app_theme.dart';
import 'package:rc_comic_app/screens/login_screen.dart';

void main() {
  runApp(const RcComicApp());
}

/// Root widget for the RC comic and webtoon reader application.
class RcComicApp extends StatelessWidget {
  const RcComicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RC Comic',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const LoginScreen(),
      builder: (context, child) {
        return ColoredBox(
          color: const Color(0xFF0A0A0A),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
