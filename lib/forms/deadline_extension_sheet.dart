import 'package:flutter/material.dart';

import 'activity_date_field.dart';

import '../localization/assignment_copy.dart';
import '../models/assignment.dart';
import '../widgets/record_text.dart';

Future<void> openDeadlineExtension(
  BuildContext context,
  Assignment assignment,
  AssignmentCopy copy,
  Future<void> Function(Assignment) save,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  enableDrag: false,
  isDismissible: false,
  builder: (_) =>
      DeadlineExtensionSheet(assignment: assignment, copy: copy, save: save),
);

class DeadlineExtensionSheet extends StatefulWidget {
  const DeadlineExtensionSheet({
    super.key,
    required this.assignment,
    required this.copy,
    required this.save,
  });

  final Assignment assignment;
  final AssignmentCopy copy;
  final Future<void> Function(Assignment) save;

  @override
  State<DeadlineExtensionSheet> createState() => _DeadlineExtensionSheetState();
}

class _DeadlineExtensionSheetState extends State<DeadlineExtensionSheet> {
  final _form = GlobalKey<FormState>();
  late final _date = TextEditingController(
    text: widget.copy.date(widget.assignment.effectiveDeadline.toLocal()),
  );
  final _reason = TextEditingController();
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _date.dispose();
    _reason.dispose();
    super.dispose();
  }

  DateTime? _deadline(String? input) {
    final date = widget.copy.parseDate(input ?? '');
    if (date == null) return null;
    return DateTime(date.year, date.month, date.day, 23, 59);
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.save(
        widget.assignment.extendDeadline(
          _deadline(_date.text)!,
          reason: _reason.text,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);
    return PopScope(
      canPop: !_saving,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            40 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        copy.extendDeadline,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                RecordText(
                  widget.assignment.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF422509)
                        : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final original = Text(
                          '${copy.originalDeadline}\n${copy.deadlineDateTime(widget.assignment.deadline)}',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        );
                        final field = ActivityDateField(
                          fieldKey: const ValueKey('extension-date'),
                          controller: _date,
                          copy: copy,
                          enabled: !_saving,
                          label: copy.newDeadline,
                          helperText: copy.number('23:59'),
                          validator: (input) {
                            final value = _deadline(input);
                            if (value == null) return copy.invalidDate;
                            return value.isAfter(
                                  widget.assignment.effectiveDeadline,
                                )
                                ? null
                                : copy.laterDeadline;
                          },
                        );
                        return constraints.maxWidth < 290 ||
                                MediaQuery.textScalerOf(context).scale(14) > 18
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  original,
                                  const SizedBox(height: 8),
                                  field,
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(child: original),
                                  const SizedBox(width: 8),
                                  Expanded(child: field),
                                ],
                              );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(copy.extensionReason),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('extension-reason'),
                  controller: _reason,
                  enabled: !_saving,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
                if (_failed) Text(copy.saveError),
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('save-extension'),
                  onPressed: _saving ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: dark ? Colors.black : Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(copy.saveExtension),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
