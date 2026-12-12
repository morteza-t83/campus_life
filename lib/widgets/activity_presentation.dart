import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../models/activity.dart';

extension ActivityPresentation on ActivityType {
  IconData get icon => switch (this) {
    ActivityType.assignment => Icons.assignment_outlined,
    ActivityType.phase => Icons.flag_outlined,
    ActivityType.assessment => Icons.school_outlined,
    ActivityType.quiz => Icons.quiz_outlined,
    ActivityType.event => Icons.event_outlined,
  };

  String label(SemesterCopy copy) => switch (this) {
    ActivityType.assignment => copy.choose('تمرین', 'Assignment'),
    ActivityType.phase => copy.choose('مرحله پروژه', 'Project Phase'),
    ActivityType.assessment => copy.choose('آزمون', 'Assessment'),
    ActivityType.quiz => copy.choose('آزمونک', 'Quiz'),
    ActivityType.event => copy.choose('رویداد', 'Event'),
  };

  Color color(ColorScheme scheme) => switch (this) {
    ActivityType.assignment => scheme.tertiary,
    ActivityType.phase => scheme.secondary,
    ActivityType.assessment => scheme.primary,
    ActivityType.quiz => scheme.onSurfaceVariant,
    ActivityType.event => scheme.error,
  };
}
