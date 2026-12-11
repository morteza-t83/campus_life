import 'package:flutter/material.dart';

import 'app/campus_life_app.dart';
import 'storage/device_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    CampusLifeApp(
      openStore: openDeviceStore,
      minimumSplashDuration: const Duration(milliseconds: 450),
    ),
  );
}
