import 'package:shamsi_date/shamsi_date.dart';

class LocaleFormats {
  const LocaleFormats(this.persian);

  final bool persian;

  String number(Object value) {
    final text = value.toString();
    if (!persian) return text;
    return text.replaceAllMapped(
      RegExp('[0-9]'),
      (match) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(match[0]!)],
    );
  }

  String normalizeDigits(String input) {
    var normalized = input;
    for (var i = 0; i < 10; i++) {
      normalized = normalized
          .replaceAll('۰۱۲۳۴۵۶۷۸۹'[i], '$i')
          .replaceAll('٠١٢٣٤٥٦٧٨٩'[i], '$i');
    }
    return normalized;
  }

  String clock(DateTime value) => number(
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
  );

  (int, int)? parseTime(String value) {
    final text = normalizeDigits(value.trim());
    if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(text)) return null;
    final parts = text.split(':').map(int.parse).toList();
    return parts[0] < 24 && parts[1] < 60 ? (parts[0], parts[1]) : null;
  }

  DateTime? parseDate(String input) {
    final normalized = normalizeDigits(input.trim());
    if (!RegExp(r'^\d{4}/\d{1,2}/\d{1,2}$').hasMatch(normalized)) return null;
    final parts = normalized.split('/').map(int.parse).toList();
    try {
      final date = persian
          ? Jalali(parts[0], parts[1], parts[2]).toGregorian()
          : Gregorian(parts[0], parts[1], parts[2]);
      return DateTime.utc(date.year, date.month, date.day);
    } on DateException {
      return null;
    }
  }

  String date(DateTime value) {
    final gregorian = Gregorian(value.year, value.month, value.day);
    final Date date = persian ? gregorian.toJalali() : gregorian;
    return number(
      '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}',
    );
  }
}
