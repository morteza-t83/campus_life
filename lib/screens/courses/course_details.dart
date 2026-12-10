import 'package:flutter/material.dart';

import '../../forms/course_form.dart';
import '../../forms/assignment_form.dart';
import '../../localization/assignment_copy.dart';
import 'assignment_details.dart';
import '../../localization/course_copy.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';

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
    final assignmentCopy = AssignmentCopy(copy.persian);
    final assignments = widget.store.assignmentsFor(course.id);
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
                    children: _tab == 0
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
                            Text(
                              assignmentCopy.assignmentSummary(
                                assignments.where((a) => !a.isCompleted).length,
                                assignments.length,
                              ),
                            ),
                            if (assignments.isEmpty) Text(copy.activityHelp),
                          ]
                        : _tab == 1
                        ? [
                            FilledButton.icon(
                              key: const ValueKey('add-assignment'),
                              onPressed: () async {
                                await Navigator.push<void>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AssignmentForm(
                                      store: widget.store,
                                      courseId: course.id,
                                      copy: assignmentCopy,
                                    ),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                              icon: const Icon(Icons.add),
                              label: Text(assignmentCopy.addAssignment),
                            ),
                            if (assignments.isEmpty) Text(copy.noActivities),
                            for (final assignment in assignments)
                              ListTile(
                                key: ValueKey('assignment-${assignment.id}'),
                                title: RecordText(assignment.title),
                                subtitle: Text(
                                  '${assignmentCopy.status(assignment.statusAt(DateTime.now()).name)} · ${assignmentCopy.number((assignment.progress * 100).round())}%',
                                ),
                                onTap: () async {
                                  await Navigator.push<void>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AssignmentDetails(
                                        store: widget.store,
                                        assignmentId: assignment.id,
                                        copy: assignmentCopy,
                                      ),
                                    ),
                                  );
                                  if (mounted) setState(() {});
                                },
                              ),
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
}
