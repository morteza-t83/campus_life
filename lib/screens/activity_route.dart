import 'package:flutter/material.dart';

import '../localization/assessment_copy.dart';
import '../localization/assignment_copy.dart';
import '../localization/project_copy.dart';
import '../localization/semester_copy.dart';
import '../models/activity.dart';
import '../storage/semester_store.dart';
import 'courses/assessment_details.dart';
import 'courses/assignment_details.dart';
import 'courses/project_details.dart';

Future<void> openActivity(
  BuildContext context,
  SemesterStore store,
  SemesterCopy copy,
  Activity item,
  Future<void> Function(String) onOpenEvent,
) async {
  final Widget? detail = switch (item.type) {
    ActivityType.assignment => AssignmentDetails(
      store: store,
      assignmentId: item.id,
      copy: AssignmentCopy(copy.persian),
    ),
    ActivityType.phase => ProjectPhaseDetails(
      store: store,
      projectId: item.projectId!,
      phaseId: item.id,
      copy: ProjectCopy(copy.persian),
    ),
    ActivityType.assessment || ActivityType.quiz => AssessmentDetails(
      store: store,
      assessmentId: item.id,
      copy: AssessmentCopy(copy.persian),
    ),
    ActivityType.event => null,
  };
  if (detail == null) {
    await onOpenEvent(item.id);
  } else {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => detail));
  }
}
