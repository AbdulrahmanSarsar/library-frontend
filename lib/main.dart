import 'package:flutter/material.dart';
import 'package:library_app/app.dart';
import 'package:library_app/core/notifications/device_push.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DevicePush.initialize();
  runApp(const MyApp());
}
