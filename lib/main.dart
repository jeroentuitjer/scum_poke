import 'package:flutter/material.dart';
import 'package:scumpoke/app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebase();
  runApp(const ScumpokeApp());
}
