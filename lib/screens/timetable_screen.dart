import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';
import '../widgets/record_text.dart';

import '../forms/timetable_session_form.dart';
import '../localization/semester_copy.dart';
import '../localization/timetable_copy.dart';
import '../models/timetable_session.dart';
import '../storage/semester_store.dart';
import '../theme/course_colors.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.onOpenCourses,
    this.now = DateTime.now,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final VoidCallback onOpenCourses;
  final DateTime Function() now;

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  late int _day = widget.now().weekday;

  Future<void> _edit([TimetableSession? session]) async {
    final day = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => TimetableSessionForm(
          store: widget.store,
          copy: widget.copy,
          weekday: _day,
          session: session,
        ),
      ),
    );
    if (mounted && day != null) setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final store = widget.store;
    final theme = Theme.of(context);
    final courses = {
      for (final course in store.activeCourses) course.id: course,
    };
    final weekStart = store.weekStart;
    final now = widget.now();
    final currentMinute = now.hour * 60 + now.minute;
    final sessions =
        store.timetableSessions
            .where(
              (session) =>
                  session.weekday == _day &&
                  courses.containsKey(session.courseId),
            )
            .toList()
          ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    final nextSession = sessions.indexWhere(
      (session) => session.startMinute > currentMinute,
    );
    final markerIndex = _day == now.weekday && sessions.isNotEmpty
        ? (nextSession < 0 ? sessions.length : nextSession)
        : -1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var offset = 0; offset < 7; offset++)
              Expanded(child: _dayButton((weekStart - 1 + offset) % 7 + 1)),
          ],
        ),
        const SizedBox(height: 12),
        for (final (index, session) in sessions.indexed) ...[
          if (index == markerIndex) _currentTime(currentMinute),
          Card(
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            margin: const EdgeInsets.only(bottom: 12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _edit(session),
              child: Builder(
                builder: (context) {
                  final course = courses[session.courseId]!;
                  final accent = courseColors(
                    course.colorHex,
                    theme.brightness,
                  ).accent;
                  return Container(
                    constraints: const BoxConstraints(minHeight: 78),
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: BorderSide(color: accent, width: 4),
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final stacked =
                            constraints.maxWidth < 270 ||
                            MediaQuery.textScalerOf(context).scale(14) > 18;
                        final courseDetails = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RecordText(
                              course.title,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            RecordText(
                              [
                                course.instructor,
                                session.room,
                              ].where((value) => value.isNotEmpty).join(' • '),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (!session.weekly)
                              Text(
                                copy.choose('بدون تکرار', 'Does not repeat'),
                              ),
                          ],
                        );
                        final time = Text(
                          '${timetableClock(context, session.startMinute)} – ${timetableClock(context, session.endMinute)}',
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: accent,
                          ),
                        );
                        return stacked
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  courseDetails,
                                  const SizedBox(height: 4),
                                  time,
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(child: courseDetails),
                                  const SizedBox(width: 8),
                                  time,
                                ],
                              );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
        if (markerIndex == sessions.length) _currentTime(currentMinute),
        if (sessions.isEmpty)
          EmptyState(
            icon: Icons.calendar_today_outlined,
            title: copy.choose(
              'برنامه شما خالی است',
              'Your timetable is empty',
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: courses.isEmpty ? widget.onOpenCourses : () => _edit(),
          icon: const Icon(Icons.add),
          label: Text(
            courses.isEmpty
                ? copy.choose('درس‌ها', 'Courses')
                : copy.choose('افزودن جلسه', 'Add session'),
          ),
        ),
      ],
    );
  }

  Widget _dayButton(int day) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = day == _day;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
        selected: selected,
        button: true,
        label: timetableDay(widget.copy, day),
        excludeSemantics: true,
        onTap: () => setState(() => _day = day),
        child: InkWell(
          key: ValueKey('timetable-day-$day'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() => _day = day),
          child: Ink(
            height: 44,
            decoration: BoxDecoration(
              color: selected ? colors.primary : colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? colors.primary : colors.outlineVariant,
              ),
            ),
            child: Center(
              child: Text(
                timetableDay(widget.copy, day, short: true),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: selected ? colors.onPrimary : colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _currentTime(int minute) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            '${widget.copy.choose('زمان جاری', 'Now')} ${timetableClock(context, minute)}',
            style: theme.textTheme.labelSmall?.copyWith(color: color),
          ),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: color)),
        ],
      ),
    );
  }
}
