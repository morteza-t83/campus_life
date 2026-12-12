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
  });

  final Key fieldKey;
  final TextEditingController controller;
  final SemesterCopy copy;
  final bool enabled;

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
    final label = copy.choose('تاریخ', 'Date');
    return TextFormField(
      key: fieldKey,
      controller: controller,
      enabled: enabled,
      textDirection: TextDirection.ltr,
      keyboardType: TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: copy.dateHint,
        helperText: copy.dateHelp,
        suffixIcon: IconButton(
          tooltip: label,
          onPressed: enabled ? () => _pickDate(context) : null,
          icon: const Icon(Icons.calendar_today_outlined, size: 20),
        ),
      ),
      validator: (value) =>
          copy.parseDate(value ?? '') == null ? copy.invalidDate : null,
    );
  }
}
