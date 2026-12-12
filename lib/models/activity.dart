enum ActivityType { assignment, phase, assessment, quiz, event }

typedef Activity = ({
  ActivityType type,
  String id,
  String title,
  DateTime date,
  bool completed,
  int? reminderMinutes,
  String? courseId,
  String? projectId,
});

String activityKey(Activity activity) {
  if (activity.type == ActivityType.phase) {
    return 'phase:${Uri.encodeComponent(activity.projectId!)}:${Uri.encodeComponent(activity.id)}';
  }
  final type = activity.type == ActivityType.quiz
      ? ActivityType.assessment
      : activity.type;
  return '${type.name}:${activity.id}';
}
