import 'package:flutter/material.dart';

import '../../forms/project_form.dart';
import '../../forms/project_phase_form.dart';
import '../../localization/project_copy.dart';
import '../../models/project.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';

class ProjectDetails extends StatefulWidget {
  const ProjectDetails({
    super.key,
    required this.store,
    required this.copy,
    required this.projectId,
  });

  final SemesterStore store;
  final ProjectCopy copy;
  final String projectId;

  @override
  State<ProjectDetails> createState() => _ProjectDetailsState();
}

class _ProjectDetailsState extends State<ProjectDetails> {
  bool _saving = false;
  Project get project => widget.store.project(widget.projectId);
  bool get readOnly => !widget.store.canEditCourse(project.courseId);

  Future<void> _editProject() async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ProjectForm(
          store: widget.store,
          copy: widget.copy,
          courseId: project.courseId,
          project: project,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _phase([String? phaseId]) async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ProjectPhaseForm(
          store: widget.store,
          copy: widget.copy,
          projectId: widget.projectId,
          phaseId: phaseId,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _move(int index, int direction) async {
    if (_saving) return;
    setState(() => _saving = true);
    final phases = [...project.phases];
    final target = index + direction;
    final moved = phases.removeAt(index);
    phases.insert(target, moved);
    try {
      await widget.store.saveProject(project.copyWith(phases: phases));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(widget.copy.saveError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = project;
    return Scaffold(
      appBar: AppBar(
        title: RecordText(
          current.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const ValueKey('edit-project'),
            tooltip: widget.copy.editProject,
            onPressed: readOnly || _saving ? null : _editProject,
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
                if (current.description.isNotEmpty) ...[
                  RecordText(current.description),
                  const SizedBox(height: 16),
                ],
                Text(
                  widget.copy.progress(current.checkedCount, current.taskCount),
                ),
                LinearProgressIndicator(value: current.progress),
                const SizedBox(height: 20),
                Text(
                  widget.copy.phases,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                if (current.phases.isEmpty) Text(widget.copy.noPhases),
                for (var index = 0; index < current.phases.length; index++)
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          key: ValueKey('phase-${current.phases[index].id}'),
                          title: RecordText(current.phases[index].title),
                          subtitle: Text(
                            '${widget.copy.date(current.phases[index].deadline)} · '
                            '${widget.copy.progress(current.phases[index].checkedCount, current.phases[index].tasks.length)} · '
                            '${current.phases[index].isCompleted ? widget.copy.completed : widget.copy.open}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => ProjectPhaseDetails(
                                  store: widget.store,
                                  copy: widget.copy,
                                  projectId: widget.projectId,
                                  phaseId: current.phases[index].id,
                                ),
                              ),
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                        LinearProgressIndicator(
                          value: current.phases[index].progress,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              key: ValueKey('phase-up-$index'),
                              tooltip: widget.copy.moveEarlier,
                              onPressed: readOnly || _saving || index == 0
                                  ? null
                                  : () => _move(index, -1),
                              icon: const Icon(Icons.arrow_upward),
                            ),
                            IconButton(
                              key: ValueKey('phase-down-$index'),
                              tooltip: widget.copy.moveLater,
                              onPressed:
                                  readOnly ||
                                      _saving ||
                                      index == current.phases.length - 1
                                  ? null
                                  : () => _move(index, 1),
                              icon: const Icon(Icons.arrow_downward),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('add-phase'),
                  onPressed: readOnly || _saving ? null : () => _phase(),
                  icon: const Icon(Icons.add),
                  label: Text(widget.copy.addPhase),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
                  CheckboxListTile(
                    key: ValueKey('phase-task-$index'),
                    value: current.tasks[index].isChecked,
                    title: RecordText(current.tasks[index].title),
                    onChanged: readOnly || _saving
                        ? null
                        : (value) => _check(index, value ?? false),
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
