import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/campus_life_app.dart';
import 'storage/device_store.dart';
import 'storage/pin_lock.dart';
import 'reminders/reminder_scheduler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    CampusLifeApp(
      openStore: openDeviceStore,
      pinStorage:
          !kIsWeb &&
              (defaultTargetPlatform == TargetPlatform.android ||
                  defaultTargetPlatform == TargetPlatform.iOS)
          ? const DevicePinStorage()
          : null,
      reminderScheduler:
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? AndroidReminderScheduler()
          : null,
      minimumSplashDuration: const Duration(milliseconds: 450),
    ),
  );
}
