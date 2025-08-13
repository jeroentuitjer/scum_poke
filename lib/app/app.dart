import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:scumpoke/app/theme/app_theme.dart';
import 'package:scumpoke/features/auth/presentation/pages/login_page.dart';
import 'package:scumpoke/firebase_options.dart';

class ScumpokeApp extends StatelessWidget {
  const ScumpokeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scumpoke',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}

Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
