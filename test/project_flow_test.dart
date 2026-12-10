import 'dart:io';

import 'package:campus_life/localization/course_copy.dart';
import 'package:campus_life/localization/project_copy.dart';
import 'package:campus_life/models/assignment.dart';
import 'package:campus_life/models/project.dart';
import 'package:campus_life/screens/courses/course_details.dart';
import 'package:campus_life/screens/courses/course_list.dart';
import 'package:campus_life/screens/courses/project_details.dart';
import 'package:campus_life/storage/semester_store.dart';
import 'package:campus_life/theme/campus_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory directory;
  late File file;
  late SemesterStore store;
  late String courseId;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'campus-life-project-ui-',
    );
    file = File('${directory.path}/data.json');
    store = await SemesterStore.open(file);
    await store.createSemester(
      title: 'Autumn',
      startDate: DateTime.utc(2026, 9),
      endDate: DateTime.utc(2027, 1),
    );
    courseId = (await store.saveCourse(
      title: 'Data Structures',
      code: 'CE204',
      instructor: 'Dr Smith',
      credits: 3,
      colorHex: '#2563EB',
    )).id;
  });
  tearDown(() => directory.delete(recursive: true));

  Future<void> save(WidgetTester tester, String key) async {
    final button = find.byKey(ValueKey(key));
    await tester.ensureVisible(button);
    await tester.runAsync(() => tester.tap(button));
    await tester.pump();
    for (
      var attempt = 0;
      attempt < 200 && button.evaluate().isNotEmpty;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(button, findsNothing);
    await tester.pumpAndSettle();
  }

  Future<void> tapAndPersist(
    WidgetTester tester,
    Finder target,
    bool Function() persisted,
  ) async {
    await tester.runAsync(() async {
      await tester.tap(target);
      for (var attempt = 0; attempt < 200 && !persisted(); attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(persisted(), isTrue);
    await tester.pumpAndSettle();
  }

  testWidgets('Course Projects tab creates a Project and its ordered phases', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CourseDetails(
          store: store,
          courseId: courseId,
          copy: const CourseCopy(false),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('course-tab-2')));
    await tester.pumpAndSettle();
    expect(find.text('No Projects yet'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('add-project')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('project-title')),
      'Term project',
    );
    await tester.enterText(
      find.byKey(const ValueKey('project-description')),
      'Build an app',
    );
    await save(tester, 'save-project');
    expect(find.text('Build an app'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('add-phase')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('phase-title')),
      'Research',
    );
    await tester.enterText(
      find.byKey(const ValueKey('phase-description')),
      'Find sources',
    );
    await tester.enterText(
      find.byKey(const ValueKey('phase-deadline')),
      '2026/12/20',
    );
    await tester.tap(find.byKey(const ValueKey('add-phase-task')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('task-title-0')),
      'Read papers',
    );
    await save(tester, 'save-phase');
    expect(find.text('Research'), findsOneWidget);
    expect(find.textContaining('0 of 1 tasks'), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    store = (await tester.runAsync(() => SemesterStore.open(file)))!;
    expect(store.projectsForCourse(courseId).single.title, 'Term project');
    expect(
      store.projectsForCourse(courseId).single.phases.single.tasks.single.title,
      'Read papers',
    );
  });

  testWidgets('Course summaries retain Assignments and Projects after merge', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await store.saveAssignment(
        Assignment(
          id: 'assignment',
          courseId: courseId,
          title: 'Homework',
          description: '',
          createdAt: DateTime.utc(2026, 10),
          deadline: DateTime.utc(2026, 12, 20),
          questionCount: 1,
          items: [const AssignmentItem(id: 'item', title: 'Question')],
        ),
      );
      await store.saveProject(
        Project(
          id: 'project',
          courseId: courseId,
          title: 'Term project',
          createdAt: DateTime.utc(2026, 10),
          phases: const [],
        ),
      );
    });
    store = (await tester.runAsync(() => SemesterStore.open(file)))!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CourseList(
            store: store,
            copy: const CourseCopy(false),
            onChanged: () {},
            onCreateSemester: () {},
          ),
        ),
      ),
    );
    expect(
      find.textContaining('1 open of 1 Assignments · 1 Projects'),
      findsOneWidget,
    );
    await tester.tap(find.text('Data Structures'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('1 open of 1 Assignments · 1 Projects'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('course-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('Homework'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('course-tab-2')));
    await tester.pumpAndSettle();
    expect(find.text('Term project'), findsOneWidget);
  });

  testWidgets('last phase task offers confirmation; deferral keeps 100% open', (
    tester,
  ) async {
    await tester.runAsync(
      () => store.saveProject(
        Project(
          id: 'project',
          courseId: courseId,
          title: 'Term project',
          createdAt: DateTime.utc(2026, 10),
          phases: [
            ProjectPhase(
              id: 'phase',
              title: 'Research',
              deadline: DateTime.utc(2026, 12, 20),
              tasks: [ProjectTask(id: 'task', title: 'Read papers')],
            ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ProjectPhaseDetails(
          store: store,
          copy: const ProjectCopy(false),
          projectId: 'project',
          phaseId: 'phase',
        ),
      ),
    );
    await tapAndPersist(
      tester,
      find.byKey(const ValueKey('phase-task-0')),
      () => store.project('project').phases.single.progress == 1,
    );
    expect(
      find.text('All tasks are done. Mark this phase complete?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(store.project('project').phases.single.progress, 1);
    expect(store.project('project').phases.single.isCompleted, isFalse);
    expect(find.text('Complete Phase'), findsOneWidget);
    await tapAndPersist(
      tester,
      find.byKey(const ValueKey('toggle-phase-completion')),
      () => store.project('project').phases.single.isCompleted,
    );
    expect(store.project('project').phases.single.isCompleted, isTrue);
    await tapAndPersist(
      tester,
      find.byKey(const ValueKey('toggle-phase-completion')),
      () => !store.project('project').phases.single.isCompleted,
    );
    expect(store.project('project').phases.single.isCompleted, isFalse);
    expect(store.project('project').phases.single.progress, 1);
    await tapAndPersist(
      tester,
      find.byKey(const ValueKey('phase-task-0')),
      () => store.project('project').phases.single.progress == 0,
    );
    expect(store.project('project').phases.single.progress, 0);
    await tapAndPersist(
      tester,
      find.byKey(const ValueKey('phase-task-0')),
      () => store.project('project').phases.single.progress == 1,
    );
    await tapAndPersist(
      tester,
      find.text('Complete Phase').last,
      () => store.project('project').phases.single.isCompleted,
    );
    expect(store.project('project').phases.single.isCompleted, isTrue);
    store = (await tester.runAsync(() => SemesterStore.open(file)))!;
    expect(store.project('project').phases.single.progress, 1);
    expect(store.project('project').phases.single.isCompleted, isTrue);
  });

  testWidgets(
    'Project Phase details and form fit supported widths and locales',
    (tester) async {
      await tester.runAsync(
        () => store.saveProject(
          Project(
            id: 'project',
            courseId: courseId,
            title: 'Advanced academic project with a long title',
            createdAt: DateTime.utc(2026, 10),
            phases: [
              ProjectPhase(
                id: 'phase',
                title: 'Research and documentation for the final presentation',
                description:
                    'Read papers and write detailed notes for the team.',
                deadline: DateTime.utc(2026, 12, 20),
                tasks: [
                  ProjectTask(id: 'task', title: 'Read several long papers'),
                ],
              ),
            ],
          ),
        ),
      );
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      for (final width in [320.0, 360.0, 393.0, 412.0]) {
        for (final locale in ['fa', 'en']) {
          for (final brightness in [Brightness.light, Brightness.dark]) {
            tester.view.physicalSize = Size(width, 892);
            tester.view.devicePixelRatio = 1;
            final persian = locale == 'fa';
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pumpWidget(
              MaterialApp(
                locale: Locale(locale),
                supportedLocales: const [Locale('fa'), Locale('en')],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                theme: campusTheme(Locale(locale), brightness),
                home: ProjectPhaseDetails(
                  store: store,
                  copy: ProjectCopy(persian),
                  projectId: 'project',
                  phaseId: 'phase',
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(
              Directionality.of(
                tester.element(find.byKey(const ValueKey('edit-phase'))),
              ),
              persian ? TextDirection.rtl : TextDirection.ltr,
            );
            expect(
              find.textContaining(persian ? '۱۴۰۵/۰۹/۲۹' : '2026/12/20'),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
            await tester.tap(find.byKey(const ValueKey('edit-phase')));
            await tester.pumpAndSettle();
            tester.view.viewInsets = const FakeViewPadding(bottom: 300);
            await tester.enterText(
              find.byKey(const ValueKey('phase-description')),
              'Long description repeated several times for a narrow screen ' *
                  4,
            );
            await tester.ensureVisible(
              find.byKey(const ValueKey('save-phase')),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            tester.view.resetViewInsets();
          }
        }
      }
    },
  );
}
