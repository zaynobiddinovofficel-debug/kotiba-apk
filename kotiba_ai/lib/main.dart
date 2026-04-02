import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'core/services/notification_service.dart';
import 'core/services/alarm_service.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await NotificationService().init();
  await AlarmService().init();

  // Request permissions
  await _requestPermissions();
  await NotificationService().requestPermission();

  runApp(
    const ProviderScope(
      child: KotibaApp(),
    ),
  );
}

Future<void> _requestPermissions() async {
  await [
    Permission.notification,
    Permission.microphone,
    Permission.scheduleExactAlarm,
  ].request();
}
