import 'package:flutter/material.dart';

import '../models/activity.dart';
import 'activity_route.dart';

import '../forms/assignment_form.dart';
import '../forms/assessment_form.dart';
import '../forms/course_form.dart';
import '../forms/project_form.dart';
import '../forms/timetable_session_form.dart';
import '../localization/assessment_copy.dart';
import '../localization/assignment_copy.dart';
import '../localization/course_copy.dart';
import '../localization/event_copy.dart';
import '../localization/project_copy.dart';
import '../localization/semester_copy.dart';
import '../localization/timetable_copy.dart';
import '../models/course.dart';
import '../models/timetable_session.dart';
import '../models/assignment.dart';
import '../theme/course_colors.dart';
import '../widgets/surface_panel.dart';
import '../storage/semester_store.dart';
import '../widgets/record_text.dart';

typedef _Entry = ({
  String title,
  DateTime date,
  IconData icon,
  VoidCallback open,
  double? progress,
  String? status,
  bool highlighted,
});

class Dashboard extends StatefulWidget {
  const Dashboard({
    super.key,
    required this.store,
    required this.copy,
    required this.now,
    required this.onEvent,
    required this.onTimetable,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final DateTime now;
  final Future<void> Function([String?]) onEvent;
  final VoidCallback onTimetable;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  SemesterStore get store => widget.store;
  SemesterCopy get copy => widget.copy;
  AssignmentCopy get assignmentCopy => AssignmentCopy(copy.persian);
  AssessmentCopy get assessmentCopy => AssessmentCopy(copy.persian);
  ProjectCopy get projectCopy => ProjectCopy(copy.persian);

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  Future<void> _forCourse(Widget Function(String) form) async {
    final courses = store.activeCourses;
    if (courses.isEmpty) return;
    final id = courses.length == 1
        ? courses.single.id
        : await showDialog<String>(
            context: context,
            builder: (context) => SimpleDialog(
              title: Text(copy.choose('انتخاب درس', 'Select Course')),
              children: [
                for (final course in courses)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, course.id),
                    child: RecordText(course.title),
                  ),
              ],
            ),
          );
    if (mounted && id != null) await _open(form(id));
  }

  List<_Entry> _deadlines(List<Course> courses) => [
    for (final course in courses) ...[
      for (final item in store.assignmentsFor(course.id))
        if (!item.isCompleted)
          (
            title: item.title,
            date: item.effectiveDeadline,
            icon: Icons.assignment_outlined,
            highlighted: item.statusAt(widget.now) == AssignmentStatus.extended,
            progress: item.progress,
            status: assignmentCopy.statusLabel(item.statusAt(widget.now)),
            open: () => _open(
              activityDetails(
                store: store,
                id: item.id,
                copy: copy,
                type: ActivityType.assignment,
              ),
            ),
          ),
      for (final project in store.projectsForCourse(course.id))
        for (final phase in project.phases)
          if (!phase.isCompleted)
            (
              title: phase.title,
              date: phase.deadline,
              icon: Icons.flag_outlined,
              highlighted: false,
              progress: phase.progress,
              status: null,
              open: () => _open(
                activityDetails(
                  store: store,
                  projectId: project.id,
                  id: phase.id,
                  copy: copy,
                  type: ActivityType.phase,
                ),
              ),
            ),
    ],
  ];

  ThemeData get theme => Theme.of(context);
  ColorScheme get colors => theme.colorScheme;

  Widget _section(
    String title,
    List<Widget> rows,
    String empty, {
    Widget? action,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ?action,
          ],
        ),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(empty, style: theme.textTheme.bodyMedium),
          )
        else
          ...rows,
      ],
    ),
  );

  Widget _entry(_Entry item) {
    final assessment = item.icon == Icons.star_outline;
    final palette = courseColors(
      assessment ? '#7C3AED' : '#D97706',
      theme.brightness,
    );
    final darkAssessment = assessment && theme.brightness == Brightness.dark;
    final titleColor = darkAssessment
        ? Colors.white
        : assessment
        ? palette.accent
        : colors.onSurface;
    final date = item.date.toLocal();
    return _card(
      color: assessment ? palette.fill : null,
      borderColor: assessment ? palette.accent : null,
      child: InkWell(
        onTap: item.open,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: RecordText(
                      item.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                    ),
                  ),
                  if (item.highlighted && item.status != null)
                    _badge(
                      item.status!,
                      theme.brightness == Brightness.dark
                          ? palette.accent
                          : const Color(0xff92400e),
                      palette.fill,
                    )
                  else if (item.progress == null)
                    Icon(
                      item.icon,
                      color: assessment ? titleColor : colors.primary,
                    ),
                ],
              ),
              Text(
                '${copy.date(date)} · ${copy.clock(date)}'
                '${item.status != null && !item.highlighted ? ' · ${item.status}' : ''}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: assessment ? titleColor : colors.onSurfaceVariant,
                ),
              ),
              if (item.progress case final progress?) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: colors.outlineVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, Color accent, Color fill) => Container(
    margin: const EdgeInsetsDirectional.only(start: 8),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(color: accent),
    ),
  );

  Widget _sessionCard(TimetableSession session, Course course, int weekday) {
    final palette = courseColors(course.colorHex, theme.brightness);
    return _card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _open(
          TimetableSessionForm(
            store: store,
            copy: copy,
            weekday: weekday,
            session: session,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: IntrinsicHeight(
            child: Row(
              children: [
                if (copy.persian) ...[
                  Container(
                    width: 5,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RecordText(
                        course.title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (course.instructor.isNotEmpty ||
                          session.room.isNotEmpty)
                        RecordText(
                          [
                            course.instructor,
                            session.room,
                          ].where((value) => value.isNotEmpty).join(' • '),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      Text(
                        '${timetableClock(context, session.startMinute)} – ${timetableClock(context, session.endMinute)}',
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                _badge(
                  '${copy.number(course.credits)} ${copy.credits}',
                  palette.accent,
                  palette.fill,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now.toLocal();
    final courses = store.activeCourses;
    final courseById = {for (final course in courses) course.id: course};
    final assignments = courses.expand(
      (course) => store.assignmentsFor(course.id),
    );
    final projects = courses.expand(
      (course) => store.projectsForCourse(course.id),
    );
    final assessments = courses.expand(
      (course) => store.assessmentsFor(course.id),
    );
    final deadlines = _deadlines(courses)
      ..removeWhere((item) => item.date.isBefore(now))
      ..sort((a, b) => a.date.compareTo(b.date));
    final sessions =
        store.timetableSessions
            .where(
              (session) =>
                  session.weekday == now.weekday &&
                  courseById.containsKey(session.courseId),
            )
            .toList()
          ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    final upcoming =
        <_Entry>[
            for (final item in assessments)
              (
                title: item.title,
                date: item.scheduledAt,
                icon: Icons.star_outline,
                highlighted: true,
                progress: null,
                status: null,
                open: () => _open(
                  activityDetails(
                    store: store,
                    id: item.id,
                    copy: copy,
                    type: ActivityType.assessment,
                  ),
                ),
              ),
            for (final event in store.events)
              (
                title: event.title,
                date: event.dateTime,
                icon: Icons.event_outlined,
                highlighted: false,
                progress: null,
                status: null,
                open: () => widget.onEvent(event.id),
              ),
          ]
          ..removeWhere((item) => item.date.isBefore(now))
          ..sort((a, b) => a.date.compareTo(b.date));
    final activityCount =
        assignments.length +
        projects.length +
        assessments.length +
        store.events.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _count(
              activityCount,
              copy.choose('فعالیت‌ها', 'Activities'),
              colors.primary,
            ),
            const SizedBox(width: 8),
            _count(
              courses.length,
              copy.choose('درس‌ها', 'Courses'),
              courseColors('#0D9488', theme.brightness).accent,
            ),
            const SizedBox(width: 8),
            _count(
              sessions.length,
              copy.choose('کلاس امروز', 'Today’s Classes'),
              colors.primary,
            ),
          ],
        ),
        if (store.activeSemester != null && courses.isEmpty)
          Text(copy.noCourses),
        _section(
          copy.choose('برنامه امروز', 'Today’s Timetable'),
          [
            for (final session in sessions)
              _sessionCard(session, courseById[session.courseId]!, now.weekday),
          ],
          copy.choose('امروز کلاسی ندارید', 'No classes today'),
          action: TextButton(
            onPressed: widget.onTimetable,
            child: Text(copy.choose('برنامه کامل', 'Full Schedule')),
          ),
        ),
        _section(copy.choose('نزدیک‌ترین مهلت', 'Nearest Deadline'), [
          if (deadlines.isNotEmpty) _entry(deadlines.first),
        ], copy.choose('مهلت پیش رویی نیست', 'No upcoming deadlines')),
        _section(
          copy.choose(
            'آزمون‌ها و رویدادهای پیش رو',
            'Upcoming Assessments and Events',
          ),
          [for (final item in upcoming) _entry(item)],
          copy.choose(
            'برنامه پیش رویی نیست',
            'No upcoming Assessments or Events',
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (store.activeSemester != null)
              ActionChip(
                label: Text(CourseCopy(copy.persian).addCourse),
                onPressed: () => _open(
                  CourseForm(store: store, copy: CourseCopy(copy.persian)),
                ),
              ),
            if (courses.isNotEmpty) ...[
              ActionChip(
                label: Text(assignmentCopy.addAssignment),
                onPressed: () => _forCourse(
                  (id) => AssignmentForm(
                    store: store,
                    courseId: id,
                    copy: assignmentCopy,
                  ),
                ),
              ),
              ActionChip(
                label: Text(projectCopy.addProject),
                onPressed: () => _forCourse(
                  (id) => ProjectForm(
                    store: store,
                    courseId: id,
                    copy: projectCopy,
                  ),
                ),
              ),
              ActionChip(
                label: Text(assessmentCopy.add),
                onPressed: () => _forCourse(
                  (id) => AssessmentForm(
                    store: store,
                    courseId: id,
                    copy: assessmentCopy,
                  ),
                ),
              ),
              ActionChip(
                label: Text(copy.choose('افزودن کلاس', 'Add Session')),
                onPressed: () => _open(
                  TimetableSessionForm(
                    store: store,
                    copy: copy,
                    weekday: now.weekday,
                  ),
                ),
              ),
            ],
            ActionChip(
              label: Text(EventCopy(copy.persian).addEvent),
              onPressed: () => widget.onEvent(),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _card({required Widget child, Color? color, Color? borderColor}) =>
      SurfacePanel(
        radius: 14,
        margin: const EdgeInsets.only(bottom: 10),
        padding: EdgeInsets.zero,
        color:
            color ??
            (theme.brightness == Brightness.dark
                ? const Color(0xff1f2937)
                : colors.surface),
        borderColor: borderColor,
        children: [child],
      );

  Widget _count(int value, String label, Color accent) => Expanded(
    child: _card(
      child: Container(
        constraints: const BoxConstraints(minHeight: 74),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            Text(
              copy.number(value),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
