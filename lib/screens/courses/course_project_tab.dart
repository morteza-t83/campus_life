import 'package:flutter/material.dart';

import '../../localization/project_copy.dart';
import '../../models/project.dart';
import '../../widgets/record_text.dart';

class CourseProjectTab extends StatelessWidget {
  const CourseProjectTab({
    super.key,
    required this.projects,
    required this.projectCopy,
    required this.editable,
    required this.onOpenProject,
    required this.onAddProject,
  });

  final List<Project> projects;
  final ProjectCopy projectCopy;
  final bool editable;
  final ValueChanged<String> onOpenProject;
  final VoidCallback onAddProject;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        projectCopy.projects,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 12),
      if (projects.isEmpty) Text(projectCopy.noProjects),
      for (final project in projects)
        Card(
          child: ListTile(
            key: ValueKey('project-${project.id}'),
            title: RecordText(project.title),
            subtitle: Text(
              '${projectCopy.progress(project.checkedCount, project.taskCount)} · ${projectCopy.number(project.phases.length)} ${projectCopy.phases}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpenProject(project.id),
          ),
        ),
      const SizedBox(height: 12),
      if (editable)
        FilledButton.icon(
          key: const ValueKey('add-project'),
          onPressed: onAddProject,
          icon: const Icon(Icons.add),
          label: Text(projectCopy.addProject),
        ),
    ],
  );
}
