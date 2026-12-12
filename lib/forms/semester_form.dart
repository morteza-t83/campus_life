import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../storage/semester_store.dart';
import 'semester_date_picker.dart';

class SemesterForm extends StatefulWidget {
  const SemesterForm({
    super.key,
    required this.store,
    required this.copy,
    this.archiveSemesterId,
  });
  final String? archiveSemesterId;
  final SemesterStore store;
  final SemesterCopy copy;

  @override
  State<SemesterForm> createState() => _SemesterFormState();
}

class _SemesterFormState extends State<SemesterForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.store.createSemester(
        archiveSemesterId: widget.archiveSemesterId,
        title: _title.text,
        startDate: widget.copy.parseDate(_start.text)!,
        endDate: widget.copy.parseDate(_end.text)!,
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

  Future<void> _pickDate(TextEditingController controller) async {
    final selected = await pickSemesterDate(
      context,
      widget.copy,
      widget.copy.parseDate(controller.text),
    );
    if (selected != null && mounted) {
      controller.text = widget.copy.date(selected);
      _form.currentState?.validate();
    }
  }

  Widget _dateField(
    TextEditingController controller,
    String label, {
    bool end = false,
  }) {
    final copy = widget.copy;
    return TextFormField(
      controller: controller,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      enabled: !_saving,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.text,
      textInputAction: end ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: copy.dateHint,
        helperText: copy.dateHelp,
        suffixIcon: IconButton(
          tooltip: label,
          onPressed: _saving ? null : () => _pickDate(controller),
          icon: const Icon(Icons.calendar_today_outlined, size: 20),
        ),
      ),
      validator: (value) {
        final date = copy.parseDate(value ?? '');
        if (date == null) return copy.invalidDate;
        final start = copy.parseDate(_start.text);
        if (end && start != null && date.isBefore(start)) {
          return copy.invalidOrder;
        }
        return null;
      },
      onFieldSubmitted: end ? (_) => _save() : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(copy.add),
          leading: IconButton(
            tooltip: copy.cancel,
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            icon: const BackButtonIcon(),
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
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    TextFormField(
                      controller: _title,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      enabled: !_saving,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: copy.title,
                        hintText: copy.titleHint,
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? copy.requiredTitle
                          : null,
                    ),
                    const SizedBox(height: 24),
                    _dateField(_start, copy.start),
                    const SizedBox(height: 24),
                    _dateField(_end, copy.end, end: true),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? copy.saving : copy.add),
                    ),
                    const SizedBox(height: 8),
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
