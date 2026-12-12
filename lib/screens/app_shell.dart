import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../forms/semester_form.dart';
import '../forms/profile_form.dart';
import '../forms/pin_form.dart';
import '../media/poster_picker.dart';
import '../models/activity.dart';
import '../reminders/reminder_scheduler.dart';
import '../storage/activity_sources.dart';
import '../storage/semester_store.dart';
import '../app/pin_lock.dart';
import 'activity_route.dart';
import 'data_management_screen.dart';
import 'notifications_screen.dart';
import 'semester_screen.dart';
import '../forms/event_form.dart';
import '../localization/event_copy.dart';
import 'event_screen.dart';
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

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  StreamSubscription<void>? _storeChanges;
  StreamSubscription<String>? _notificationSelections;
  String? _pendingReminder;
  final _reminderStatus = ValueNotifier<ReminderStatus?>(null);
  bool _reconciling = false;
  bool _reconcileAgain = false;

  @override
  void initState() {
    super.initState();
    final scheduler = widget.reminderScheduler;
    if (scheduler == null) {
      _reminderStatus.value = ReminderStatus.unavailable;
      return;
    }
    WidgetsBinding.instance.addObserver(this);
    widget.pinLock?.addListener(_openPendingReminder);
    _storeChanges = widget.store.changes.listen((_) => _reconcile());
    _notificationSelections = scheduler.selections.listen(
      (key) {
        _pendingReminder = key;
        _openPendingReminder();
      },
      onError: (Object error) {
        if (mounted) _reminderStatus.value = ReminderStatus.unavailable;
      },
    );
    unawaited(_reconcile());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_reconcile());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.pinLock?.removeListener(_openPendingReminder);
    _storeChanges?.cancel();
    _notificationSelections?.cancel();
    _reminderStatus.dispose();
    super.dispose();
  }

  Future<void> _reconcile() async {
    final scheduler = widget.reminderScheduler;
    if (scheduler == null) return;
    if (_reconciling) {
      _reconcileAgain = true;
      return;
    }
    _reconciling = true;
    do {
      _reconcileAgain = false;
      final status = await reconcileReminders(widget.store, scheduler);
      if (mounted) _reminderStatus.value = status;
    } while (mounted && _reconcileAgain);
    _reconciling = false;
  }

  Future<void> _requestReminderPermission() async {
    try {
      if (_reminderStatus.value != ReminderStatus.failed) {
        await widget.reminderScheduler?.requestPermission();
      }
      if (mounted) await _reconcile();
    } catch (_) {
      if (mounted) _reminderStatus.value = ReminderStatus.failed;
    }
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
          status: _reminderStatus,
          onPermission: _requestReminderPermission,
          onOpen: _openReminder,
          now: widget.now,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  int _destination = 0;
  bool _saving = false;
  String? _error;
  SemesterCopy get copy => widget.copy;
  static const _icons = [
    Icons.home_outlined,
    Icons.calendar_today_outlined,
    Icons.menu_book_outlined,
    Icons.calendar_month_outlined,
    Icons.person_outline,
  ];

  List<String> get _labels => [
    copy.choose('خانه', 'Home'),
    copy.choose('برنامه', 'Timetable'),
    copy.choose('درس‌ها', 'Courses'),
    copy.choose('تقویم', 'Calendar'),
    copy.choose('پروفایل', 'Profile'),
  ];

  Future<void> _preferences({
    String? locale,
    String? theme,
    int? weekStart,
  }) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.store.updatePreferences(
        locale: locale,
        theme: theme,
        weekStart: weekStart,
      );
      if (mounted) widget.onPreferencesChanged();
    } catch (_) {
      if (mounted) setState(() => _error = copy.saveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
          builder: (_) => EventScreen(
            store: widget.store,
            copy: eventCopy,
            picker: picker,
            eventId: id!,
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

  Widget _panel(List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  Widget _empty(String title, String body) => _panel([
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
  ]);

  Widget _choice<T>(
    String label,
    T value,
    Map<T, String> options,
    ValueChanged<T> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: DropdownButtonFormField<T>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(labelText: label),
      isExpanded: true,
      items: options.entries
          .map(
            (entry) => DropdownMenuItem(
              value: entry.key,
              child: Text(
                entry.value,
                style: entry.key == 'en'
                    ? const TextStyle(fontFamily: 'Inter')
                    : null,
              ),
            ),
          )
          .toList(),
      onChanged: _saving
          ? null
          : (value) {
              if (value != null) onChanged(value);
            },
    ),
  );

  Widget _profileAvatar() => CircleAvatar(
    key: const ValueKey('profile-avatar'),
    radius: 28,
    child: widget.store.profile.image == null
        ? const Icon(Icons.person_outline)
        : ClipOval(
            child: Image.memory(
              widget.store.profile.image!,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) =>
                  const Icon(Icons.person_outline),
            ),
          ),
  );

  List<Widget> _profile() => [
    _panel([
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: copy.persian ? null : _profileAvatar(),
        trailing: copy.persian ? _profileAvatar() : null,
        title: Text(
          widget.store.profile.name.isEmpty
              ? copy.choose('پروفایل دانشجو', 'Student Profile')
              : widget.store.profile.name,
        ),
        subtitle: Text(
          [
            widget.store.profile.fieldOfStudy,
            widget.store.profile.faculty,
            widget.store.profile.studentNumber,
          ].where((value) => value.isNotEmpty).join('\n'),
        ),
      ),
      TextButton.icon(
        key: const ValueKey('edit-profile'),
        onPressed: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (context) => ProfileForm(
                store: widget.store,
                copy: copy,
                picker: widget.profilePicker ?? DevicePosterPicker(),
              ),
            ),
          );
          if (mounted) setState(() {});
        },
        icon: const Icon(Icons.edit_outlined),
        label: Text(copy.choose('ویرایش پروفایل', 'Edit Profile')),
      ),
    ]),
    _panel([
      Text(
        copy.choose('تنظیمات ظاهری', 'Appearance'),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 20),
      _choice(copy.choose('زبان', 'Language'), copy.persian ? 'fa' : 'en', {
        'fa': 'فارسی',
        'en': 'English',
      }, (value) => _preferences(locale: value)),
      Text(
        copy.choose('پوسته', 'Theme'),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            for (final entry in {
              'light': copy.lightTheme,
              'dark': copy.darkTheme,
              'system': copy.systemTheme,
            }.entries)
              Expanded(
                child: TextButton(
                  key: ValueKey('theme-${entry.key}'),
                  onPressed: _saving
                      ? null
                      : () => _preferences(theme: entry.key),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    backgroundColor:
                        (widget.store.settings['theme'] ?? 'system') ==
                            entry.key
                        ? Theme.of(context).colorScheme.surface
                        : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: Theme.of(context).textTheme.bodyMedium,
                  ),
                  child: Text(entry.value),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _choice(
        copy.choose('شروع هفته', 'Week starts on'),
        widget.store.weekStart,
        {
          DateTime.saturday: copy.choose('شنبه', 'Saturday'),
          DateTime.sunday: copy.choose('یکشنبه', 'Sunday'),
          DateTime.monday: copy.choose('دوشنبه', 'Monday'),
          DateTime.tuesday: copy.choose('سه‌شنبه', 'Tuesday'),
          DateTime.wednesday: copy.choose('چهارشنبه', 'Wednesday'),
          DateTime.thursday: copy.choose('پنجشنبه', 'Thursday'),
          DateTime.friday: copy.choose('جمعه', 'Friday'),
        },
        (value) => _preferences(weekStart: value),
      ),
      if (_saving) const LinearProgressIndicator(),
      if (_error != null)
        Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
    ]),
    _panel([
      ListTile(
        contentPadding: EdgeInsets.zero,
        titleTextStyle: Theme.of(context).textTheme.bodyLarge,
        subtitleTextStyle: Theme.of(context).textTheme.bodyMedium,
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(copy.heading),
        subtitle: Text(widget.store.activeSemester?.title ?? copy.emptyTitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: _semester,
      ),
    ]),
    _panel([
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.storage_outlined),
        title: Text(copy.dataManagement),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (context) => DataManagementScreen(
              store: widget.store,
              copy: SemesterCopy(
                Localizations.localeOf(context).languageCode == 'fa',
              ),
              now: widget.now,
              onRestored: () {
                if (!mounted) return;
                setState(() {});
                widget.onPreferencesChanged();
              },
            ),
          ),
        ),
      ),
    ]),
    if (widget.pinLock case final lock?)
      _panel([
        ListTile(
          key: const ValueKey('app-lock-settings'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.lock_outline),
          title: Text(copy.choose('قفل برنامه', 'App Lock')),
          subtitle: Text(
            lock.enabled
                ? copy.choose('فعال · تغییر پین', 'On · Change PIN')
                : copy.choose('غیرفعال', 'Off'),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            await Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => PinForm(copy: copy, lock: lock),
              ),
            );
            if (mounted) setState(() {});
          },
        ),
      ]),
  ];

  @override
  Widget build(BuildContext context) {
    final semester = widget.store.activeSemester;
    final courseCopy = CourseCopy(copy.persian);
    final children = switch (_destination) {
      0 => <Widget>[
        Text(
          copy.date(widget.now()),
          key: const ValueKey('current-date'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (semester == null)
          _panel([
            Text(copy.current, style: Theme.of(context).textTheme.bodyMedium),
            Text(
              copy.emptyTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(copy.emptyBody),
            const SizedBox(height: 12),
            FilledButton(onPressed: _semester, child: Text(copy.add)),
          ])
        else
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
        Dashboard(
          store: widget.store,
          copy: copy,
          now: widget.now(),
          onEvent: _event,
          onTimetable: () => setState(() => _destination = 1),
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
      _ => _profile(),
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
                icon: const Icon(Icons.notifications_none),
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
          title: _destination == 2
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(courseCopy.courses),
                    Text(
                      courseCopy.summary(
                        widget.store.activeCourses.length,
                        semester?.totalCredits ?? 0,
                      ),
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
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: children,
              ),
            ),
          ),
        ),
        bottomNavigationBar: Material(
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
                children: List.generate(5, (index) {
                  final selected = _destination == index;
                  final colors = Theme.of(context).colorScheme;
                  final color = selected
                      ? colors.primary
                      : colors.onSurfaceVariant;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Semantics(
                        selected: selected,
                        button: true,
                        child: InkWell(
                          key: ValueKey('destination-$index'),
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => _destination = index),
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
                                Icon(_icons[index], color: color),
                                const SizedBox(height: 4),
                                Text(
                                  _labels[index],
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
        ),
      ),
    );
  }
}
