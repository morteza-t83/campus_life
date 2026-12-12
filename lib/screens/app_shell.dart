import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../forms/semester_form.dart';
import '../media/poster_picker.dart';
import '../models/activity.dart';
import '../reminders/reminder_coordinator.dart';
import '../reminders/reminder_scheduler.dart';
import '../storage/semester_store.dart';
import '../app/pin_lock.dart';
import '../widgets/surface_panel.dart';
import '../widgets/destination_icon.dart';
import '../widgets/record_text.dart';
import 'activity_route.dart';
import 'profile/profile_settings.dart';
import 'notifications_screen.dart';
import 'semester_screen.dart';
import '../forms/event_form.dart';
import '../localization/event_copy.dart';
import 'courses/course_list.dart';
import '../localization/course_copy.dart';
import 'timetable_screen.dart';
import 'calendar_screen.dart';
import 'dashboard.dart';
import 'global_search_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.store,
    required this.copy,
    required this.onPreferencesChanged,
    this.profilePicker,
    this.posterPicker,
    this.reminderScheduler,
    this.pinLock,
    this.now = DateTime.now,
  });
  final PosterPicker? posterPicker;
  final ReminderScheduler? reminderScheduler;
  final PinLock? pinLock;
  final DateTime Function() now;
  final SemesterStore store;
  final SemesterCopy copy;
  final VoidCallback onPreferencesChanged;
  final PosterPicker? profilePicker;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late final ReminderCoordinator _reminders;
  String? _pendingReminder;

  @override
  void initState() {
    super.initState();
    if (widget.reminderScheduler != null) {
      widget.pinLock?.addListener(_openPendingReminder);
    }
    _reminders = ReminderCoordinator(
      store: widget.store,
      scheduler: widget.reminderScheduler,
      onSelection: (key) {
        _pendingReminder = key;
        _openPendingReminder();
      },
    );
  }

  @override
  void dispose() {
    if (widget.reminderScheduler != null) {
      widget.pinLock?.removeListener(_openPendingReminder);
    }
    _reminders.dispose();
    super.dispose();
  }

  Future<void> _openReminder(String key) async {
    final store = widget.store;
    final courseIds = {
      for (final semester in store.semesters)
        for (final course in store.coursesForSemester(semester.id)) course.id,
    };
    final source = activitySources(
      store,
      courseIds,
    ).where((source) => activityKey(source) == key).firstOrNull;
    if (source == null) return;
    await openActivity(context, widget.store, copy, source, _event);
    if (mounted) setState(() {});
  }

  void _openPendingReminder() {
    if (_pendingReminder == null || widget.pinLock?.canOpenContent == false) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.pinLock?.canOpenContent == false) return;
      final key = _pendingReminder;
      _pendingReminder = null;
      if (key != null) unawaited(_openReminder(key));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _notifications() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(
          store: widget.store,
          copy: copy,
          status: _reminders.status,
          onPermission: _reminders.requestPermission,
          onOpen: _openReminder,
          now: widget.now,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  int _destination = 0;
  SemesterCopy get copy => widget.copy;
  static const _icons = [
    Icons.home_outlined,
    Icons.calendar_today_outlined,
    Icons.book_outlined,
    Icons.calendar_today_outlined,
    Icons.person_outline,
  ];

  List<String> get _labels => [
    copy.choose('خانه', 'Home'),
    copy.choose('برنامه', 'Timetable'),
    copy.choose('درس‌ها', 'Courses'),
    copy.choose('تقویم', 'Calendar'),
    copy.choose('پروفایل', 'Profile'),
  ];

  void _preferencesChanged() {
    if (!mounted) return;
    setState(() {});
    widget.onPreferencesChanged();
  }

  Future<void> _semester() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => widget.store.semesters.isEmpty
            ? SemesterForm(store: widget.store, copy: copy)
            : SemesterScreen(store: widget.store, copy: copy),
      ),
    );
    if (mounted) setState(() {});
  }

  PosterPicker get picker => widget.posterPicker ?? DevicePosterPicker();
  EventCopy get eventCopy => EventCopy(copy.persian);
  Future<void> _event([String? id]) async {
    id ??= await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) =>
            EventForm(store: widget.store, copy: eventCopy, picker: picker),
      ),
    );
    if (!mounted) return;
    if (id != null) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => activityDetails(
            store: widget.store,
            copy: copy,
            type: ActivityType.event,
            eventPicker: picker,
            id: id!,
          ),
        ),
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _search() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            GlobalSearchScreen(store: widget.store, copy: copy, picker: picker),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _empty(String title, String body) => SurfacePanel(
    children: [
      Icon(
        _icons[_destination],
        size: 40,
        color: Theme.of(context).colorScheme.primary,
      ),
      const SizedBox(height: 16),
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      Text(body),
      const SizedBox(height: 12),
      TextButton(
        onPressed: widget.store.activeSemester == null
            ? _semester
            : () => setState(() => _destination = 2),
        child: Text(
          widget.store.activeSemester == null
              ? copy.add
              : copy.choose('مشاهده درس‌ها', 'View Courses'),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final semester = widget.store.activeSemester;
    final courseCopy = CourseCopy(copy.persian);
    final showingProfile = _destination == 4;
    final showingHome = _destination == 0;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final profileName = widget.store.profile.name.trim();
    final List<Widget> children = switch (_destination) {
      0 => <Widget>[
        if (semester == null)
          SurfacePanel(
            children: [
              Text(copy.current, style: Theme.of(context).textTheme.bodyMedium),
              Text(
                copy.emptyTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(copy.emptyBody),
              const SizedBox(height: 12),
              FilledButton(onPressed: _semester, child: Text(copy.add)),
            ],
          ),
        Dashboard(
          store: widget.store,
          copy: copy,
          now: widget.now(),
          onEvent: _event,
          onTimetable: () => setState(() => _destination = 1),
        ),
        if (semester != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(semester.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(copy.current), Text(copy.range(semester))],
            ),
            trailing: TextButton(
              onPressed: _semester,
              child: Text(copy.heading),
            ),
          ),
      ],
      1 => [
        if (semester == null)
          _empty(
            copy.choose('برنامه شما خالی است', 'Your timetable is empty'),
            copy.emptyBody,
          )
        else
          TimetableScreen(
            store: widget.store,
            copy: copy,
            now: widget.now,
            onOpenCourses: () => setState(() => _destination = 2),
          ),
      ],
      2 => [
        CourseList(
          store: widget.store,
          copy: courseCopy,
          onChanged: () {
            if (mounted) setState(() {});
          },
          onCreateSemester: _semester,
        ),
      ],
      3 => [
        CalendarScreen(
          store: widget.store,
          copy: copy,
          onOpenEvent: _event,
          onAddEvent: _event,
          onCreateSemester: _semester,
          now: widget.now,
        ),
      ],
      _ => const [],
    };
    return PopScope(
      canPop: _destination == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) setState(() => _destination = 0);
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (_destination == 0 || _destination == 4)
              IconButton(
                tooltip: copy.choose('اعلان‌ها', 'Notifications'),
                onPressed: _notifications,
                style: IconButton.styleFrom(
                  backgroundColor: theme.scaffoldBackgroundColor,
                  foregroundColor: colors.primary,
                ),
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            if (_destination == 2)
              IconButton(
                key: const ValueKey('open-global-search'),
                tooltip: copy.choose('جستجوی سراسری', 'Global Search'),
                onPressed: _search,
                icon: const Icon(Icons.search),
              ),
          ],
          centerTitle: _destination == 2 ? false : null,
          toolbarHeight: _destination == 2 ? 72 : null,
          title: showingHome || showingProfile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RecordText(
                      showingProfile
                          ? copy.choose('پروفایل دانشجویی', 'Student account')
                          : profileName.isEmpty
                          ? copy.choose('سلام', 'Welcome')
                          : copy.choose(
                              'سلام، $profileName',
                              'Welcome, $profileName',
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    RecordText(
                      showingProfile
                          ? copy.choose(
                              'حساب کاربری و تنظیمات',
                              'Account and settings',
                            )
                          : [
                              copy.date(widget.now()),
                              if (semester != null) semester.title,
                            ].join(' • '),
                      key: showingHome ? const ValueKey('current-date') : null,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )
              : _destination == 2 || _destination == 1
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _destination == 2
                          ? courseCopy.courses
                          : _labels[_destination],
                    ),
                    Text(
                      _destination == 2
                          ? courseCopy.summary(
                              widget.store.activeCourses.length,
                              semester?.totalCredits ?? 0,
                            )
                          : semester?.title ??
                                copy.choose('برنامه هفتگی', 'Weekly schedule'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                )
              : Text(
                  _destination == 3
                      ? copy.choose('تقویم دانشگاهی', 'Academic Calendar')
                      : _labels[_destination],
                ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: IndexedStack(
                index: showingProfile ? 1 : 0,
                children: [
                  ListView(
                    primary: showingProfile ? false : null,
                    padding: const EdgeInsets.all(16),
                    children: children,
                  ),
                  ProfileSettings(
                    active: showingProfile,
                    store: widget.store,
                    copy: copy,
                    onPreferencesChanged: _preferencesChanged,
                    onOpenSemester: _semester,
                    now: widget.now,
                    profilePicker: widget.profilePicker,
                    pinLock: widget.pinLock,
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: _DestinationBar(
          selectedIndex: _destination,
          labels: _labels,
          onSelected: (index) => setState(() => _destination = index),
        ),
      ),
    );
  }
}

class _DestinationBar extends StatelessWidget {
  const _DestinationBar({
    required this.selectedIndex,
    required this.labels,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<String> labels;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: List.generate(labels.length, (index) {
            final selected = selectedIndex == index;
            final colors = Theme.of(context).colorScheme;
            final color = selected ? colors.primary : colors.onSurfaceVariant;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Semantics(
                  selected: selected,
                  button: true,
                  child: InkWell(
                    key: ValueKey('destination-$index'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelected(index),
                    child: Ink(
                      height: 58,
                      decoration: BoxDecoration(
                        color: selected
                            ? colors.primaryContainer
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          DestinationIcon(
                            index: index,
                            color: color,
                            selected: selected,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            labels[index],
                            maxLines: 1,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: color),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    ),
  );
}
