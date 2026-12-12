import 'package:flutter/material.dart';

import '../localization/assessment_copy.dart';
import '../localization/assignment_copy.dart';
import '../localization/project_copy.dart';
import '../localization/semester_copy.dart';
import '../localization/event_copy.dart';
import '../media/poster_picker.dart';
import '../models/activity.dart';
import '../storage/semester_store.dart';
import 'courses/assessment_details.dart';
import 'courses/assignment_details.dart';
import 'courses/project_phase_details.dart';
import 'event_screen.dart';

Future<void> openActivity(
  BuildContext context,
  SemesterStore store,
  SemesterCopy copy,
  Activity item,
  Future<void> Function(String) onOpenEvent,
) async {
  if (item.type == ActivityType.event) {
    await onOpenEvent(item.id);
    return;
  }
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => activityDetails(
        store: store,
        copy: copy,
        type: item.type,
        id: item.id,
        projectId: item.projectId,
      ),
    ),
  );
}

Widget activityDetails({
  required SemesterStore store,
  required SemesterCopy copy,
  required ActivityType type,
  required String id,
  String? projectId,
  PosterPicker? eventPicker,
}) => switch (type) {
  ActivityType.assignment => AssignmentDetails(
    store: store,
    assignmentId: id,
    copy: AssignmentCopy(copy.persian),
  ),
  ActivityType.phase => ProjectPhaseDetails(
    store: store,
    projectId: projectId!,
    phaseId: id,
    copy: ProjectCopy(copy.persian),
  ),
  ActivityType.assessment || ActivityType.quiz => AssessmentDetails(
    store: store,
    assessmentId: id,
    copy: AssessmentCopy(copy.persian),
  ),
  ActivityType.event => EventScreen(
    store: store,
    copy: EventCopy(copy.persian),
    picker: eventPicker ?? DevicePosterPicker(),
    eventId: id,
  ),
};
