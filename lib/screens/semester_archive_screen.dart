import 'package:flutter/material.dart';

import '../localization/course_copy.dart';
import '../models/semester.dart';
import '../localization/timetable_copy.dart';
import '../widgets/record_text.dart';
import 'courses/course_details.dart';
import '../localization/semester_copy.dart';
import '../storage/semester_store.dart';

class SemesterArchiveScreen extends StatelessWidget {
  const SemesterArchiveScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.semester,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final Semester semester;

  @override
  Widget build(BuildContext context) {
    final courses = store.coursesForSemester(semester.id);
    final courseById = {for (final course in courses) course.id: course};
    final sessions = store.timetableSessions.where(
      (session) => courseById.containsKey(session.courseId),
    );
    return Scaffold(
      appBar: AppBar(title: RecordText(semester.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(copy.range(semester), textDirection: TextDirection.ltr),
            if (courses.isEmpty) Text(copy.noCourses),
            for (final course in courses)
              Card(
                child: ListTile(
                  title: RecordText(course.title),
                  subtitle: RecordText(course.instructor),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CourseDetails(
                        store: store,
                        courseId: course.id,
                        copy: CourseCopy(copy.persian),
                      ),
                    ),
                  ),
                ),
              ),
            if (sessions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(copy.choose('برنامه هفتگی', 'Timetable')),
              for (final session in sessions)
                ListTile(
                  title: RecordText(courseById[session.courseId]!.title),
                  subtitle: Text(
                    '${timetableDay(copy, session.weekday)} · '
                    '${timetableClock(context, session.startMinute)} – '
                    '${timetableClock(context, session.endMinute)}',
                  ),
                  trailing: RecordText(session.room),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
