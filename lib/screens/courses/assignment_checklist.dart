import 'package:flutter/material.dart';

import '../../localization/assignment_copy.dart';
import '../../models/assignment.dart';
import '../../widgets/record_text.dart';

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
    final green = theme.brightness == Brightness.dark
        ? const Color(0xff4ade80)
        : const Color(0xff15803d);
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
          Semantics(
            checked: item.checked,
            enabled: onToggle != null,
            child: InkWell(
              key: ValueKey('assignment-item-${item.id}'),
              borderRadius: BorderRadius.circular(8),
              onTap: onToggle == null ? null : () => onToggle!(index),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Icon(
                      item.checked ? Icons.task_alt : Icons.close,
                      size: 22,
                      color: item.checked
                          ? green
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: RecordText(
                          item.title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: item.checked
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
