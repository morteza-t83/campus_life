import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';

class ActivityTimeField extends StatelessWidget {
  const ActivityTimeField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.copy,
    required this.label,
    required this.enabled,
    this.readOnly = false,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final SemesterCopy copy;
  final String label;
  final bool enabled;
  final bool readOnly;

  Future<void> _pickTime(BuildContext context) async {
    final current = copy.parseTime(controller.text);
    final selected = await showTimePicker(
      context: context,
      initialTime: current == null
          ? TimeOfDay.now()
          : TimeOfDay(hour: current.$1, minute: current.$2),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (context.mounted && selected != null) {
      final hour = selected.hour.toString().padLeft(2, '0');
      final minute = selected.minute.toString().padLeft(2, '0');
      controller.text = copy.number('$hour:$minute');
    }
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    key: fieldKey,
    controller: controller,
    enabled: enabled,
    textDirection: TextDirection.ltr,
    keyboardType: TextInputType.text,
    decoration: InputDecoration(
      labelText: label,
      hintText: copy.number('14:30'),
      suffixIcon: IconButton(
        tooltip: copy.choose('انتخاب زمان', 'Select time'),
        onPressed: enabled && !readOnly ? () => _pickTime(context) : null,
        icon: const Icon(Icons.access_time, size: 20),
      ),
    ),
    validator: (value) => copy.parseTime(value ?? '') == null
        ? copy.choose('زمان معتبر وارد کنید.', 'Enter a valid time.')
        : null,
  );
}
