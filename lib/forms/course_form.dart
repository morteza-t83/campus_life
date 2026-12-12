import 'package:flutter/material.dart';

import 'archived_course_notice.dart';

import '../localization/course_copy.dart';
import '../models/course.dart';
import '../storage/semester_store.dart';
import 'record_text_controller.dart';

class CourseForm extends StatefulWidget {
  const CourseForm({
    super.key,
    required this.store,
    required this.copy,
    this.course,
  });
  final SemesterStore store;
  final CourseCopy copy;
  final Course? course;

  @override
  State<CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends State<CourseForm> {
  final _form = GlobalKey<FormState>();
  late final _title = RecordTextController(text: widget.course?.title);
  late final _code = RecordTextController(text: widget.course?.code);
  late final _instructor = RecordTextController(
    text: widget.course?.instructor,
  );
  late final _room = RecordTextController(text: widget.course?.defaultRoom);
  late final _credits = TextEditingController(
    text: widget.copy.number(widget.course?.credits ?? 3),
  );
  late String _color = widget.course?.colorHex ?? '#2563EB';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_title, _code, _instructor, _room, _credits]) {
      controller.dispose();
    }
    super.dispose();
  }

  int? get _creditValue {
    return int.tryParse(widget.copy.normalizeDigits(_credits.text.trim()));
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.store.saveCourse(
        id: widget.course?.id,
        title: _title.text,
        code: _code.text,
        instructor: _instructor.text,
        credits: _creditValue!,
        colorHex: _color,
        defaultRoom: _room.text,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = widget.copy.saveError;
        });
      }
    }
  }

  Widget _field(
    String key,
    String label,
    TextEditingController controller, {
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      key: ValueKey(key),
      style: key == 'course-code' ? const TextStyle(fontFamily: 'Inter') : null,
      controller: controller,
      enabled: !_saving,
      decoration: InputDecoration(labelText: label),
      validator: (value) => required && (value == null || value.trim().isEmpty)
          ? widget.copy.requiredField
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    if (course != null && !widget.store.canEditCourse(course.id)) {
      return ArchivedCourseNotice(persian: widget.copy.persian);
    }
    final copy = widget.copy;
    final colors = {
      '#2563EB',
      '#0D9488',
      '#7C3AED',
      '#D97706',
      '#DC2626',
      _color,
    };
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.course == null ? copy.addCourse : copy.editCourse),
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
                    _field('course-title', copy.courseTitle, _title),
                    _field('course-code', copy.code, _code),
                    _field('course-instructor', copy.instructor, _instructor),
                    TextFormField(
                      key: const ValueKey('course-credits'),
                      controller: _credits,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: copy.credits),
                      validator: (_) =>
                          _creditValue == null ||
                              _creditValue! < 1 ||
                              _creditValue! > 6
                          ? copy.creditError
                          : null,
                    ),
                    const SizedBox(height: 16),
                    _field('course-room', copy.room, _room, required: false),
                    Text(copy.color),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final color in colors)
                          Semantics(
                            label: '${copy.color} $color',
                            selected: color == _color,
                            button: true,
                            child: InkWell(
                              key: ValueKey('color-$color'),
                              onTap: _saving
                                  ? null
                                  : () => setState(() => _color = color),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Color(
                                    int.parse(color.substring(1), radix: 16) |
                                        0xff000000,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: color == _color
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton(
                      key: const ValueKey('save-course'),
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? copy.saving : copy.save),
                    ),
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(copy.cancel),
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
