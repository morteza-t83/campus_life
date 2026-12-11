import 'package:campus_life/models/assessment.dart';
import 'package:campus_life/models/assignment.dart';
import 'package:campus_life/models/event.dart';
import 'package:campus_life/models/project.dart';
import 'package:campus_life/models/timetable_session.dart';
import 'package:campus_life/storage/semester_store.dart';

final sampleDay = DateTime(2026, 12, 12, 8);

Future<void> populateDemoSemester(SemesterStore store) async {
  if (store.semesters.isNotEmpty || store.events.isNotEmpty) {
    throw StateError('The demo requires empty storage.');
  }
  DateTime days(int offset) => sampleDay.add(Duration(days: offset));
  await store.createSemester(
    title: 'Fall term · نیم‌سال اول',
    startDate: days(-30),
    endDate: days(40),
  );
  final course = await store.saveCourse(
    title:
        'Data Structures and Algorithm Design · ساختمان داده و طراحی الگوریتم',
    code: 'CS204',
    instructor: 'Dr. Rahimi',
    credits: 3,
    colorHex: '#2563EB',
  );
  await store.saveTimetableSession(
    TimetableSession(
      id: 'demo-session',
      courseId: course.id,
      weekday: sampleDay.weekday,
      startMinute: 540,
      endMinute: 630,
      room: 'Engineering Lab 12',
      weekly: true,
    ),
  );
  await store.saveAssignment(
    Assignment(
      id: 'demo-assignment',
      courseId: course.id,
      title: 'Analyze search trees',
      createdAt: days(-5),
      deadline: days(1),
      description: 'Compare balanced and unbalanced trees on the same input.',
      questionCount: 2,
      items: [
        AssignmentItem(
          id: 'examples',
          title: 'Collect examples',
          checked: true,
        ),
        AssignmentItem(id: 'report', title: 'Write the comparison'),
      ],
      extensions: [
        DeadlineExtension(days(2), reason: 'Lab moved'),
        DeadlineExtension(days(3), reason: 'Additional measurements'),
      ],
    ),
  );
  await store.saveProject(
    Project(
      id: 'demo-project',
      courseId: course.id,
      title: 'Campus Route Planner',
      createdAt: days(-12),
      phases: [
        ProjectPhase(
          id: 'prototype',
          title: 'Build the prototype',
          deadline: days(2),
          tasks: [
            ProjectTask(id: 'map', title: 'Draw the map', isChecked: true),
            ProjectTask(id: 'path', title: 'Implement shortest paths'),
          ],
        ),
        ProjectPhase(
          id: 'design',
          title: 'Review requirements',
          deadline: days(-4),
          isCompleted: true,
          tasks: [
            ProjectTask(
              id: 'review',
              title: 'Review scenarios',
              isChecked: true,
            ),
          ],
        ),
      ],
    ),
  );
  for (final (index, type, title) in [
    (5, AssessmentType.quiz, 'Graph traversal quiz'),
    (7, AssessmentType.midterm, 'Data Structures midterm'),
    (12, AssessmentType.finalExam, 'Algorithm Design final'),
  ]) {
    await store.saveAssessment(
      Assessment(
        id: 'demo-exam-$index',
        courseId: course.id,
        title: title,
        type: type,
        scheduledAt: days(index),
        location: 'Hall B',
        preparation: index * 5,
      ),
    );
  }
  await store.saveEvent(
    Event(
      id: 'demo-event',
      title: 'نشست دانشجویی درباره طراحی و ساخت برنامه‌های دانشگاهی',
      dateTime: days(4),
    ),
  );
}
