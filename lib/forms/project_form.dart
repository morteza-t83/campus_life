import 'package:flutter/material.dart';

import 'archived_course_notice.dart';

import '../localization/project_copy.dart';
import '../models/project.dart';
import '../storage/semester_store.dart';
import 'record_text_controller.dart';

class ProjectForm extends StatefulWidget {
  const ProjectForm({
    super.key,
    required this.store,
    required this.copy,
    required this.courseId,
    this.project,
  });

  final SemesterStore store;
  final ProjectCopy copy;
  final String courseId;
  final Project? project;

  @override
  State<ProjectForm> createState() => _ProjectFormState();
}

class _ProjectFormState extends State<ProjectForm> {
  final _form = GlobalKey<FormState>();
  late final _title = RecordTextController(text: widget.project?.title);
  late final _description = RecordTextController(
    text: widget.project?.description,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final project = widget.project == null
        ? Project(
            id: widget.store.newProjectId(),
            courseId: widget.courseId,
            title: _title.text,
            description: _description.text,
            phases: const [],
            createdAt: DateTime.now().toUtc(),
          )
        : widget.project!.copyWith(
            title: _title.text,
            description: _description.text,
          );
    try {
      await widget.store.saveProject(project);
      if (mounted) Navigator.of(context).pop(project.id);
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
    if (!widget.store.canEditCourse(widget.courseId)) {
      return ArchivedCourseNotice(persian: widget.copy.persian);
    }
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.project == null
                ? widget.copy.addProject
                : widget.copy.editProject,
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
                      key: const ValueKey('project-title'),
                      controller: _title,
                      enabled: !_saving,
                      decoration: InputDecoration(
                        labelText: widget.copy.projectTitle,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? widget.copy.requiredField
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('project-description'),
                      controller: _description,
                      enabled: !_saving,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: widget.copy.description,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_error != null)
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      key: const ValueKey('save-project'),
                      onPressed: _saving ? null : _save,
                      child: Text(
                        _saving ? widget.copy.saving : widget.copy.saveProject,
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
