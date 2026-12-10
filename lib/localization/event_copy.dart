import '../models/event.dart';
import 'semester_copy.dart';

class EventCopy extends SemesterCopy {
  const EventCopy(super.persian);
  String get events => choose('رویدادها', 'Events');
  String get addEvent => choose('افزودن رویداد', 'Add Event');
  String get edit => choose('ویرایش رویداد', 'Edit Event');
  String get save => choose('ذخیره', 'Save');
  String get eventTitle => choose('عنوان رویداد', 'Event title');
  String get description => choose('توضیحات', 'Description');
  String get location => choose('مکان یا پیوند', 'Location or link');
  String get organizer =>
      choose('برگزارکننده (اختیاری)', 'Organizer (optional)');
  String get category => choose('دسته‌بندی', 'Category');
  String get time => choose('زمان (ساعت:دقیقه)', 'Time (HH:mm)');
  String get poster => choose('انتخاب پوستر', 'Choose poster');
  String get removePoster => choose('حذف پوستر', 'Remove poster');
  String get posterError => choose(
    'پوستر باز نشد. دوباره تلاش کنید.',
    'Could not open poster. Please try again.',
  );
  String get reminder => choose('یادآوری', 'Reminder');
  String get noReminder => choose('بدون یادآوری', 'No reminder');
  String categoryName(EventCategory value) => choose(
    [
      'علمی',
      'کارگاه',
      'سمینار',
      'فرهنگی',
      'ورزشی',
      'شخصی',
      'سایر',
    ][value.index],
    [
      'Academic',
      'Workshop',
      'Seminar',
      'Cultural',
      'Sports',
      'Personal',
      'Other',
    ][value.index],
  );
  String reminderName(int? minutes) => minutes == null
      ? noReminder
      : minutes == 0
      ? choose('هنگام رویداد', 'At event time')
      : '${number(minutes)} ${choose('دقیقه قبل', 'minutes before')}';
  String clock(DateTime value) => number(
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
  );
  (int, int)? parseTime(String value) {
    var text = value.trim();
    for (var i = 0; i < 10; i++) {
      text = text
          .replaceAll('۰۱۲۳۴۵۶۷۸۹'[i], '$i')
          .replaceAll('٠١٢٣٤٥٦٧٨٩'[i], '$i');
    }
    if (!RegExp(r'^\d{1,2}:\d{2}$').hasMatch(text)) return null;
    final parts = text.split(':').map(int.parse).toList();
    return parts[0] < 24 && parts[1] < 60 ? (parts[0], parts[1]) : null;
  }
}
