import 'dart:convert';

import 'package:flutter/services.dart';

import 'semester_store.dart';

typedef BackupFileSaver = Future<bool> Function(String name, Uint8List bytes);

Future<bool> exportBackup(
  SemesterStore store,
  DateTime now,
  BackupFileSaver save,
) {
  final date = now.toUtc().toIso8601String().split('T').first;
  return save('campus-life-$date.json', utf8.encode(store.backupJson(now)));
}

Future<bool> saveDeviceBackup(String name, Uint8List bytes) async {
  const channel = MethodChannel('campus_life/backup');
  return (await channel.invokeMethod<bool>('save', {
    'name': name,
    'bytes': bytes,
  }))!;
}
