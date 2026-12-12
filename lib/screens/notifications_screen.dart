import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../models/activity.dart';
import '../models/reminder_timing.dart';
import '../widgets/activity_presentation.dart';
import '../reminders/reminder_scheduler.dart';
import '../storage/semester_store.dart';
import '../widgets/record_text.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.status,
    required this.onPermission,
    required this.onOpen,
    required this.now,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final ValueNotifier<ReminderStatus?> status;
  final Future<void> Function() onPermission;
  final Future<void> Function(String) onOpen;
  final DateTime Function() now;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  SemesterCopy get copy => widget.copy;
  SemesterStore get store => widget.store;

  Color _accent(ActivityType type, ColorScheme colors) {
    final dark = colors.brightness == Brightness.dark;
    return switch (type) {
      ActivityType.assignment =>
        dark ? const Color(0xffffbf2f) : const Color(0xffa85300),
      ActivityType.phase =>
        dark ? const Color(0xff5eead4) : const Color(0xff0f766e),
      ActivityType.assessment || ActivityType.quiz =>
        dark ? const Color(0xffc4a4ff) : const Color(0xff7233cc),
      ActivityType.event => colors.primary,
    };
  }

  String _interval(int minutes) => switch (minutes) {
    reminderDefaultOption => copy.choose('پیش‌فرض', 'Use default'),
    reminderOff => copy.choose('خاموش', 'Off'),
    0 => copy.choose('در زمان فعالیت', 'At activity time'),
    1440 => copy.choose('۱ روز قبل', '1 day before'),
    _ =>
      '${copy.number(minutes)} ${copy.choose('دقیقه قبل', 'minutes before')}',
  };

  Future<void> _edit([Activity? source]) async {
    final current = source == null
        ? reminderDefault(store)
        : reminderOverride(store, source) ?? reminderDefaultOption;
    final value = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 450),
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                source == null
                    ? copy.choose(
                        'زمان پیش‌فرض یادآوری',
                        'Default reminder timing',
                      )
                    : source.title,
              ),
            ),
            for (final option in {
              if (source != null) reminderDefaultOption,
              ...reminderIntervals,
              current,
            })
              ListTile(
                title: Text(_interval(option)),
                trailing: option == current ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, option),
              ),
          ],
        ),
      ),
    );
    if (value == null || !mounted) return;
    try {
      await store.updateReminderTiming(
        value == reminderDefaultOption ? null : value,
        sourceKey: source == null ? null : activityKey(source),
      );
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(copy.saveError)));
      }
    }
  }

  Widget _status(ReminderStatus? status) {
    final text = switch (status) {
      ReminderStatus.denied => copy.choose(
        'اعلان‌ها در تنظیمات دستگاه غیرفعال هستند.',
        'Notifications are blocked in device settings.',
      ),
      ReminderStatus.unavailable => copy.choose(
        'یادآوری در این دستگاه در دسترس نیست.',
        'Device reminders are unavailable.',
      ),
      ReminderStatus.failed => copy.choose(
        'زمان‌بندی یادآوری‌ها انجام نشد.',
        'Could not schedule reminders.',
      ),
      ReminderStatus.approximate => copy.choose(
        'ممکن است اندروید یادآوری‌ها را با تأخیر نشان دهد.',
        'Android may deliver reminders late.',
      ),
      _ => null,
    };
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text),
          if (status != ReminderStatus.unavailable)
            TextButton(
              onPressed: widget.onPermission,
              child: Text(
                status == ReminderStatus.failed
                    ? copy.retry
                    : copy.choose('تنظیمات دستگاه', 'Device settings'),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final sources =
        reminderSources(store)
            .where(
              (source) =>
                  !source.completed && source.date.isAfter(widget.now()),
            )
            .toList()
          ..sort((first, second) => first.date.compareTo(second.date));
    return Scaffold(
      appBar: AppBar(
        leading: Center(
          child: IconButton.filledTonal(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
            icon: const BackButtonIcon(),
            style: IconButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              copy.choose('یادآورها و اعلان‌ها', 'Reminders and notifications'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              copy.choose('اعلان‌های محلی', 'Local notifications'),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: copy.choose(
              'زمان پیش‌فرض یادآوری',
              'Default reminder timing',
            ),
            icon: const Icon(Icons.settings_outlined),
            onPressed: _edit,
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
                ValueListenableBuilder(
                  valueListenable: widget.status,
                  builder: (context, status, _) => _status(status),
                ),
                if (sources.isEmpty)
                  Text(
                    copy.choose(
                      'فعالیت آینده‌ای وجود ندارد.',
                      'No upcoming activities.',
                    ),
                  ),
                for (final source in sources)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      margin: EdgeInsets.zero,
                      color: dark ? const Color(0xff1f2937) : colors.surface,
                      surfaceTintColor: Colors.transparent,
                      shadowColor: const Color(0x260f172a),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: dark
                              ? const Color(0xff192231)
                              : const Color(0xfff5f7fa),
                          foregroundColor: _accent(source.type, colors),
                          child: Icon(source.type.icon),
                        ),
                        title: RecordText(source.title, maxLines: 2),
                        subtitle: Text(
                          '${source.type.label(copy)} • ${copy.date(source.date.toLocal())}',
                        ),
                        onTap: () async {
                          await widget.onOpen(activityKey(source));
                          if (mounted) setState(() {});
                        },
                        trailing: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 104),
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              foregroundColor: _accent(source.type, colors),
                            ),
                            onPressed: () => _edit(source),
                            child: Text(
                              _interval(reminderMinutes(store, source)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
