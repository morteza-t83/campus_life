import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../localization/semester_copy.dart';
import '../localization/timetable_copy.dart';
import '../storage/semester_store.dart';
import '../models/activity.dart';
import '../storage/activity_sources.dart';
import '../widgets/activity_presentation.dart';
import 'activity_route.dart';
import '../widgets/record_text.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.onOpenEvent,
    required this.onAddEvent,
    required this.onCreateSemester,
    required this.now,
  });

  final SemesterStore store;
  final DateTime Function() now;
  final SemesterCopy copy;
  final Future<void> Function(String) onOpenEvent;
  final Future<void> Function() onAddEvent;
  final Future<void> Function() onCreateSemester;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selected = _day(widget.now());
  bool _weekly = false;
  ActivityType? _type;
  String? _courseId;

  SemesterCopy get copy => widget.copy;
  SemesterStore get store => widget.store;

  // UTC dates here represent calendar cells, independent of DST.
  static DateTime _day(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  Date _displayDate(DateTime day) {
    final date = Gregorian.fromDateTime(day);
    return copy.persian ? date.toJalali() : date;
  }

  DateTime _weekOf(DateTime day, int weekStart) =>
      day.subtract(Duration(days: (day.weekday - weekStart) % 7));

  void _navigate(int direction) {
    setState(() {
      if (_weekly) {
        _selected = _selected.add(Duration(days: direction * 7));
      } else {
        _selected = _day(
          _displayDate(_selected).withDay(1).addMonths(direction).toDateTime(),
        );
      }
    });
  }

  Future<void> _open(Activity item) async {
    await openActivity(context, store, copy, item, widget.onOpenEvent);
    if (mounted) setState(() {});
  }

  Widget _filter<T>({
    required String label,
    required T value,
    required Map<T, String> options,
    required ValueChanged<T?> onChanged,
  }) => DropdownButtonFormField<T>(
    key: ValueKey((label, value)),
    initialValue: value,
    isExpanded: true,
    style: Theme.of(context).textTheme.bodyMedium,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final entry in options.entries)
        DropdownMenuItem(
          value: entry.key,
          child: Text(
            entry.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
    onChanged: onChanged,
  );

  Widget _surface({required Widget child, double radius = 16}) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.brightness == Brightness.dark
          ? Color.alphaBlend(
              colors.primary.withValues(alpha: 0.06),
              colors.surface,
            )
          : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _cell(DateTime day, DateTime today, List<Activity> activities) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = day == _selected;
    final isToday = day == today;
    final types = activities.map((item) => item.type).toSet();
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    final label = [
      copy.date(day),
      if (isToday) copy.choose('امروز', 'Today'),
      for (final type in types) type.label(copy),
    ].join(' · ');
    return Semantics(
      selected: selected,
      child: Tooltip(
        message: label,
        child: InkWell(
          key: ValueKey('calendar-day-${day.toIso8601String()}'),
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => _selected = day),
          child: Ink(
            height: 44,
            decoration: BoxDecoration(
              color: selected ? colors.primary : null,
              border: isToday ? Border.all(color: colors.primary) : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  copy.number(_displayDate(day).day),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: foreground,
                    decoration: isToday ? TextDecoration.underline : null,
                    decorationColor: foreground,
                  ),
                ),
                if (types.isNotEmpty)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected ? colors.surface : null,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Wrap(
                        spacing: 2,
                        children: [
                          for (final type in types)
                            Icon(
                              Icons.circle,
                              size: 4,
                              color: type.color(colors),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<DateTime, List<Activity>> _activitiesByDay(
    Set<String> courseIds,
    String courseId,
  ) {
    final activities =
        activitySources(store, courseIds)
            .where(
              (item) =>
                  (_type == null || item.type == _type) &&
                  (courseId.isEmpty || item.courseId == courseId),
            )
            .toList()
          ..sort((a, b) {
            final time = a.date.hour * 60 + a.date.minute;
            final otherTime = b.date.hour * 60 + b.date.minute;
            final comparison = time.compareTo(otherTime);
            return comparison == 0 ? a.title.compareTo(b.title) : comparison;
          });
    final byDay = <DateTime, List<Activity>>{};
    for (final item in activities) {
      (byDay[_day(item.date)] ??= []).add(item);
    }
    return byDay;
  }

  Widget _grid(BuildContext context, Map<DateTime, List<Activity>> byDay) {
    final theme = Theme.of(context);
    final today = _day(widget.now());
    final weekStart = store.weekStart;
    final month = _displayDate(_selected).withDay(1);
    final monthStart = _day(month.toDateTime());
    final first = _weekOf(_weekly ? _selected : monthStart, weekStart);
    final monthOffset = monthStart.difference(first).inDays;
    final rows = _weekly ? 1 : (monthOffset + month.monthLength + 6) ~/ 7;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final monthLabel = switch (month) {
      Jalali date => '${date.formatter.mN} ${copy.number(date.year)}',
      _ => MaterialLocalizations.of(context).formatMonthYear(monthStart),
    };
    return _surface(
      child: Container(
        constraints: BoxConstraints(minHeight: _weekly ? 230 : 0),
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: copy.choose('بازه قبل', 'Previous period'),
                  onPressed: () => _navigate(-1),
                  icon: Icon(rtl ? Icons.chevron_right : Icons.chevron_left),
                ),
                Flexible(child: Text(monthLabel, textAlign: TextAlign.center)),
                IconButton(
                  tooltip: copy.choose('بازه بعد', 'Next period'),
                  onPressed: () => _navigate(1),
                  icon: Icon(rtl ? Icons.chevron_left : Icons.chevron_right),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: Text(copy.choose('ماه', 'Month')),
                  selected: !_weekly,
                  onSelected: (_) => setState(() => _weekly = false),
                ),
                ChoiceChip(
                  label: Text(copy.choose('هفته', 'Week')),
                  selected: _weekly,
                  onSelected: (_) => setState(() => _weekly = true),
                ),
                TextButton(
                  onPressed: () => setState(() => _selected = today),
                  child: Text(copy.choose('امروز', 'Today')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var index = 0; index < 7; index++)
                  Expanded(
                    child: Center(
                      child: Text(
                        timetableDay(
                          copy,
                          (weekStart + index - 1) % 7 + 1,
                          short: true,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (var row = 0; row < rows; row++)
              Row(
                children: [
                  for (var column = 0; column < 7; column++)
                    Expanded(
                      child: Builder(
                        builder: (_) {
                          final day = first.add(
                            Duration(days: row * 7 + column),
                          );
                          final inMonth = day.difference(monthStart).inDays;
                          if (!_weekly &&
                              (inMonth < 0 || inMonth >= month.monthLength)) {
                            return const SizedBox(height: 44);
                          }
                          return _cell(day, today, byDay[day] ?? const []);
                        },
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final courses = {
      for (final course in store.activeCourses) course.id: course.title,
    };
    final courseId = courses.containsKey(_courseId) ? _courseId! : '';
    final byDay = _activitiesByDay(courses.keys.toSet(), courseId);
    final selectedActivities = byDay[_selected] ?? const <Activity>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _grid(context, byDay),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _filter<ActivityType?>(
                label: copy.choose('نوع فعالیت', 'Activity type'),
                value: _type,
                options: {
                  null: copy.choose('همه فعالیت‌ها', 'All activities'),
                  for (final type in ActivityType.values)
                    type: type.label(copy),
                },
                onChanged: (value) => setState(() => _type = value),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _filter<String>(
                label: copy.choose('درس', 'Course'),
                value: courseId,
                options: {
                  '': copy.choose('همه درس‌ها', 'All courses'),
                  ...courses,
                },
                onChanged: (value) => setState(() => _courseId = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          '${timetableDay(copy, _selected.weekday)} · ${copy.date(_selected)}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (selectedActivities.isEmpty)
          Text(
            copy.choose(
              'فعالیتی برای این روز نیست.',
              'No activities for this day.',
            ),
          ),
        for (final item in selectedActivities)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _surface(
              radius: 12,
              child: ListTile(
                leading: SizedBox(
                  width: 30,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 4,
                        height: 36,
                        decoration: BoxDecoration(
                          color: item.type.color(colors),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Icon(
                        item.type.icon,
                        size: 20,
                        color: item.type.color(colors),
                      ),
                    ],
                  ),
                ),
                title: RecordText(item.title),
                subtitle: Text(
                  [item.type.label(copy), ?courses[item.courseId]].join(' · '),
                ),
                trailing: item.type == ActivityType.phase
                    ? null
                    : Text(
                        copy.clock(item.date),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: item.type.color(colors),
                        ),
                      ),
                onTap: () => _open(item),
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () async {
              await widget.onAddEvent();
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.add),
            label: Text(copy.choose('افزودن رویداد', 'Add Event')),
          ),
        ),
        if (store.activeSemester == null && store.events.isEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () async {
                await widget.onCreateSemester();
                if (mounted) setState(() {});
              },
              child: Text(copy.add),
            ),
          ),
      ],
    );
  }
}
