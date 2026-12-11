import 'package:flutter/material.dart';

import 'semester_copy.dart';

String timetableDay(SemesterCopy copy, int day, {bool short = false}) {
  const persian = [
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
    'شنبه',
    'یکشنبه',
  ];
  const compact = ['۲شنبه', '۳شنبه', '۴شنبه', '۵شنبه', 'جمعه', 'شنبه', '۱شنبه'];
  const english = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return copy.choose(
    (short ? compact : persian)[day - 1],
    short ? english[day - 1].substring(0, 3) : english[day - 1],
  );
}

String timetableClock(BuildContext context, int minute) =>
    TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context);
