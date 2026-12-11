import 'package:flutter/material.dart';

import '../forms/timetable_session_form.dart';
import '../localization/assessment_copy.dart';
import '../localization/assignment_copy.dart';
import '../localization/course_copy.dart';
import '../localization/event_copy.dart';
import '../localization/project_copy.dart';
import '../localization/semester_copy.dart';
import '../localization/timetable_copy.dart';
import '../media/poster_picker.dart';
import '../storage/semester_store.dart';
import 'courses/assessment_details.dart';
import 'courses/assignment_details.dart';
import 'courses/course_details.dart';
import 'courses/project_details.dart';
import 'event_screen.dart';

enum _Category {
  assignment('تمرین', 'Assignment'),
  course('درس', 'Course'),
  project('پروژه', 'Project'),
  session('کلاس', 'Class'),
  assessment('آزمون', 'Assessment'),
  event('رویداد', 'Event');

  const _Category(this.persian, this.english);
  final String persian;
  final String english;
}

typedef _Result = ({
  _Category category,
  String title,
  String subtitle,
  String keywords,
  WidgetBuilder destination,
});

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.picker,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final PosterPicker picker;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _query = TextEditingController();
  _Category? _filter;

  SemesterCopy get copy => widget.copy;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String _normalize(String value) => copy
      .normalizeDigits(value.toLowerCase())
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('‌', ' ')
      .trim();

  Iterable<_Result> _searchableResults() sync* {
    final store = widget.store;
    final persian = copy.persian;
    final courses = {
      for (final course in store.activeCourses) course.id: course,
    };
    for (final course in courses.values) {
      yield (
        category: _Category.course,
        title: course.title,
        subtitle: [
          course.code,
          course.instructor,
        ].where((s) => s.isNotEmpty).join(' • '),
        keywords: course.defaultRoom,
        destination: (_) => CourseDetails(
          store: store,
          copy: CourseCopy(persian),
          courseId: course.id,
        ),
      );
      for (final item in store.assignmentsFor(course.id)) {
        yield (
          category: _Category.assignment,
          title: item.title,
          subtitle:
              '${course.title} • ${copy.date(item.effectiveDeadline.toLocal())}',
          keywords: item.description,
          destination: (_) => AssignmentDetails(
            store: store,
            copy: AssignmentCopy(persian),
            assignmentId: item.id,
          ),
        );
      }
      for (final project in store.projectsForCourse(course.id)) {
        yield (
          category: _Category.project,
          title: project.title,
          subtitle: course.title,
          keywords: project.description,
          destination: (_) => ProjectDetails(
            store: store,
            copy: ProjectCopy(persian),
            projectId: project.id,
          ),
        );
        for (final phase in project.phases) {
          yield (
            category: _Category.project,
            title: phase.title,
            subtitle:
                '${project.title} • ${course.title} • ${copy.date(phase.deadline)}',
            keywords: phase.description,
            destination: (_) => ProjectPhaseDetails(
              store: store,
              copy: ProjectCopy(persian),
              projectId: project.id,
              phaseId: phase.id,
            ),
          );
        }
      }
      for (final item in store.assessmentsFor(course.id)) {
        yield (
          category: _Category.assessment,
          title: item.title,
          subtitle: '${course.title} • ${copy.date(item.scheduledAt)}',
          keywords: '${item.topics} ${item.location}',
          destination: (_) => AssessmentDetails(
            store: store,
            copy: AssessmentCopy(persian),
            assessmentId: item.id,
          ),
        );
      }
    }
    for (final session in store.timetableSessions) {
      final course = courses[session.courseId];
      if (course == null) continue;
      yield (
        category: _Category.session,
        title: course.title,
        subtitle: [
          timetableDay(copy, session.weekday),
          '${timetableClock(context, session.startMinute)} – ${timetableClock(context, session.endMinute)}',
          if (session.room.isNotEmpty) session.room,
        ].join(' • '),
        keywords: course.code,
        destination: (_) => TimetableSessionForm(
          store: store,
          copy: copy,
          weekday: session.weekday,
          session: session,
        ),
      );
    }
    for (final event in store.events) {
      yield (
        category: _Category.event,
        title: event.title,
        subtitle: copy.date(event.dateTime.toLocal()),
        keywords: '${event.description} ${event.location} ${event.organizer}',
        destination: (_) => EventScreen(
          store: store,
          copy: EventCopy(persian),
          picker: widget.picker,
          eventId: event.id,
        ),
      );
    }
  }

  Future<void> _open(_Result result) async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context)
        .push<Object?>(MaterialPageRoute(builder: result.destination));
    if (mounted) setState(() {});
  }

  Widget _card(_Result result) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = switch (result.category) {
      _Category.project =>
        dark ? const Color(0xFFD8B4FE) : const Color(0xFF6D28D9),
      _Category.session =>
        dark ? const Color(0xFF5EEAD4) : const Color(0xFF0D9488),
      _ => colors.primary,
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: dark ? const Color(0xFF1F2937) : colors.surface,
      elevation: 1,
      shadowColor: colors.onSurface.withValues(alpha: 0.12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: () => _open(result),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          result.title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (result.subtitle.isNotEmpty)
                          Text(
                            result.subtitle,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    constraints: const BoxConstraints(minWidth: 54),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF293548)
                          : const Color(0xFFF0F4F8),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      copy.choose(
                        result.category.persian,
                        result.category.english,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(color: accent),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _normalize(_query.text);
    final terms = query.split(RegExp(r'\s+'));
    final results = query.isEmpty
        ? <_Result>[]
        : _searchableResults().where((result) {
            if (_filter != null && result.category != _filter) return false;
            final content = _normalize(
              '${result.title} ${result.subtitle} ${result.keywords}',
            );
            return terms.every(content.contains);
          }).toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        leading: Center(
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).pop(),
            style: IconButton.styleFrom(
              foregroundColor: colors.primary,
              backgroundColor: colors.outlineVariant.withValues(alpha: 0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.chevron_left),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(copy.choose('جستجوی سراسری', 'Global Search')),
            Text(
              copy.choose(
                'دروس، تمرین و آزمون‌ها',
                'Courses, assignments and assessments',
              ),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                TextField(
                  key: const ValueKey('global-search-query'),
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    isDense: true,
                    fillColor: theme.brightness == Brightness.dark
                        ? colors.surface
                        : theme.scaffoldBackgroundColor,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    hintText: copy.choose('جستجو…', 'Search…'),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: copy.choose(
                              'پاک کردن جستجو',
                              'Clear search',
                            ),
                            onPressed: () => setState(_query.clear),
                            icon: const Icon(Icons.close),
                          ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(color: colors.primary),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide(color: colors.primary, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) => Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      for (final (category, label) in [
                        (null, copy.choose('همه', 'All')),
                        (
                          _Category.assignment,
                          copy.choose('تمرین‌ها', 'Assignments'),
                        ),
                        (_Category.course, copy.choose('دروس', 'Courses')),
                        (
                          _Category.project,
                          copy.choose('پروژه‌ها', 'Projects'),
                        ),
                      ])
                        ChoiceChip(
                          labelPadding: EdgeInsets.zero,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          label: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: ((constraints.maxWidth - 24) / 4 - 12)
                                  .clamp(0, 70),
                            ),
                            child: Text(label, textAlign: TextAlign.center),
                          ),
                          selected: _filter == category,
                          onSelected: (_) => setState(() => _filter = category),
                          showCheckmark: false,
                          selectedColor: colors.primary,
                          backgroundColor: theme.brightness == Brightness.dark
                              ? colors.surface
                              : theme.scaffoldBackgroundColor,
                          labelStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: _filter == category
                                ? colors.onPrimary
                                : colors.onSurface,
                          ),
                          shape: const StadiumBorder(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      query.isEmpty
                          ? copy.choose(
                              'برای جستجو، عبارتی وارد کنید.',
                              'Enter a term to start searching.',
                            )
                          : copy.choose(
                              'نتیجه‌ای یافت نشد.',
                              'No results found.',
                            ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final result in results) _card(result),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
