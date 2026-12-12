import 'package:flutter/services.dart';

typedef BackupFilePicker = Future<Uint8List?> Function();

Future<Uint8List?> pickDeviceBackup() =>
    const MethodChannel('campus_life/backup').invokeMethod<Uint8List>('pick');
