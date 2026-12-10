import 'package:flutter/material.dart';

import '../../forms/course_form.dart';
import '../../forms/assessment_form.dart';
import '../../localization/assessment_copy.dart';
import '../../localization/course_copy.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';
import 'assessment_details.dart';

class CourseDetails extends StatefulWidget {
  const CourseDetails({
    super.key,
    required this.store,
    required this.courseId,
    required this.copy,
  });
  final SemesterStore store;
  final String courseId;
  final CourseCopy copy;

  @override
  State<CourseDetails> createState() => _CourseDetailsState();
}

class _CourseDetailsState extends State<CourseDetails> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final course = widget.store.course(widget.courseId);
    final copy = widget.copy;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: RecordText(
          course.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const ValueKey('edit-course'),
            tooltip: copy.editCourse,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => CourseForm(
                    store: widget.store,
                    copy: copy,
                    course: course,
                  ),
                ),
              );
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outlineVariant),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var index = 0; index < copy.tabs.length; index++)
                            SizedBox(
                              width: (constraints.maxWidth / 4).clamp(90, 150),
                              child: TextButton(
                                key: ValueKey('course-tab-$index'),
                                style: TextButton.styleFrom(
                                  textStyle: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                  backgroundColor: _tab == index
                                      ? colors.primaryContainer
                                      : Colors.transparent,
                                  foregroundColor: _tab == index
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                ),
                                onPressed: () => setState(() => _tab = index),
                                child: Text(copy.tabs[index], maxLines: 1),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _tab == 3
                        ? _assessmentTab(context)
                        : _tab == 0
                        ? [
                            Text(
                              copy.courseInfo,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              course.code,
                              style: const TextStyle(fontFamily: 'Inter'),
                            ),
                            RecordText(course.instructor),
                            Text(
                              '${copy.number(course.credits)} ${copy.credits}',
                            ),
                            if (course.defaultRoom.isNotEmpty)
                              RecordText(course.defaultRoom),
                            const SizedBox(height: 12),
                            Text(
                              '${copy.choose('تاریخ ایجاد', 'Created')}: ${copy.date(course.createdAt.toLocal())}',
                            ),
                            const SizedBox(height: 16),
                            if (widget.store
                                .assessmentsFor(widget.courseId)
                                .isEmpty) ...[
                              Text(copy.noActivities),
                              Text(copy.activityHelp),
                            ] else ...[
                              Text(
                                copy.tabs[3],
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              for (final assessment
                                  in widget.store.assessmentsFor(
                                    widget.courseId,
                                  ))
                                ListTile(
                                  title: RecordText(assessment.title),
                                  subtitle: Text(
                                    '${copy.date(assessment.scheduledAt)} · '
                                    '${AssessmentCopy(copy.persian).clock(assessment.scheduledAt)} · '
                                    '${copy.number(assessment.preparation)}% · '
                                    '${assessment.location}',
                                  ),
                                  contentPadding: EdgeInsets.zero,
                                ),
                            ],
                          ]
                        : [
                            Icon(
                              [
                                Icons.info_outline,
                                Icons.checklist,
                                Icons.folder_outlined,
                                Icons.school_outlined,
                              ][_tab],
                              size: 40,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              copy.noActivities,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(copy.activityHelp),
                            const SizedBox(height: 12),
                            Text(copy.activityPending),
                            TextButton(
                              onPressed: () => setState(() => _tab = 0),
                              child: Text(copy.courseInfo),
                            ),
                          ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _assessmentTab(BuildContext context) {
    final copy = AssessmentCopy(widget.copy.persian);
    final assessments = widget.store.assessmentsFor(widget.courseId);
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              widget.copy.tabs[3],
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          IconButton(
            key: const ValueKey('add-assessment'),
            tooltip: copy.add,
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => AssessmentForm(
                    store: widget.store,
                    courseId: widget.courseId,
                    copy: copy,
                  ),
                ),
              );
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      if (assessments.isEmpty) Text(copy.empty),
      for (final assessment in assessments)
        Card(
          child: ListTile(
            key: ValueKey('assessment-${assessment.id}'),
            title: RecordText(assessment.title),
            subtitle: Text(
              '${copy.typeName(assessment.type)} · '
              '${copy.date(assessment.scheduledAt)} · '
              '${copy.number(assessment.preparation)}%',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => AssessmentDetails(
                    store: widget.store,
                    assessmentId: assessment.id,
                    copy: copy,
                  ),
                ),
              );
              if (mounted) setState(() {});
            },
          ),
        ),
    ];
  }
}
