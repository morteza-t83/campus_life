import 'semester_copy.dart';

class CourseCopy extends SemesterCopy {
  const CourseCopy(super.persian);
  String get courses => choose('درس‌های تحصیلی', 'Courses');
  String get addCourse => choose('افزودن درس', 'Add Course');
  String get editCourse => choose('ویرایش درس', 'Edit Course');
  String get save => choose('ذخیره درس', 'Save Course');
  String get courseTitle => choose('عنوان درس', 'Course title');
  String get code => choose('کد درس', 'Course code');
  String get instructor => choose('استاد', 'Instructor');
  String get room =>
      choose('کلاس پیش‌فرض (اختیاری)', 'Default room (optional)');
  String get color => choose('رنگ درس', 'Course color');
  String get requiredField =>
      choose('این قسمت را وارد کنید.', 'Enter this field.');
  String get creditError => choose(
    'تعداد واحد باید بین ۱ تا ۶ باشد.',
    'Credits must be between 1 and 6.',
  );
  List<String> get tabs => [
    choose('نمای کلی', 'Overview'),
    choose('تمرین‌ها', 'Assignments'),
    choose('پروژه‌ها', 'Projects'),
    choose('آزمون‌ها', 'Exams'),
  ];
  String summary(int count, int credits) => choose(
    '${number(count)} درس · ${number(credits)} واحد',
    '$count Courses · $credits credits',
  );
  String get noActivities =>
      choose('هنوز فعالیتی ثبت نشده', 'No activities yet');
  String get activityHelp => choose(
    'تمرین‌ها، پروژه‌ها و آزمون‌های این درس اینجا نمایش داده می‌شوند.',
    'Assignments, Projects and Exams for this Course will appear here.',
  );
  String get activityPending => choose(
    'ثبت این فعالیت هنوز در دسترس نیست.',
    'Creating this activity is not available yet.',
  );
  String get courseInfo => choose('اطلاعات درس', 'Course information');
}
