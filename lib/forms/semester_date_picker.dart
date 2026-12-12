import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../localization/semester_copy.dart';

Future<DateTime?> pickSemesterDate(
  BuildContext context,
  SemesterCopy copy,
  DateTime? initial,
) {
  final today = DateTime.now();
  final selected = initial ?? DateTime.utc(today.year, today.month, today.day);
  if (!copy.persian) {
    return showDatePicker(
      context: context,
      initialDate: selected,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      locale: const Locale('en'),
    );
  }
  return showDialog<DateTime>(
    context: context,
    builder: (context) => _JalaliDatePicker(initial: selected, copy: copy),
  );
}

class _JalaliDatePicker extends StatefulWidget {
  const _JalaliDatePicker({required this.initial, required this.copy});

  final DateTime initial;
  final SemesterCopy copy;

  @override
  State<_JalaliDatePicker> createState() => _JalaliDatePickerState();
}

class _JalaliDatePickerState extends State<_JalaliDatePicker> {
  late Jalali _month;

  @override
  void initState() {
    super.initState();
    _month = Gregorian.fromDateTime(widget.initial).toJalali().withDay(1);
  }

  @override
  Widget build(BuildContext context) {
    final firstWeekday = _month.weekDay - 1;
    final days = _month.monthLength;
    final names = [
      'فروردین',
      'اردیبهشت',
      'خرداد',
      'تیر',
      'مرداد',
      'شهریور',
      'مهر',
      'آبان',
      'آذر',
      'دی',
      'بهمن',
      'اسفند',
    ];
    return AlertDialog(
      title: Text(
        '${names[_month.month - 1]} ${widget.copy.number(_month.year)}',
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'ماه قبل',
                  onPressed: () =>
                      setState(() => _month = _month.addMonths(-1)),
                  icon: const Icon(Icons.chevron_right),
                ),
                IconButton(
                  tooltip: 'سال قبل',
                  onPressed: () => setState(() => _month = _month.addYears(-1)),
                  icon: const Icon(Icons.keyboard_double_arrow_right),
                ),
                IconButton(
                  tooltip: 'سال بعد',
                  onPressed: () => setState(() => _month = _month.addYears(1)),
                  icon: const Icon(Icons.keyboard_double_arrow_left),
                ),
                IconButton(
                  tooltip: 'ماه بعد',
                  onPressed: () => setState(() => _month = _month.addMonths(1)),
                  icon: const Icon(Icons.chevron_left),
                ),
              ],
            ),
            Row(
              children: [
                for (final day in ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'])
                  Expanded(child: Center(child: Text(day))),
              ],
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              itemCount: firstWeekday + days,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
              ),
              itemBuilder: (context, index) {
                final day = index - firstWeekday + 1;
                if (day < 1) return const SizedBox.shrink();
                final date = _month.withDay(day);
                return TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => Navigator.pop(
                    context,
                    DateTime.utc(
                      date.toGregorian().year,
                      date.toGregorian().month,
                      date.toGregorian().day,
                    ),
                  ),
                  child: Text(widget.copy.number(day)),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.copy.cancel),
        ),
      ],
    );
  }
}
