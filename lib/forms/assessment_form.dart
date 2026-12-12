import 'package:flutter/material.dart';

import 'archived_course_notice.dart';

import '../localization/assessment_copy.dart';
import '../models/assessment.dart';
import '../storage/semester_store.dart';
import 'activity_date_field.dart';
import 'activity_time_field.dart';

class AssessmentForm extends StatefulWidget {
  const AssessmentForm({
    super.key,
    required this.store,
    required this.courseId,
    required this.copy,
    this.assessment,
  });
  final SemesterStore store;
  final String courseId;
  final AssessmentCopy copy;
  final Assessment? assessment;

  @override
  State<AssessmentForm> createState() => _AssessmentFormState();
}

class _AssessmentFormState extends State<AssessmentForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.assessment?.title);
  late final _date = TextEditingController(
    text: widget.assessment == null
        ? ''
        : widget.copy.date(widget.assessment!.scheduledAt),
  );
  late final _time = TextEditingController(
    text: widget.assessment == null
        ? ''
        : widget.copy.clock(widget.assessment!.scheduledAt),
  );
  late final _location = TextEditingController(
    text: widget.assessment?.location,
  );
  late final _seat = TextEditingController(text: widget.assessment?.seat);
  late final _topics = TextEditingController(text: widget.assessment?.topics);
  late final _notes = TextEditingController(text: widget.assessment?.notes);
  late final _preparation = TextEditingController(
    text: (widget.assessment?.preparation ?? 0).toString(),
  );
  late AssessmentType _type = widget.assessment?.type ?? AssessmentType.midterm;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [
      _title,
      _date,
      _time,
      _location,
      _seat,
      _topics,
      _notes,
      _preparation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final day = widget.copy.parseDate(_date.text)!;
      final clock = widget.copy.parseTime(_time.text)!;
      await widget.store.saveAssessment(
        Assessment(
          id: widget.assessment?.id ?? widget.store.newAssessmentId(),
          courseId: widget.courseId,
          title: _title.text,
          type: _type,
          scheduledAt: DateTime(
            day.year,
            day.month,
            day.day,
            clock.$1,
            clock.$2,
          ),
          location: _location.text,
          seat: _seat.text,
          topics: _topics.text,
          notes: _notes.text,
          preparation: int.parse(
            widget.copy.normalizeDigits(_preparation.text.trim()),
          ),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = widget.copy.saveError;
        });
      }
    }
  }

  Widget _field(
    String key,
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
    int lines = 1,
    bool numeric = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: ValueKey(key),
      controller: controller,
      enabled: !_busy,
      maxLines: lines,
      textDirection: numeric ? TextDirection.ltr : null,
      keyboardType: numeric ? TextInputType.datetime : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: validator,
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!widget.store.canEditCourse(widget.courseId)) {
      return ArchivedCourseNotice(persian: widget.copy.persian);
    }
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.assessment == null
                ? widget.copy.add
                : widget.copy.editAssessment,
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
                    _field(
                      'assessment-title',
                      _title,
                      widget.copy.title,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? widget.copy.requiredField
                          : null,
                    ),
                    DropdownButtonFormField<AssessmentType>(
                      key: const ValueKey('assessment-type'),
                      initialValue: _type,
                      decoration: InputDecoration(labelText: widget.copy.type),
                      items: [
                        for (final type in AssessmentType.values)
                          DropdownMenuItem(
                            value: type,
                            child: Text(widget.copy.typeName(type)),
                          ),
                      ],
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _type = value!),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ActivityDateField(
                        fieldKey: const ValueKey('assessment-date'),
                        controller: _date,
                        copy: widget.copy,
                        enabled: !_busy,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: ActivityTimeField(
                        fieldKey: const ValueKey('assessment-time'),
                        controller: _time,
                        copy: widget.copy,
                        label: widget.copy.time,
                        enabled: !_busy,
                      ),
                    ),
                    _field(
                      'assessment-location',
                      _location,
                      widget.copy.location,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? widget.copy.requiredField
                          : null,
                    ),
                    _field('assessment-seat', _seat, widget.copy.seat),
                    _field(
                      'assessment-topics',
                      _topics,
                      widget.copy.topics,
                      lines: 3,
                    ),
                    _field(
                      'assessment-notes',
                      _notes,
                      widget.copy.notes,
                      lines: 3,
                    ),
                    _field(
                      'assessment-preparation',
                      _preparation,
                      widget.copy.preparation,
                      numeric: true,
                      validator: (v) {
                        final number = int.tryParse(
                          widget.copy.normalizeDigits((v ?? '').trim()),
                        );
                        return number == null || number < 0 || number > 100
                            ? widget.copy.preparationError
                            : null;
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
                      key: const ValueKey('save-assessment'),
                      onPressed: _busy ? null : _save,
                      child: Text(
                        _busy
                            ? widget.copy.choose('در حال ذخیره', 'Saving')
                            : widget.copy.save,
                      ),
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
