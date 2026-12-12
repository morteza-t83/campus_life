import 'package:flutter/material.dart';

import '../../widgets/route_header.dart';
import '../../widgets/surface_panel.dart';

import '../../forms/project_form.dart';
import '../../forms/project_phase_form.dart';
import '../../localization/project_copy.dart';
import '../../models/project.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';
import 'project_phase_details.dart';

export 'project_phase_details.dart';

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
        leading: routeBackButton(context),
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
                SurfacePanel(
                  children: [
                    if (current.description.isNotEmpty) ...[
                      RecordText(current.description),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      widget.copy.progress(
                        current.checkedCount,
                        current.taskCount,
                      ),
                    ),
                    LinearProgressIndicator(value: current.progress),
                    const SizedBox(height: 20),
                    Text(
                      widget.copy.phases,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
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
