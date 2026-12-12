import 'package:flutter/material.dart';

import '../../widgets/route_header.dart';
import '../../widgets/surface_panel.dart';

import '../../forms/assessment_form.dart';
import '../../localization/assessment_copy.dart';
import '../../storage/semester_store.dart';
import '../../widgets/record_text.dart';

class AssessmentDetails extends StatefulWidget {
  const AssessmentDetails({
    super.key,
    required this.store,
    required this.assessmentId,
    required this.copy,
  });
  final SemesterStore store;
  final String assessmentId;
  final AssessmentCopy copy;

  @override
  State<AssessmentDetails> createState() => _AssessmentDetailsState();
}

class _AssessmentDetailsState extends State<AssessmentDetails> {
  @override
  Widget build(BuildContext context) {
    final assessment = widget.store.assessment(widget.assessmentId);
    final copy = widget.copy;
    return Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context),
        title: RecordText(assessment.title),
        actions: [
          if (widget.store.canEditCourse(assessment.courseId))
            IconButton(
              key: const ValueKey('edit-assessment'),
              tooltip: copy.editAssessment,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => AssessmentForm(
                      store: widget.store,
                      courseId: assessment.courseId,
                      copy: copy,
                      assessment: assessment,
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SurfacePanel(
                  children: [
                    Text(
                      copy.typeName(assessment.type),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${copy.date(assessment.scheduledAt)}  ${copy.clock(assessment.scheduledAt)}',
                    ),
                    RecordText(assessment.location),
                    if (assessment.seat.isNotEmpty)
                      _detail(copy.seat, assessment.seat),
                    _detail(
                      copy.preparation,
                      '${copy.number(assessment.preparation)}%',
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: assessment.preparation / 100,
                    ),
                    if (assessment.topics.isNotEmpty)
                      _detail(copy.topics, assessment.topics),
                    if (assessment.notes.isNotEmpty)
                      _detail(copy.notes, assessment.notes),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        RecordText(value),
      ],
    ),
  );
}
