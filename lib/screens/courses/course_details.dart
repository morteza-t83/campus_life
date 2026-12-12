import 'package:flutter/material.dart';

import '../../widgets/route_header.dart';

import '../../forms/course_form.dart';
import '../../forms/assessment_form.dart';
import '../../localization/assessment_copy.dart';
import '../../forms/project_form.dart';
import '../../forms/assignment_form.dart';
import '../../forms/deadline_extension_sheet.dart';
import '../../widgets/surface_panel.dart';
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
        leading: routeBackButton(context),
        centerTitle: false,
        toolbarHeight: (MediaQuery.textScalerOf(context).scale(70) + 2).clamp(
          72,
          150,
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RecordText(
              course.title,
              maxLines: 2,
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
                  child: Row(
                    children: [
                      for (var index = 0; index < copy.tabs.length; index++)
                        Expanded(
                          flex: !copy.persian && index == 1 ? 5 : 4,
                          child: Semantics(
                            selected: _tab == index,
                            child: TextButton(
                              key: ValueKey('course-tab-$index'),
                              style: TextButton.styleFrom(
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium,
                                backgroundColor: _tab == index
                                    ? colors.primaryContainer
                                    : null,
                                foregroundColor: _tab == index
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 2,
                                ),
                              ),
                              onPressed: () => setState(() => _tab = index),
                              child: Text(
                                copy.tabs[index],
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (_tab == 1)
                  ..._assignmentTab(context, course)
                else
                  SurfacePanel(
                    children: _tab == 2
                        ? [
                            CourseProjectTab(
                              projects: widget.store.projectsForCourse(
                                course.id,
                              ),
                              projectCopy: projectCopy,
                              editable: editable,
                              onOpenProject: _openProject,
                              onAddProject: _addProject,
                            ),
                          ]
                        : _tab == 0
                        ? _overview(context, course)
                        : _assessmentTab(context),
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final amber = dark ? const Color(0xfffbbf24) : const Color(0xff92400e);
    final amberFill = dark ? const Color(0xff422509) : const Color(0xfffffbeb);
    return [
      if (editable) ...[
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
        const SizedBox(height: 8),
      ],
      if (assignments.isEmpty) Text(copy.noActivities),
      for (final assignment in assignments)
        SurfacePanel(
          padding: const EdgeInsets.all(12),
          children: [
            Material(
              color: Colors.transparent,
              child: ListTile(
                key: ValueKey('assignment-${assignment.id}'),
                contentPadding: EdgeInsets.zero,
                title: RecordText(
                  assignment.title,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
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
            if (assignment.extensions.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: amberFill,
                    border: Border.all(color: amber.withValues(alpha: .5)),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    '${assignmentCopy.statusLabel(AssignmentStatus.extended)} · ${assignmentCopy.date(assignment.effectiveDeadline.toLocal())}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: amber),
                  ),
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
            if (editable)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: OutlinedButton(
                  key: ValueKey('extend-course-assignment-${assignment.id}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: amber,
                    backgroundColor: amberFill,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    side: BorderSide(color: amber.withValues(alpha: .5)),
                  ),
                  onPressed: _savingChecklist
                      ? null
                      : () async {
                          await openDeadlineExtension(
                            context,
                            assignment,
                            assignmentCopy,
                            widget.store.saveAssignment,
                          );
                          if (mounted) setState(() {});
                        },
                  child: Text(assignmentCopy.extendDeadline),
                ),
              ),
          ],
        ),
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
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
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
