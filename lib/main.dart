import 'package:flutter/material.dart';
import 'package:library_app/app.dart';
import 'package:library_app/core/notifications/android_push.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AndroidPush.initialize();
  runApp(const MyApp());
}
