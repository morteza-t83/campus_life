import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import 'semester_date_picker.dart';

class ActivityDateField extends StatelessWidget {
  const ActivityDateField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.copy,
    required this.enabled,
    this.label,
    this.readOnly = false,
    this.helperText,
    this.validator,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final SemesterCopy copy;
  final bool enabled;
  final String? label;
  final bool readOnly;
  final String? helperText;
  final String? Function(String?)? validator;

  Future<void> _pickDate(BuildContext context) async {
    final date = await pickSemesterDate(
      context,
      copy,
      copy.parseDate(controller.text),
    );
    if (context.mounted && date != null) {
      controller.text = copy.date(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = this.label ?? copy.choose('تاریخ', 'Date');
    return TextFormField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      readOnly: readOnly,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: copy.dateHint,
        helperText: helperText ?? copy.dateHelp,
        suffixIcon: IconButton(
          tooltip: label,
          onPressed: enabled && !readOnly ? () => _pickDate(context) : null,
          icon: const Icon(Icons.calendar_today_outlined, size: 20),
        ),
      ),
      validator:
          validator ??
          (value) =>
              copy.parseDate(value ?? '') == null ? copy.invalidDate : null,
    );
  }
}
