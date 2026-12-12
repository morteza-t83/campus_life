import '../models/activity.dart';
import '../models/semester.dart';
import 'locale_formats.dart';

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

  String activityType(ActivityType type) => switch (type) {
    ActivityType.assignment => choose('تمرین', 'Assignment'),
    ActivityType.phase => choose('مرحله پروژه', 'Project Phase'),
    ActivityType.assessment => choose('آزمون', 'Assessment'),
    ActivityType.quiz => choose('آزمونک', 'Quiz'),
    ActivityType.event => choose('رویداد', 'Event'),
  };

  LocaleFormats get _formats => LocaleFormats(persian);

  String number(Object value) => _formats.number(value);
  String normalizeDigits(String input) => _formats.normalizeDigits(input);
  String clock(DateTime value) => _formats.clock(value);
  (int, int)? parseTime(String value) => _formats.parseTime(value);
  DateTime? parseDate(String input) => _formats.parseDate(input);
  String date(DateTime value) => _formats.date(value);

  String range(Semester semester) =>
      '${date(semester.startDate)} — ${date(semester.endDate)}';
}
