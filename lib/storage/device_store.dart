import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'semester_store.dart';

Future<SemesterStore> openDeviceStore() async {
  final directory = await getApplicationSupportDirectory();
  return SemesterStore.open(
    File('${directory.path}${Platform.pathSeparator}campus-life.json'),
  );
}
