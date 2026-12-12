import 'package:flutter/material.dart';

import 'archived_course_notice.dart';

import '../localization/project_copy.dart';
import '../models/project.dart';
import '../storage/semester_store.dart';
import 'record_text_controller.dart';

class ProjectPhaseForm extends StatefulWidget {
  const ProjectPhaseForm({
    super.key,
    required this.store,
    required this.copy,
    required this.projectId,
    this.phaseId,
  });

  final SemesterStore store;
  final ProjectCopy copy;
  final String projectId;
  final String? phaseId;

  @override
  State<ProjectPhaseForm> createState() => _ProjectPhaseFormState();
}

class _ProjectPhaseFormState extends State<ProjectPhaseForm> {
  final _form = GlobalKey<FormState>();
  late final ProjectPhase? _original = widget.phaseId == null
      ? null
      : widget.store
            .project(widget.projectId)
            .phases
            .firstWhere((phase) => phase.id == widget.phaseId);
  late final _title = RecordTextController(text: _original?.title);
  late final _description = RecordTextController(text: _original?.description);
  late final _deadline = TextEditingController(
    text: _original == null ? '' : widget.copy.date(_original.deadline),
  );
  late final List<String> _taskIds = [
    for (final task in _original?.tasks ?? <ProjectTask>[]) task.id,
  ];
  late final List<bool> _taskChecks = [
    for (final task in _original?.tasks ?? <ProjectTask>[]) task.isChecked,
  ];
  late final List<RecordTextController> _taskTitles = [
    for (final task in _original?.tasks ?? <ProjectTask>[])
      RecordTextController(text: task.title),
  ];
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _deadline.dispose();
    for (final controller in _taskTitles) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final project = widget.store.project(widget.projectId);
      final phase = ProjectPhase(
        id: _original?.id ?? widget.store.newProjectId(),
        title: _title.text,
        description: _description.text,
        deadline: widget.copy.parseDate(_deadline.text)!,
        tasks: [
          for (var index = 0; index < _taskIds.length; index++)
            ProjectTask(
              id: _taskIds[index],
              title: _taskTitles[index].text,
              isChecked: _taskChecks[index],
            ),
        ],
        isCompleted: _original?.isCompleted ?? false,
      );
      await widget.store.saveProject(project.withPhase(phase));
      if (mounted) Navigator.of(context).pop(phase.id);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = widget.copy.saveError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.store.canEditCourse(
      widget.store.project(widget.projectId).courseId,
    )) {
      return ArchivedCourseNotice(persian: widget.copy.persian);
    }
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _original == null ? widget.copy.addPhase : widget.copy.editPhase,
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    TextFormField(
                      key: const ValueKey('phase-title'),
                      controller: _title,
                      enabled: !_saving,
                      decoration: InputDecoration(
                        labelText: widget.copy.phaseTitle,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? widget.copy.requiredField
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('phase-description'),
                      controller: _description,
                      enabled: !_saving,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: widget.copy.description,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('phase-deadline'),
                      controller: _deadline,
                      enabled: !_saving,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        labelText: widget.copy.deadline,
                        hintText: widget.copy.dateHint,
                        helperText: widget.copy.dateHelp,
                      ),
                      validator: (value) =>
                          widget.copy.parseDate(value ?? '') == null
                          ? widget.copy.invalidDate
                          : null,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.copy.tasks,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    for (var index = 0; index < _taskIds.length; index++)
                      Padding(
                        key: ValueKey('task-row-${_taskIds[index]}'),
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                key: ValueKey('task-title-$index'),
                                controller: _taskTitles[index],
                                enabled: !_saving,
                                decoration: InputDecoration(
                                  labelText: widget.copy.taskTitle,
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? widget.copy.requiredField
                                    : null,
                              ),
                            ),
                            IconButton(
                              tooltip: widget.copy.choose(
                                'حذف کار',
                                'Remove task',
                              ),
                              onPressed: _saving
                                  ? null
                                  : () => setState(() {
                                      _taskIds.removeAt(index);
                                      _taskChecks.removeAt(index);
                                      _taskTitles.removeAt(index).dispose();
                                    }),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                          ],
                        ),
                      ),
                    TextButton.icon(
                      key: const ValueKey('add-phase-task'),
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                              _taskIds.add(widget.store.newProjectId());
                              _taskChecks.add(false);
                              _taskTitles.add(RecordTextController());
                            }),
                      icon: const Icon(Icons.add),
                      label: Text(widget.copy.addTask),
                    ),
                    if (_error != null)
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const ValueKey('save-phase'),
                      onPressed: _saving ? null : _save,
                      child: Text(
                        _saving ? widget.copy.saving : widget.copy.savePhase,
                      ),
                    ),
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(widget.copy.cancel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
