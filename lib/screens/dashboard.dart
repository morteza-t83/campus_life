import 'package:flutter/material.dart';

import '../forms/assignment_form.dart';
import '../forms/assessment_form.dart';
import '../forms/course_form.dart';
import '../forms/project_form.dart';
import '../forms/timetable_session_form.dart';
import '../localization/assessment_copy.dart';
import '../localization/assignment_copy.dart';
import '../localization/course_copy.dart';
import '../localization/project_copy.dart';
import '../localization/semester_copy.dart';
import '../localization/timetable_copy.dart';
import '../models/course.dart';
import '../storage/semester_store.dart';
import '../widgets/record_text.dart';
import 'courses/assessment_details.dart';
import 'courses/assignment_details.dart';
import 'courses/project_details.dart';

typedef _Entry = ({
  String title,
  DateTime date,
  IconData icon,
  VoidCallback open,
  double? progress,
  String? status,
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
            progress: item.progress,
            status: assignmentCopy.status(item.statusAt(widget.now).name),
            open: () => _open(
              AssignmentDetails(
                store: store,
                assignmentId: item.id,
                copy: assignmentCopy,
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
              progress: phase.progress,
              status: null,
              open: () => _open(
                ProjectPhaseDetails(
                  store: store,
                  projectId: project.id,
                  phaseId: phase.id,
                  copy: projectCopy,
                ),
              ),
            ),
    ],
  ];

  Widget _section(
    String title,
    List<Widget> rows,
    String empty, {
    Widget? action,
  }) => _card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: 8),
          if (rows.isEmpty) Text(empty) else ...rows,
        ],
      ),
    ),
  );

  Widget _entry(_Entry item) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(item.icon, color: Theme.of(context).colorScheme.primary),
    title: RecordText(
      item.title,
      style: Theme.of(context).textTheme.titleSmall,
    ),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${copy.date(item.date.toLocal())} · ${copy.clock(item.date.toLocal())}',
        ),
        if (item.status case final status?)
          Text(
            status,
            style: TextStyle(color: Theme.of(context).colorScheme.tertiary),
          ),
        if (item.progress case final progress?)
          LinearProgressIndicator(value: progress),
      ],
    ),
    onTap: item.open,
  );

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
                icon: Icons.school_outlined,
                progress: null,
                status: null,
                open: () => _open(
                  AssessmentDetails(
                    store: store,
                    assessmentId: item.id,
                    copy: assessmentCopy,
                  ),
                ),
              ),
            for (final event in store.events)
              (
                title: event.title,
                date: event.dateTime,
                icon: Icons.event_outlined,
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

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _count(courses.length, copy.choose('درس‌ها', 'Courses')),
            _count(activityCount, copy.choose('فعالیت‌ها', 'Activities')),
            _count(
              sessions.length,
              copy.choose('کلاس امروز', 'Today’s Classes'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (store.activeSemester != null && courses.isEmpty)
          Text(copy.noCourses),
        _section(
          copy.choose('برنامه امروز', 'Today’s Timetable'),
          [
            for (final session in sessions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.schedule, color: theme.colorScheme.primary),
                title: RecordText(courseById[session.courseId]!.title),
                subtitle: Text(
                  '${timetableClock(context, session.startMinute)} – ${timetableClock(context, session.endMinute)}'
                  '${session.room.isEmpty ? '' : ' · ${session.room}'}',
                ),
                onTap: () => _open(
                  TimetableSessionForm(
                    store: store,
                    copy: copy,
                    weekday: now.weekday,
                    session: session,
                  ),
                ),
              ),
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
                label: Text(copy.choose('افزودن درس', 'Add Course')),
                onPressed: () => _open(
                  CourseForm(store: store, copy: CourseCopy(copy.persian)),
                ),
              ),
            if (courses.isNotEmpty) ...[
              ActionChip(
                label: Text(copy.choose('افزودن تمرین', 'Add Assignment')),
                onPressed: () => _forCourse(
                  (id) => AssignmentForm(
                    store: store,
                    courseId: id,
                    copy: assignmentCopy,
                  ),
                ),
              ),
              ActionChip(
                label: Text(copy.choose('افزودن پروژه', 'Add Project')),
                onPressed: () => _forCourse(
                  (id) => ProjectForm(
                    store: store,
                    courseId: id,
                    copy: projectCopy,
                  ),
                ),
              ),
              ActionChip(
                label: Text(copy.choose('افزودن آزمون', 'Add Assessment')),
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
              label: Text(copy.choose('افزودن رویداد', 'Add Event')),
              onPressed: () => widget.onEvent(),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _card({required Widget child}) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colors.surface,
      margin: const EdgeInsets.only(bottom: 10, left: 3, right: 3),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: child,
    );
  }

  Widget _count(int value, String label) => Expanded(
    child: _card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          children: [
            Text(
              copy.number(value),
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
