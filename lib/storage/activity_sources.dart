import '../models/activity.dart';
import '../models/assessment.dart';
import '../models/reminder_timing.dart';
import 'semester_store.dart';

Iterable<Activity> activitySources(
  SemesterStore store,
  Set<String> courseIds,
) sync* {
  for (final item in store.assignments) {
    if (!courseIds.contains(item.courseId)) continue;
    yield (
      type: ActivityType.assignment,
      id: item.id,
      title: item.title,
      date: item.effectiveDeadline.toLocal(),
      completed: item.isCompleted,
      reminderMinutes: null,
      courseId: item.courseId,
      projectId: null,
    );
  }
  for (final courseId in courseIds) {
    for (final project in store.projectsForCourse(courseId)) {
      for (final phase in project.phases) {
        yield (
          type: ActivityType.phase,
          id: phase.id,
          title: phase.title,
          date: phase.deadline,
          completed: phase.isCompleted,
          reminderMinutes: null,
          courseId: courseId,
          projectId: project.id,
        );
      }
    }
  }
  for (final item in store.assessments) {
    if (!courseIds.contains(item.courseId)) continue;
    yield (
      type: item.type == AssessmentType.quiz
          ? ActivityType.quiz
          : ActivityType.assessment,
      id: item.id,
      title: item.title,
      date: item.scheduledAt,
      completed: false,
      reminderMinutes: null,
      courseId: item.courseId,
      projectId: null,
    );
  }
  for (final event in store.events) {
    yield (
      type: ActivityType.event,
      id: event.id,
      title: event.title,
      date: event.dateTime,
      completed: false,
      reminderMinutes: event.useDefaultReminder
          ? null
          : event.reminderMinutes ?? reminderOff,
      courseId: null,
      projectId: null,
    );
  }
}
