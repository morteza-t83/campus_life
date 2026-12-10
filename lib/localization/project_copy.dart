import 'course_copy.dart';

class ProjectCopy extends CourseCopy {
  const ProjectCopy(super.persian);

  String get projects => choose('پروژه‌ها', 'Projects');
  String get addProject => choose('افزودن پروژه', 'Add Project');
  String get editProject => choose('ویرایش پروژه', 'Edit Project');
  String get projectTitle => choose('عنوان پروژه', 'Project title');
  String get description => choose('توضیحات', 'Description');
  String get phases => choose('مراحل', 'Phases');
  String get addPhase => choose('افزودن مرحله', 'Add Phase');
  String get editPhase => choose('ویرایش مرحله', 'Edit Phase');
  String get phaseTitle => choose('عنوان مرحله', 'Phase title');
  String get deadline => choose('مهلت', 'Deadline');
  String get tasks => choose('کارها', 'Tasks');
  String get addTask => choose('افزودن کار', 'Add task');
  String get taskTitle => choose('عنوان کار', 'Task title');
  String get saveProject => choose('ذخیره پروژه', 'Save Project');
  String get savePhase => choose('ذخیره مرحله', 'Save Phase');
  String get noProjects => choose('هنوز پروژه‌ای ثبت نشده', 'No Projects yet');
  String get noPhases => choose('هنوز مرحله‌ای ثبت نشده', 'No Phases yet');
  String get noTasks => choose('هنوز کاری ثبت نشده', 'No tasks yet');
  String get completePhase => choose('تکمیل مرحله', 'Complete Phase');
  String get reopenPhase => choose('بازگشایی مرحله', 'Reopen Phase');
  String get completed => choose('تکمیل شده', 'Completed');
  String get open => choose('باز', 'Open');
  String get confirmCompletion => choose(
    'همه کارها انجام شده‌اند. این مرحله تکمیل شود؟',
    'All tasks are done. Mark this phase complete?',
  );
  String get notNow => choose('فعلاً نه', 'Not now');
  String get moveEarlier => choose('انتقال به قبل', 'Move earlier');
  String get moveLater => choose('انتقال به بعد', 'Move later');
  String progress(int checked, int total) => choose(
    '${number(checked)} از ${number(total)} کار',
    '$checked of $total tasks',
  );
  String projectCount(int count) =>
      choose('${number(count)} پروژه', '$count Projects');
}
