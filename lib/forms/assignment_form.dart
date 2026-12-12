import 'package:flutter/material.dart';

import 'archived_course_notice.dart';

import '../localization/assignment_copy.dart';
import '../models/assignment.dart';
import '../storage/semester_store.dart';
import 'record_text_controller.dart';

class AssignmentForm extends StatefulWidget {
  const AssignmentForm({
    super.key,
    required this.store,
    required this.courseId,
    required this.copy,
    this.assignment,
  });
  final SemesterStore store;
  final String courseId;
  final AssignmentCopy copy;
  final Assignment? assignment;

  @override
  State<AssignmentForm> createState() => _AssignmentFormState();
}

class _AssignmentFormState extends State<AssignmentForm> {
  final _form = GlobalKey<FormState>();
  late final _title = RecordTextController(text: widget.assignment?.title);
  late final _description = RecordTextController(
    text: widget.assignment?.description,
  );
  late final _questions = TextEditingController(
    text: '${widget.assignment?.questionCount ?? 0}',
  );
  late final _definitionDate = TextEditingController(
    text: widget.copy.date(
      widget.assignment?.createdAt.toLocal() ?? DateTime.now(),
    ),
  );
  late final _deadlineDate = TextEditingController(
    text: widget.copy.date(
      widget.assignment?.deadline.toLocal() ??
          DateTime.now().add(const Duration(days: 1)),
    ),
  );
  late final _deadlineTime = TextEditingController(
    text: widget.copy.number(
      '${(widget.assignment?.deadline.toLocal().hour ?? 23).toString().padLeft(2, '0')}:${(widget.assignment?.deadline.toLocal().minute ?? 59).toString().padLeft(2, '0')}',
    ),
  );
  late final List<AssignmentItem> _items = [...?widget.assignment?.items];
  bool _saving = false;
  String? _error;
  bool get _hasExtensions => widget.assignment?.extensions.isNotEmpty ?? false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _questions.dispose();
    _definitionDate.dispose();
    _deadlineDate.dispose();
    _deadlineTime.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final definitionDate = widget.copy.parseDate(_definitionDate.text)!;
      final date = widget.copy.parseDate(_deadlineDate.text)!;
      final time = widget.copy
          .normalizeDigits(_deadlineTime.text)
          .split(':')
          .map(int.parse)
          .toList();
      final questionCount = int.parse(
        widget.copy.normalizeDigits(_questions.text.trim()),
      );
      final items = _items.isNotEmpty
          ? _items
          : List.generate(
              questionCount,
              (index) => AssignmentItem(
                id: widget.store.newAssignmentId(),
                title: widget.copy.questionLabel(index + 1),
              ),
            );
      await widget.store.saveAssignment(
        Assignment(
          id: widget.assignment?.id ?? widget.store.newAssignmentId(),
          courseId: widget.courseId,
          title: _title.text,
          description: _description.text.trim(),
          createdAt: DateTime(
            definitionDate.year,
            definitionDate.month,
            definitionDate.day,
          ),
          deadline:
              (_hasExtensions ? widget.assignment?.deadline : null) ??
              DateTime(date.year, date.month, date.day, time[0], time[1]),
          extensions: widget.assignment?.extensions ?? const [],
          questionCount: questionCount,
          items: items,
          isCompleted: widget.assignment?.isCompleted ?? false,
        ),
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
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
            widget.assignment == null
                ? widget.copy.addAssignment
                : widget.copy.editAssignment,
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
                      key: const ValueKey('assignment-title'),
                      controller: _title,
                      decoration: InputDecoration(
                        labelText: widget.copy.titleLabel,
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? widget.copy.requiredField
                          : null,
                    ),
                    TextFormField(
                      key: const ValueKey('assignment-description'),
                      controller: _description,
                      decoration: InputDecoration(
                        labelText: widget.copy.descriptionLabel,
                      ),
                      maxLines: 3,
                    ),
                    TextFormField(
                      key: const ValueKey('assignment-questions'),
                      controller: _questions,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: widget.copy.questionsLabel,
                      ),
                      validator: (v) {
                        final n = int.tryParse(
                          widget.copy.normalizeDigits((v ?? '').trim()),
                        );
                        return n == null || n < 0
                            ? widget.copy.invalidNumber
                            : null;
                      },
                    ),
                    TextFormField(
                      key: const ValueKey('assignment-definition-date'),
                      controller: _definitionDate,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        labelText: widget.copy.definitionDate,
                        hintText: widget.copy.dateHint,
                      ),
                      validator: (value) =>
                          widget.copy.parseDate(value ?? '') == null
                          ? widget.copy.invalidDate
                          : null,
                    ),
                    TextFormField(
                      key: const ValueKey('assignment-deadline'),
                      controller: _deadlineDate,
                      readOnly: _hasExtensions,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        labelText: widget.copy.deadlineLabel,
                        hintText: widget.copy.dateHint,
                      ),
                      validator: (value) =>
                          widget.copy.parseDate(value ?? '') == null
                          ? widget.copy.invalidDate
                          : null,
                    ),
                    TextFormField(
                      key: const ValueKey('assignment-deadline-time'),
                      controller: _deadlineTime,
                      readOnly: _hasExtensions,
                      textDirection: TextDirection.ltr,
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        labelText: widget.copy.deadlineTime,
                        hintText: 'HH:mm',
                      ),
                      validator: (value) {
                        final normalized = widget.copy.normalizeDigits(
                          value ?? '',
                        );
                        final match = RegExp(r'^(\d{1,2}):(\d{2})$')
                            .firstMatch(normalized);
                        if (match == null ||
                            int.parse(match[1]!) > 23 ||
                            int.parse(match[2]!) > 59) {
                          return widget.copy.invalidTime;
                        }
                        return null;
                      },
                    ),
                    Text(
                      widget.copy.checklistLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (var i = 0; i < _items.length; i++)
                      ListTile(
                        title: Text(_items[i].title),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => setState(() => _items.removeAt(i)),
                        ),
                      ),
                    TextButton.icon(
                      key: const ValueKey('add-assignment-item'),
                      icon: const Icon(Icons.add),
                      label: Text(widget.copy.itemLabel),
                      onPressed: () async {
                        var title = '';
                        final value = await showDialog<String>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(widget.copy.itemLabel),
                            content: TextField(
                              key: const ValueKey('assignment-item-title'),
                              onChanged: (value) => title = value,
                              autofocus: true,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(widget.copy.cancel),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, title.trim()),
                                child: Text(widget.copy.add),
                              ),
                            ],
                          ),
                        );
                        if (mounted && value != null && value.isNotEmpty) {
                          setState(
                            () => _items.add(
                              AssignmentItem(
                                id: widget.store.newAssignmentId(),
                                title: value,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    if (_error != null)
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    FilledButton(
                      key: const ValueKey('save-assignment'),
                      onPressed: _saving ? null : _save,
                      child: Text(widget.copy.saveAssignment),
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
