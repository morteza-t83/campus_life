import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'semester_app.dart';
import 'semester_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CampusLifeApp(openStore: openDeviceStore));
}

Future<SemesterStore> openDeviceStore() async {
  final directory = await getApplicationSupportDirectory();
  return SemesterStore.open(
    File('${directory.path}${Platform.pathSeparator}campus-life.json'),
  );
}
