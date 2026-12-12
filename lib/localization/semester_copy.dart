import 'package:shamsi_date/shamsi_date.dart';

import '../models/semester.dart';

class SemesterCopy {
  const SemesterCopy(this.persian);
  final bool persian;

  String choose(String fa, String en) => persian ? fa : en;
  String get dataManagement => choose('مدیریت داده‌ها', 'Data Management');
  String get heading => choose('نیم‌سال تحصیلی', 'Semester');
  String get emptyTitle => choose('اولین نیم‌سال شما', 'Your first Semester');
  String get emptyBody => choose(
    'برای شروع، نیم‌سال تحصیلی خود را ایجاد کنید. اطلاعات شما روی همین دستگاه ذخیره می‌شود.',
    'Create your academic term to get started. Your data stays on this device.',
  );
  String get add => choose('ایجاد نیم‌سال جدید', 'Create Semester');
  String get title => choose('عنوان نیم‌سال', 'Semester title');
  String get titleHint => choose('نیم‌سال اول ۱۴۰۵', 'Fall 2026');
  String get start => choose('تاریخ شروع', 'Start date');
  String get end => choose('تاریخ پایان', 'End date');
  String get dateHint => choose('۱۴۰۵/۰۷/۰۱', '2026/09/23');
  String get dateHelp => choose('شمسی · سال/ماه/روز', 'Gregorian · YYYY/MM/DD');
  String get requiredTitle =>
      choose('عنوان نیم‌سال را وارد کنید.', 'Enter a Semester title.');
  String get invalidDate => choose(
    'تاریخ معتبر با قالب سال/ماه/روز وارد کنید.',
    'Enter a valid date as YYYY/MM/DD.',
  );
  String get invalidOrder => choose(
    'پایان نباید پیش از شروع باشد.',
    'End date cannot precede start date.',
  );
  String get cancel => choose('انصراف', 'Cancel');
  String get saving => choose('در حال ذخیره…', 'Saving…');
  String get saveError => choose(
    'ذخیره انجام نشد. دوباره تلاش کنید.',
    'Could not save. Please try again.',
  );
  String get loadError => choose(
    'اطلاعات محلی باز نشد. دوباره تلاش کنید.',
    'Could not open local data. Please try again.',
  );
  String get retry => choose('تلاش دوباره', 'Retry');
  String get lightTheme => choose('روشن', 'Light');
  String get darkTheme => choose('تاریک', 'Dark');
  String get systemTheme => choose('سیستم', 'System');
  String get current => choose('ترم جاری', 'Current term');
  String get noCourses => choose(
    'هنوز درسی در این نیم‌سال ندارید.',
    'This Semester has no Courses yet.',
  );
  String get credits => choose('واحد', 'credits');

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

  String range(Semester semester) =>
      '${date(semester.startDate)} — ${date(semester.endDate)}';
}
