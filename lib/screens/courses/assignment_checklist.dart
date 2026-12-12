import 'package:flutter/material.dart';

import '../../localization/assignment_copy.dart';
import '../../models/assignment.dart';
import '../../widgets/checklist_row.dart';

class AssignmentChecklist extends StatelessWidget {
  const AssignmentChecklist({
    super.key,
    required this.assignment,
    required this.copy,
    required this.onToggle,
  });

  final Assignment assignment;
  final AssignmentCopy copy;
  final ValueChanged<int>? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = assignment.items;
    final checked = items.where((item) => item.checked).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          copy.questionChecklist(checked, items.length),
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        for (final (index, item) in items.indexed)
          ChecklistRow(
            key: ValueKey('assignment-item-${item.id}'),
            title: item.title,
            checked: item.checked,
            onTap: onToggle == null ? null : () => onToggle!(index),
          ),
      ],
    );
  }
}

Future<void> toggleAssignmentItem(
  BuildContext context, {
  required Assignment assignment,
  required int index,
  required AssignmentCopy copy,
  required Future<void> Function(Assignment) save,
}) async {
  final items = [...assignment.items];
  final item = items[index];
  items[index] = item.copyWith(checked: !item.checked);
  final updated = assignment.copyWith(items: items);
  await save(updated);
  if (!context.mounted ||
      item.checked ||
      updated.isCompleted ||
      items.any((item) => !item.checked)) {
    return;
  }
  final complete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(copy.completionPrompt),
      actions: [
        TextButton(
          key: const ValueKey('defer-assignment'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(copy.defer),
        ),
        FilledButton(
          key: const ValueKey('confirm-assignment'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(copy.complete),
        ),
      ],
    ),
  );
  if (complete == true && context.mounted) {
    await save(updated.copyWith(isCompleted: true));
  }
}
