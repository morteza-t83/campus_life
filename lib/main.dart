import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import 'app/campus_life_app.dart';
import 'localization/semester_copy.dart';
import 'storage/device_store.dart';
import 'storage/pin_lock.dart';
import 'reminders/reminder_scheduler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final supportsAppLock =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  final localAuth = LocalAuthentication();
  runApp(
    CampusLifeApp(
      openStore: openDeviceStore,
      pinStorage: supportsAppLock ? const DevicePinStorage() : null,
      authenticateBiometrically: supportsAppLock
          ? (reason, persian) {
              final copy = SemesterCopy(persian);
              return localAuth.authenticate(
                localizedReason: reason,
                biometricOnly: true,
                authMessages: [
                  AndroidAuthMessages(
                    signInTitle: copy.choose(
                      'احراز هویت زیستی',
                      'Biometric authentication',
                    ),
                    signInHint: copy.choose(
                      'از حسگر زیستی دستگاه استفاده کنید',
                      'Use your device’s biometric sensor',
                    ),
                    cancelButton: copy.cancel,
                  ),
                ],
              );
            }
          : null,
      reminderScheduler:
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? AndroidReminderScheduler()
          : null,
      minimumSplashDuration: const Duration(milliseconds: 450),
    ),
  );
}
