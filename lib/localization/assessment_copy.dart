import '../models/assessment.dart';
import 'semester_copy.dart';

class AssessmentCopy extends SemesterCopy {
  const AssessmentCopy(super.persian);
  @override
  String get add => choose('افزودن آزمون', 'Add Assessment');
  String get editAssessment => choose('ویرایش آزمون', 'Edit Assessment');
  @override
  String get title => choose('عنوان آزمون', 'Assessment title');
  String get requiredField =>
      choose('این قسمت را وارد کنید.', 'Enter this field.');
  String get type => choose('نوع آزمون', 'Assessment type');
  String get time => choose('زمان (ساعت:دقیقه)', 'Time (HH:mm)');
  String get location => choose('مکان', 'Location');
  String get save => choose('ذخیره', 'Save');
  String typeName(AssessmentType value) => choose(
    ['میان‌ترم', 'پایان‌ترم', 'آزمونک'][value.index],
    ['Midterm', 'Final', 'Quiz'][value.index],
  );
  String get seat => choose('شماره صندلی (اختیاری)', 'Seat (optional)');
  String get topics => choose('مباحث (اختیاری)', 'Topics (optional)');
  String get notes => choose('یادداشت‌ها (اختیاری)', 'Notes (optional)');
  String get preparation => choose('میزان آمادگی (%)', 'Preparation (%)');
  String get preparationError => choose(
    'میزان آمادگی باید بین ۰ تا ۱۰۰ باشد.',
    'Preparation must be between 0 and 100.',
  );
  String get empty => choose('هنوز آزمونی ثبت نشده', 'No Assessments yet');
  @override
  String get saveError => choose('ذخیره انجام نشد.', 'Could not save.');
}
