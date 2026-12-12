import '../models/activity.dart';
import 'semester_copy.dart';

({String title, String body}) reminderCopy(
  SemesterCopy copy,
  Activity source,
  String? courseName,
  DateTime delivery,
) {
  final remaining = source.date.difference(delivery);
  final (count, faUnit, enUnit) = switch (remaining.inMinutes) {
    final minutes when minutes % 1440 == 0 => (remaining.inDays, 'روز', 'day'),
    final minutes when minutes % 60 == 0 => (remaining.inHours, 'ساعت', 'hour'),
    final minutes => (minutes, 'دقیقه', 'minute'),
  };
  final faDuration = '${copy.number(count)} $faUnit';
  final enDuration = '$count $enUnit${count == 1 ? '' : 's'}';
  final hasDeadline =
      source.type == ActivityType.assignment ||
      source.type == ActivityType.phase;
  final timing = switch ((hasDeadline, remaining == Duration.zero)) {
    (true, true) => copy.choose('مهلت همین حالاست', 'Due now'),
    (false, true) => copy.choose('همین حالا شروع می‌شود', 'Starts now'),
    (true, false) => copy.choose(
      '$faDuration تا مهلت تحویل',
      'Due in $enDuration',
    ),
    (false, false) => copy.choose(
      '$faDuration تا شروع',
      'Starts in $enDuration',
    ),
  };
  return (
    title: '${copy.activityType(source.type)}: ${source.title}',
    body: [?courseName, timing].join(' · '),
  );
}
