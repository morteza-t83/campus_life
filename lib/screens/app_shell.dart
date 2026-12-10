import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../forms/semester_form.dart';
import '../storage/semester_store.dart';
import 'semester_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.store,
    required this.copy,
    required this.onPreferencesChanged,
  });
  final SemesterStore store;
  final SemesterCopy copy;
  final VoidCallback onPreferencesChanged;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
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
        builder: (context) => widget.store.activeSemester == null
            ? SemesterForm(store: widget.store, copy: copy)
            : SemesterScreen(store: widget.store, copy: copy),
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
      onPressed: () => setState(
        () => _destination = widget.store.activeSemester == null ? 0 : 2,
      ),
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
      decoration: InputDecoration(labelText: label),
      isExpanded: true,
      items: options.entries
          .map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          )
          .toList(),
      onChanged: _saving
          ? null
          : (value) {
              if (value != null) onChanged(value);
            },
    ),
  );

  List<Widget> _profile() => [
    _panel([
      Text(
        copy.choose('تنظیمات ظاهری', 'Appearance'),
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 20),
      _choice('Language / زبان', copy.persian ? 'fa' : 'en', {
        'fa': 'فارسی',
        'en': 'English',
      }, (value) => _preferences(locale: value)),
      _choice(
        copy.choose('پوسته', 'Theme'),
        widget.store.settings['theme'] as String? ?? 'system',
        {
          'light': copy.choose('روشن', 'Light'),
          'dark': copy.choose('تاریک', 'Dark'),
          'system': copy.choose('سیستم', 'System'),
        },
        (value) => _preferences(theme: value),
      ),
      _choice(
        copy.choose('شروع هفته', 'Week starts on'),
        widget.store.settings['weekStart'] as int? ?? DateTime.saturday,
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
        leading: const Icon(Icons.menu_book_outlined),
        title: Text(copy.heading),
        subtitle: Text(widget.store.activeSemester?.title ?? copy.emptyTitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: _semester,
      ),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final semester = widget.store.activeSemester;
    final children = switch (_destination) {
      0 => <Widget>[
        Text(
          copy.date(DateTime.now()),
          key: const ValueKey('current-date'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        _panel([
          Text(copy.current, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Text(
            semester?.title ?? copy.emptyTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(semester == null ? copy.emptyBody : copy.range(semester)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _semester,
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(semester == null ? copy.add : copy.heading),
          ),
        ]),
        if (semester != null) Text(copy.noCourses),
        if (semester != null)
          _empty(
            copy.choose('فعالیتی ثبت نشده', 'No activities yet'),
            copy.choose(
              'درس‌های این نیم‌سال و برنامه خود را از نوار پایین ببینید.',
              'Explore your Semester’s Courses and schedule using the tabs below.',
            ),
          ),
      ],
      1 => [
        _empty(
          copy.choose('برنامه شما خالی است', 'Your timetable is empty'),
          copy.choose(
            'جلسه‌های هفتگی درس‌های این نیم‌سال اینجا نمایش داده می‌شوند.',
            'Weekly Timetable Sessions for this Semester will appear here.',
          ),
        ),
      ],
      2 => [
        _panel([
          Text(
            copy.noCourses,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            copy.choose(
              'درس‌های نیم‌سال جاری اینجا نمایش داده می‌شوند.',
              'Courses for the current Semester will appear here.',
            ),
          ),
          TextButton(onPressed: _semester, child: Text(copy.heading)),
        ]),
      ],
      3 => [
        _empty(
          copy.choose('رویدادی ثبت نشده', 'No calendar activities yet'),
          copy.choose(
            'موعدهای تحصیلی و رویدادهای شما اینجا نمایش داده می‌شوند.',
            'Your academic deadlines and Events will appear here.',
          ),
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
        appBar: AppBar(title: Text(_labels[_destination])),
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
        bottomNavigationBar: NavigationBar(
          selectedIndex: _destination,
          onDestinationSelected: (index) =>
              setState(() => _destination = index),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: List.generate(
            5,
            (index) => NavigationDestination(
              icon: Icon(_icons[index]),
              label: _labels[index],
            ),
          ),
        ),
      ),
    );
  }
}
