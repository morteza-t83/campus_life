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
  String get questionsLabel => choose('تعداد سوالات', 'Question count');
  String get checklistLabel => choose('فهرست کارها', 'Checklist');
  String get itemLabel => choose('کار جدید', 'New item');
  String get complete => choose('تکمیل تمرین', 'Complete assignment');
  String get reopen => choose('بازگشایی تمرین', 'Reopen assignment');
  String get defer => choose('فعلاً نه', 'Not now');
  String get completionPrompt => choose(
    'همه کارها انجام شده‌اند. تمرین تکمیل شود؟',
    'All items are done. Mark this assignment complete?',
  );
  String get invalidNumber => choose('عدد نامعتبر است', 'Enter a valid number');
  String status(String name) => switch (name) {
    'completed' => choose('تکمیل شده', 'Completed'),
    'overdue' => choose('دیرکرد', 'Overdue'),
    'inProgress' => choose('در حال انجام', 'In Progress'),
    _ => choose('شروع نشده', 'Not Started'),
  };
  String assignmentSummary(int open, int total) => choose(
    '${number(open)} تمرین باز از ${number(total)}',
    '$open open of $total Assignments',
  );
}
