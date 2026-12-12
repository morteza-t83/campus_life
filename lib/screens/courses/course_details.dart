import 'package:flutter/material.dart';

import '../../forms/course_form.dart';
import '../../forms/assessment_form.dart';
import '../../localization/assessment_copy.dart';
import '../../forms/project_form.dart';
import '../../forms/assignment_form.dart';
import '../../localization/assignment_copy.dart';
import 'assignment_checklist.dart';
import 'assignment_details.dart';
import '../../localization/course_copy.dart';
import '../../localization/project_copy.dart';
import '../../models/assignment.dart';
import '../../models/course.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';
import 'assessment_details.dart';
import 'course_project_tab.dart';
import 'project_details.dart';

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
  bool _savingChecklist = false;

  Future<void> _toggleQuestion(Assignment assignment, int index) async {
    if (_savingChecklist) return;
    setState(() => _savingChecklist = true);
    try {
      await toggleAssignmentItem(
        context,
        assignment: assignment,
        index: index,
        copy: AssignmentCopy(widget.copy.persian),
        save: (updated) async {
          await widget.store.saveAssignment(updated);
          if (mounted) setState(() {});
        },
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(widget.copy.saveError)));
      }
    } finally {
      if (mounted) setState(() => _savingChecklist = false);
    }
  }

  bool get editable => widget.store.canEditCourse(widget.courseId);
  ProjectCopy get projectCopy => ProjectCopy(widget.copy.persian);

  Future<void> _addProject() async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ProjectForm(
          store: widget.store,
          copy: projectCopy,
          courseId: widget.courseId,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (id != null) await _openProject(id);
  }

  Future<void> _openProject(String id) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ProjectDetails(
          store: widget.store,
          copy: projectCopy,
          projectId: id,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.store.course(widget.courseId);
    final copy = widget.copy;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        toolbarHeight: 72,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RecordText(
              course.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            RecordText(
              '${copy.code} ${course.code} · ${course.instructor}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (editable)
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
                  child: _tab == 2
                      ? CourseProjectTab(
                          projects: widget.store.projectsForCourse(course.id),
                          projectCopy: projectCopy,
                          editable: editable,
                          onOpenProject: _openProject,
                          onAddProject: _addProject,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: switch (_tab) {
                            0 => _overview(context, course),
                            1 => _assignmentTab(context, course),
                            _ => _assessmentTab(context),
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _overview(BuildContext context, Course course) {
    final copy = widget.copy;
    final assignmentCopy = AssignmentCopy(copy.persian);
    final assignments = widget.store.assignmentsFor(course.id);
    final projects = widget.store.projectsForCourse(course.id);
    final assessments = widget.store.assessmentsFor(course.id);
    return [
      Text(copy.courseInfo, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      Text(course.code, style: const TextStyle(fontFamily: 'Inter')),
      RecordText(course.instructor),
      Text('${copy.number(course.credits)} ${copy.credits}'),
      if (course.defaultRoom.isNotEmpty) RecordText(course.defaultRoom),
      const SizedBox(height: 12),
      Text(
        '${copy.choose('تاریخ ایجاد', 'Created')}: ${copy.date(course.createdAt.toLocal())}',
      ),
      const SizedBox(height: 16),
      Text(
        assignments.isEmpty && projects.isEmpty && assessments.isEmpty
            ? copy.noActivities
            : [
                if (assignments.isNotEmpty)
                  assignmentCopy.assignmentSummary(
                    assignments.where((a) => !a.isCompleted).length,
                    assignments.length,
                  ),
                if (projects.isNotEmpty)
                  projectCopy.projectCount(projects.length),
                if (assessments.isNotEmpty)
                  '${copy.tabs[3]}: ${copy.number(assessments.length)}',
              ].join(' · '),
      ),
      if (assignments.isEmpty && projects.isEmpty && assessments.isEmpty)
        Text(copy.activityHelp),
      if (assessments.isNotEmpty) ...[
        const SizedBox(height: 12),
        for (final assessment in assessments)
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
    ];
  }

  List<Widget> _assignmentTab(BuildContext context, Course course) {
    final copy = widget.copy;
    final assignmentCopy = AssignmentCopy(copy.persian);
    final assignments = widget.store.assignmentsFor(course.id);
    return [
      if (editable)
        FilledButton.icon(
          key: const ValueKey('add-assignment'),
          onPressed: _savingChecklist
              ? null
              : () async {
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
      for (final assignment in assignments) ...[
        Material(
          color: Colors.transparent,
          child: ListTile(
            key: ValueKey('assignment-${assignment.id}'),
            title: RecordText(assignment.title),
            subtitle: Text(
              '${assignmentCopy.statusLabel(assignment.statusAt(DateTime.now()))} · ${assignmentCopy.number((assignment.progress * 100).round())}%'
              '\n${assignmentCopy.deadlineDateTime(assignment.effectiveDeadline)}',
            ),
            onTap: _savingChecklist
                ? null
                : () async {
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
        ),
        if (assignment.items.isNotEmpty)
          AssignmentChecklist(
            key: ValueKey(assignment.id),
            assignment: assignment,
            copy: assignmentCopy,
            onToggle: editable && !_savingChecklist
                ? (index) => _toggleQuestion(assignment, index)
                : null,
          ),
      ],
    ];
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
          if (editable)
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
