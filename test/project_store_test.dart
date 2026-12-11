import 'dart:io';

import 'package:campus_life/models/project.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  late SemesterStore store;
  late String courseId;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('campus-life-project-');
    file = File('${directory.path}/data.json');
    store = await SemesterStore.open(file);
    await store.createSemester(
      title: 'Autumn',
      startDate: DateTime.utc(2026, 9),
      endDate: DateTime.utc(2027, 1),
    );
    final course = await store.saveCourse(
      title: 'Data Structures',
      code: 'CE204',
      instructor: 'Dr Smith',
      credits: 3,
      colorHex: '#2563EB',
    );
    courseId = course.id;
  });
  tearDown(() => directory.delete(recursive: true));

  test(
    'ordered phases, task progress and explicit completion survive reload',
    () async {
      final first = ProjectPhase(
        id: 'phase-1',
        title: 'Research',
        description: 'Read papers',
        deadline: DateTime.utc(2026, 11, 20, 20, 29),
        tasks: [
          ProjectTask(id: 'task-1', title: 'Find sources', isChecked: true),
          ProjectTask(id: 'task-2', title: 'Summarize', isChecked: true),
        ],
      );
      final second = ProjectPhase(
        id: 'phase-2',
        title: 'Prototype',
        deadline: DateTime.utc(2026, 12, 1),
        tasks: [ProjectTask(id: 'task-3', title: 'Build')],
      );
      final project = Project(
        id: 'project-1',
        courseId: courseId,
        title: 'Term project',
        phases: [first, second],
        createdAt: DateTime.utc(2026, 10, 1),
      );
      await store.saveProject(project);
      expect(store.project(project.id).progress, 2 / 3);
      expect(store.project(project.id).phases.first.progress, 1);
      expect(store.project(project.id).phases.first.isCompleted, isFalse);

      await store.saveProject(project.copyWith(phases: [second, first]));
      store = await SemesterStore.open(file);
      expect(store.projectsForCourse(courseId).single.phases.map((p) => p.id), [
        'phase-2',
        'phase-1',
      ]);
      expect(store.project(project.id).phases.last.description, 'Read papers');
      expect(store.project(project.id).phases.last.isCompleted, isFalse);
      final reopened = store.project(project.id);
      await store.saveProject(
        reopened.copyWith(
          phases: [
            reopened.phases.first,
            reopened.phases.last.copyWith(isCompleted: true),
          ],
        ),
      );
      store = await SemesterStore.open(file);
      expect(store.project(project.id).phases.last.isCompleted, isTrue);
      expect(store.project(project.id).checkedCount, 2);
    },
  );

  test('Project ownership cannot move to another Course', () async {
    final other = await store.saveCourse(
      title: 'Algorithms',
      code: 'CE205',
      instructor: 'Dr Lee',
      credits: 3,
      colorHex: '#2563EB',
    );
    final project = Project(
      id: 'project-1',
      courseId: courseId,
      title: 'Term project',
      phases: const [],
      createdAt: DateTime.utc(2026, 10, 1),
    );
    await store.saveProject(project);
    await expectLater(
      store.saveProject(
        Project(
          id: project.id,
          courseId: other.id,
          title: project.title,
          phases: const [],
          createdAt: project.createdAt,
        ),
      ),
      throwsStateError,
    );
    store = await SemesterStore.open(file);
    expect(store.projectsForCourse(courseId).single.id, project.id);
    expect(store.projectsForCourse(other.id), isEmpty);
  });
}
