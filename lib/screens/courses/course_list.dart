import 'package:flutter/material.dart';

import '../../forms/course_form.dart';
import '../../localization/assignment_copy.dart';
import '../../localization/course_copy.dart';
import '../../localization/project_copy.dart';
import '../../storage/semester_store.dart';
import '../../localization/timetable_copy.dart';
import '../../models/timetable_session.dart';
import 'course_details.dart';
import '../../widgets/record_text.dart';
import '../../widgets/empty_state.dart';
import '../../theme/course_colors.dart';

class CourseList extends StatefulWidget {
  const CourseList({
    super.key,
    required this.store,
    required this.copy,
    required this.onChanged,
    required this.onCreateSemester,
  });
  final SemesterStore store;
  final CourseCopy copy;
  final VoidCallback onChanged;
  final VoidCallback onCreateSemester;

  @override
  State<CourseList> createState() => _CourseListState();
}

class _CourseListState extends State<CourseList> {
  String _query = '';
  int? _weekday;
  bool _withProjects = false;
  SemesterStore get store => widget.store;
  CourseCopy get copy => widget.copy;

  String _activitySummary(String courseId) {
    final assignments = store.assignmentsFor(courseId);
    final projects = store.projectsForCourse(courseId);
    if (assignments.isEmpty && projects.isEmpty) return copy.noActivities;
    return [
      if (assignments.isNotEmpty)
        AssignmentCopy(copy.persian).assignmentSummary(
          assignments.where((assignment) => !assignment.isCompleted).length,
          assignments.length,
        ),
      if (projects.isNotEmpty)
        ProjectCopy(copy.persian).projectCount(projects.length),
    ].join(' · ');
  }

  Future<void> _selectWeekday() async {
    FocusScope.of(context).unfocus();
    final day = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (var index = 0; index < 7; index++)
            ListTile(
              title: Text(
                timetableDay(copy, (store.weekStart + index - 1) % 7 + 1),
              ),
              onTap: () =>
                  Navigator.pop(context, (store.weekStart + index - 1) % 7 + 1),
            ),
        ],
      ),
    );
    if (mounted && day != null) setState(() => _weekday = day);
  }

  @override
  Widget build(BuildContext context) {
    final courses = store.activeCourses;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sessions = <String, List<TimetableSession>>{};
    for (final session in store.timetableSessions) {
      (sessions[session.courseId] ??= []).add(session);
    }
    final query = _query.toLowerCase().trim();
    final visible = courses.where(
      (course) =>
          (_weekday == null ||
              (sessions[course.id]?.any(
                    (session) => session.weekday == _weekday,
                  ) ??
                  false)) &&
          (!_withProjects || store.projectsForCourse(course.id).isNotEmpty) &&
          [
            course.title,
            course.code,
            course.instructor,
          ].any((value) => value.toLowerCase().contains(query)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('course-search'),
          decoration: InputDecoration(
            hintText: copy.choose('جستجوی درس…', 'Search Courses…'),
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        if (courses.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                shape: const StadiumBorder(),
                showCheckmark: false,
                selectedColor: colors.primaryContainer,
                label: Text(copy.choose('همه', 'All')),
                selected: _weekday == null && !_withProjects,
                onSelected: (_) => setState(() {
                  _weekday = null;
                  _withProjects = false;
                }),
              ),
              FilterChip(
                shape: const StadiumBorder(),
                showCheckmark: false,
                selectedColor: colors.primaryContainer,
                key: const ValueKey('course-weekday-filter'),
                label: Text(
                  _weekday == null
                      ? copy.choose('روز کلاس', 'Class day')
                      : timetableDay(copy, _weekday!),
                ),
                selected: _weekday != null,
                onSelected: (selected) {
                  if (selected) {
                    _selectWeekday();
                  } else {
                    setState(() => _weekday = null);
                  }
                },
              ),
              FilterChip(
                shape: const StadiumBorder(),
                showCheckmark: false,
                selectedColor: colors.primaryContainer,
                key: const ValueKey('course-project-filter'),
                label: Text(copy.choose('دارای پروژه', 'With projects')),
                selected: _withProjects,
                onSelected: (selected) =>
                    setState(() => _withProjects = selected),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('add-course'),
          onPressed: store.activeSemester == null
              ? widget.onCreateSemester
              : () async {
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CourseForm(store: store, copy: copy),
                    ),
                  );
                  widget.onChanged();
                },
          icon: const Icon(Icons.add),
          label: Text(store.activeSemester == null ? copy.add : copy.addCourse),
        ),
        const SizedBox(height: 12),
        if (courses.isEmpty)
          EmptyState(
            icon: Icons.book_outlined,
            title: copy.noCourses,
            body: copy.choose(
              'برای ثبت درس، اطلاعات آن را وارد کنید.',
              'Add a Course to organize your academic work.',
            ),
          )
        else if (visible.isEmpty)
          EmptyState(
            icon: Icons.search_off,
            title: copy.choose('درسی پیدا نشد', 'No matching Courses'),
          ),
        for (final course in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: colors.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey('course-${course.id}'),
                onTap: () async {
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CourseDetails(
                        store: store,
                        courseId: course.id,
                        copy: copy,
                      ),
                    ),
                  );
                  widget.onChanged();
                },
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 5,
                        margin: const EdgeInsetsDirectional.only(
                          start: 16,
                          top: 10,
                          bottom: 10,
                        ),
                        decoration: BoxDecoration(
                          color: courseColors(
                            course.colorHex,
                            Theme.of(context).brightness,
                          ).accent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RecordText(
                                course.title,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 4),
                              RecordText(
                                [
                                  course.instructor,
                                  ...?sessions[course.id]?.map(
                                    (session) =>
                                        '${timetableDay(copy, session.weekday, short: true)} ${timetableClock(context, session.startMinute)}',
                                  ),
                                ].where((value) => value.isNotEmpty).join(' • '),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _activitySummary(course.id),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: courseColors(
                                    course.colorHex,
                                    theme.brightness,
                                  ).accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Center(
                        child: Container(
                          margin: const EdgeInsetsDirectional.only(end: 16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: courseColors(
                              course.colorHex,
                              Theme.of(context).brightness,
                            ).fill,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${copy.number(course.credits)} ${copy.credits}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: courseColors(
                                    course.colorHex,
                                    Theme.of(context).brightness,
                                  ).accent,
                                ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
