import '../models/assignment.dart';
import 'course_copy.dart';

class AssignmentCopy extends CourseCopy {
  const AssignmentCopy(super.persian);
  String get addAssignment => choose('افزودن تمرین', 'Add Assignment');
  String get editAssignment => choose('ویرایش تمرین', 'Edit Assignment');
  String get saveAssignment => choose('ذخیره تمرین', 'Save Assignment');
  String get definitionDate => choose('تاریخ تعریف', 'Definition date');
  String get deadlineTime => choose('ساعت مهلت', 'Deadline time');
  String get invalidTime => choose('ساعت نامعتبر است', 'Enter a valid time');
  String get titleLabel => choose('عنوان تمرین', 'Assignment title');
  String get descriptionLabel => choose('توضیحات', 'Description');
  String get deadlineLabel => choose('مهلت', 'Deadline');
  String get extendDeadline => choose('تمدید مهلت تحویل', 'Extend deadline');
  String get originalDeadline => choose('مهلت اولیه', 'Original deadline');
  String get newDeadline => choose('مهلت جدید', 'New deadline');
  String get extensionReason =>
      choose('توضیحات (اختیاری)', 'Reason (optional)');
  String get extensionHistory => choose('تاریخچه تمدید', 'Extension history');
  String get saveExtension => choose('ثبت تمدید', 'Save extension');
  String get laterDeadline => choose(
    'مهلت جدید باید بعد از مهلت فعلی باشد',
    'Enter a deadline after the current deadline',
  );
  String extensionDuration(Duration duration) {
    final days = number(duration.inDays);
    final hours = number(duration.inHours.remainder(24));
    final minutes = number(duration.inMinutes.remainder(60));
    return choose(
      '$days روز، $hours ساعت، $minutes دقیقه',
      '$days d, $hours h, $minutes min',
    );
  }

  String deadlineDateTime(DateTime deadline) {
    final local = deadline.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${date(local)} ${number('$hour:$minute')}';
  }

  String get questionsLabel => choose('تعداد سوالات', 'Question count');
  String questionLabel(int index) =>
      choose('سوال ${number(index)}', 'Question $index');
  String get checklistLabel => choose('فهرست کارها', 'Checklist');
  String questionChecklist(int checked, int total) => choose(
    'چک‌لیست سوالات (${number(checked)} از ${number(total)})',
    'Question checklist (${number(checked)} of ${number(total)})',
  );
  String get itemLabel => choose('کار جدید', 'New item');
  String get createTask => choose('ساخت کار', 'Create Task');
  String get complete => choose('تکمیل تمرین', 'Complete assignment');
  String get reopen => choose('بازگشایی تمرین', 'Reopen assignment');
  String get defer => choose('فعلاً نه', 'Not now');
  String get completionPrompt => choose(
    'همه کارها انجام شده‌اند. تمرین تکمیل شود؟',
    'All items are done. Mark this assignment complete?',
  );
  String get invalidNumber => choose('عدد نامعتبر است', 'Enter a valid number');
  String status(String name) => statusLabel(
    AssignmentStatus.values.asNameMap()[name] ?? AssignmentStatus.notStarted,
  );

  String statusLabel(AssignmentStatus status) => switch (status) {
    AssignmentStatus.completed => choose('تکمیل شده', 'Completed'),
    AssignmentStatus.overdue => choose('دیرکرد', 'Overdue'),
    AssignmentStatus.extended => choose('تمدید شده', 'Extended'),
    AssignmentStatus.inProgress => choose('در حال انجام', 'In Progress'),
    AssignmentStatus.notStarted => choose('شروع نشده', 'Not Started'),
  };
  String assignmentSummary(int open, int total) => choose(
    '${number(open)} تمرین باز از ${number(total)}',
    '$open open of $total Assignments',
  );
}
