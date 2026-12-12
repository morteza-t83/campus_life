import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/reminder_timing.dart';

void validateBackupReminder(int? minutes, [DateTime? sourceDate]) {
  if (minutes == null || minutes == reminderOff) return;
  final leadTime = Duration(minutes: minutes);
  if (minutes < 0 || leadTime.inMinutes != minutes) {
    throw const FormatException('Invalid Reminder timing');
  }
  // DateTime enforces its supported timestamp range.
  sourceDate?.subtract(leadTime);
}

void validateBackupDates(Map<String, dynamic> data) {
  const dateFields = {
    'semesters': ['startDate', 'endDate', 'createdAt'],
    'courses': ['createdAt'],
    'assignments': ['createdAt', 'deadline'],
    'projects': ['createdAt'],
    'assessments': ['scheduledAt'],
    'events': ['dateTime'],
  };
  for (final entry in dateFields.entries) {
    for (final record in data[entry.key] as List) {
      for (final field in entry.value) {
        validateBackupDate(record[field]);
      }
      final nested = switch (entry.key) {
        'assignments' => record['extensions'] as List?,
        'projects' => record['phases'] as List,
        _ => null,
      };
      for (final item in nested ?? const []) {
        validateBackupDate(item['deadline']);
      }
    }
  }
}

final _isoDateTime = RegExp(
  r'^([+-]?\d{4,6})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2}):(\d{2})'
  r'(?:[.,]\d+)?(?:Z|[+-](?:[01]\d|2[0-3]):?[0-5]\d)?$',
);

void validateBackupDate(Object? value) {
  final match = _isoDateTime.firstMatch(value as String);
  if (match == null || DateTime.tryParse(value) == null) {
    throw const FormatException('Invalid backup date');
  }
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  if (month < 1 ||
      month > 12 ||
      day < 1 ||
      day > DateTime.utc(year, month + 1, 0).day ||
      int.parse(match[4]!) > 23 ||
      int.parse(match[5]!) > 59 ||
      int.parse(match[6]!) > 59) {
    throw const FormatException('Invalid backup date');
  }
}

Future<void> validateBackupImage(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1);
    try {
      final frame = await codec.getNextFrame();
      frame.image.dispose();
    } finally {
      codec.dispose();
    }
  } on Exception {
    throw const FormatException('Invalid backup image');
  }
}
