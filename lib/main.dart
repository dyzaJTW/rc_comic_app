import 'package:flutter/material.dart';
import 'package:rc_comic_app/data/dummy_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:rc_comic_app/core/theme/app_theme.dart';
import 'package:rc_comic_app/screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bchivyhuskcivtkabqkl.supabase.co',
    anonKey: 'sb_publishable_IxZ-FyEgysF0g4MXqDHNIg_kE4rvHWX',
  );

  await DummyData.syncSessionFromSupabase();

  runApp(const RcComicApp()); // Sesuaikan nama class utama jika berbeda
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
