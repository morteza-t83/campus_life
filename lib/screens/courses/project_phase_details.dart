import 'package:flutter/material.dart';

import '../../widgets/route_header.dart';
import '../../widgets/checklist_row.dart';
import '../../widgets/surface_panel.dart';

import '../../forms/project_phase_form.dart';
import '../../localization/project_copy.dart';
import '../../models/project.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';

class ProjectPhaseDetails extends StatefulWidget {
  const ProjectPhaseDetails({
    super.key,
    required this.store,
    required this.copy,
    required this.projectId,
    required this.phaseId,
  });

  final SemesterStore store;
  final ProjectCopy copy;
  final String projectId;
  final String phaseId;

  @override
  State<ProjectPhaseDetails> createState() => _ProjectPhaseDetailsState();
}

class _ProjectPhaseDetailsState extends State<ProjectPhaseDetails> {
  bool _saving = false;
  Project get project => widget.store.project(widget.projectId);
  bool get readOnly => !widget.store.canEditCourse(project.courseId);
  ProjectPhase get phase =>
      project.phases.firstWhere((p) => p.id == widget.phaseId);

  Future<bool> _save(ProjectPhase updated) async {
    if (_saving) return false;
    setState(() => _saving = true);
    try {
      await widget.store.saveProject(project.withPhase(updated));
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(widget.copy.saveError)));
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _check(int index, bool checked) async {
    final current = phase;
    final tasks = [
      for (var i = 0; i < current.tasks.length; i++)
        i == index
            ? current.tasks[i].copyWith(isChecked: checked)
            : current.tasks[i],
    ];
    if (!await _save(current.copyWith(tasks: tasks)) || !mounted) return;
    if (checked &&
        !current.isCompleted &&
        tasks.every((task) => task.isChecked)) {
      final complete = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(widget.copy.confirmCompletion),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(widget.copy.notNow),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(widget.copy.completePhase),
            ),
          ],
        ),
      );
      if (complete == true && mounted) {
        await _save(phase.copyWith(isCompleted: true));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = phase;
    return Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context),
        title: RecordText(
          current.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const ValueKey('edit-phase'),
            tooltip: widget.copy.editPhase,
            onPressed: readOnly || _saving
                ? null
                : () async {
                    await Navigator.of(context).push<String>(
                      MaterialPageRoute(
                        builder: (_) => ProjectPhaseForm(
                          store: widget.store,
                          copy: widget.copy,
                          projectId: widget.projectId,
                          phaseId: widget.phaseId,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
            icon: const Icon(Icons.edit_outlined),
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
                SurfacePanel(
                  children: [
                    if (current.description.isNotEmpty) ...[
                      RecordText(current.description),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      '${widget.copy.deadline}: ${widget.copy.date(current.deadline)}',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.copy.progress(
                        current.checkedCount,
                        current.tasks.length,
                      ),
                    ),
                    LinearProgressIndicator(value: current.progress),
                    const SizedBox(height: 20),
                    Text(
                      widget.copy.tasks,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (current.tasks.isEmpty) Text(widget.copy.noTasks),
                    for (var index = 0; index < current.tasks.length; index++)
                      ChecklistRow(
                        key: ValueKey('phase-task-$index'),
                        checked: current.tasks[index].isChecked,
                        title: current.tasks[index].title,
                        onTap: readOnly || _saving
                            ? null
                            : () => _check(
                                index,
                                !current.tasks[index].isChecked,
                              ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const ValueKey('toggle-phase-completion'),
                  onPressed: readOnly || _saving
                      ? null
                      : () => _save(
                          current.copyWith(isCompleted: !current.isCompleted),
                        ),
                  child: Text(
                    current.isCompleted
                        ? widget.copy.reopenPhase
                        : widget.copy.completePhase,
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
