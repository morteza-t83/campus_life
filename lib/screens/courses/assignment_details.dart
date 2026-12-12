import 'package:flutter/material.dart';

import '../../forms/assignment_form.dart';
import '../../forms/deadline_extension_sheet.dart';
import '../../localization/assignment_copy.dart';
import '../../models/assignment.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';

class AssignmentDetails extends StatefulWidget {
  const AssignmentDetails({
    super.key,
    required this.store,
    required this.assignmentId,
    required this.copy,
  });
  final SemesterStore store;
  final String assignmentId;
  final AssignmentCopy copy;
  @override
  State<AssignmentDetails> createState() => _AssignmentDetailsState();
}

class _AssignmentDetailsState extends State<AssignmentDetails> {
  bool _saving = false;

  Future<void> _update(Assignment value) async {
    setState(() => _saving = true);
    try {
      await widget.store.saveAssignment(value);
      if (mounted) setState(() {});
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _check(Assignment assignment, int index, bool checked) async {
    final items = [...assignment.items];
    items[index] = items[index].copyWith(checked: checked);
    await _update(assignment.copyWith(items: items));
    if (!checked ||
        !items.every((item) => item.checked) ||
        !mounted ||
        assignment.isCompleted) {
      return;
    }
    final complete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.copy.completionPrompt),
        actions: [
          TextButton(
            key: const ValueKey('defer-assignment'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(widget.copy.defer),
          ),
          FilledButton(
            key: const ValueKey('confirm-assignment'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(widget.copy.complete),
          ),
        ],
      ),
    );
    if (complete == true) {
      await _update(
        widget.store
            .assignment(widget.assignmentId)
            .copyWith(isCompleted: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignment = widget.store.assignment(widget.assignmentId);
    final readOnly = !widget.store.canEditCourse(assignment.courseId);
    final copy = widget.copy;
    return Scaffold(
      appBar: AppBar(
        title: RecordText(assignment.title),
        actions: [
          IconButton(
            key: const ValueKey('edit-assignment'),
            tooltip: copy.editAssignment,
            onPressed: readOnly || _saving
                ? null
                : () async {
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AssignmentForm(
                          store: widget.store,
                          courseId: assignment.courseId,
                          copy: copy,
                          assignment: assignment,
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
                Text(
                  copy.statusLabel(assignment.statusAt(DateTime.now())),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text('${copy.number((assignment.progress * 100).round())}%'),
                LinearProgressIndicator(value: assignment.progress),
                const SizedBox(height: 16),
                RecordText(assignment.description),
                Text(
                  '${copy.deadlineLabel} · ${copy.deadlineDateTime(assignment.effectiveDeadline)}',
                ),
                OutlinedButton.icon(
                  key: const ValueKey('extend-deadline'),
                  onPressed: readOnly || _saving
                      ? null
                      : () async {
                          await showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            enableDrag: false,
                            isDismissible: false,
                            builder: (_) => DeadlineExtensionSheet(
                              assignment: assignment,
                              copy: copy,
                              save: widget.store.saveAssignment,
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(copy.extendDeadline),
                ),
                if (assignment.extensions.isNotEmpty) ...[
                  Text(
                    copy.extensionHistory,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${copy.originalDeadline} · ${copy.deadlineDateTime(assignment.deadline)}',
                  ),
                  for (final (index, extension)
                      in assignment.extensions.indexed) ...[
                    Text(
                      '${copy.deadlineDateTime(extension.deadline)} · '
                      '${copy.extensionDuration(assignment.extensionDurationAt(index))}',
                    ),
                    if (extension.reason case final reason?) RecordText(reason),
                  ],
                ],
                Text(
                  '${copy.questionsLabel}: ${copy.number(assignment.questionCount)}',
                ),
                const SizedBox(height: 16),
                Text(
                  copy.checklistLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (var i = 0; i < assignment.items.length; i++)
                  CheckboxListTile(
                    key: ValueKey('assignment-item-${assignment.items[i].id}'),
                    value: assignment.items[i].checked,
                    title: RecordText(assignment.items[i].title),
                    onChanged: readOnly || _saving
                        ? null
                        : (value) => _check(assignment, i, value ?? false),
                  ),
                FilledButton(
                  key: const ValueKey('toggle-assignment-completion'),
                  onPressed: readOnly || _saving
                      ? null
                      : () => _update(
                          assignment.copyWith(
                            isCompleted: !assignment.isCompleted,
                          ),
                        ),
                  child: Text(
                    assignment.isCompleted ? copy.reopen : copy.complete,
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
