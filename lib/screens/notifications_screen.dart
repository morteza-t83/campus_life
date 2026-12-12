import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../models/activity.dart';
import '../models/reminder_timing.dart';
import '../widgets/activity_presentation.dart';
import '../reminders/reminder_scheduler.dart';
import '../storage/semester_store.dart';
import '../widgets/record_text.dart';
import '../widgets/surface_panel.dart';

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

  Widget _reminderCard(Activity source) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = _accent(source.type, colors);
    final icon = switch (source.type) {
      ActivityType.assignment => Icons.assignment_turned_in_outlined,
      ActivityType.assessment || ActivityType.quiz => Icons.star_outline,
      _ => source.type.icon,
    };
    return SurfacePanel(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: 12),
      color: dark ? const Color(0xff1f2937) : null,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await widget.onOpen(activityKey(source));
            if (mounted) setState(() {});
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 74),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stackTiming =
                      constraints.maxWidth < 285 ||
                      MediaQuery.textScalerOf(context).scale(14) > 18;
                  final timing = TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      foregroundColor: accent,
                      textStyle: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () => _edit(source),
                    child: Text(
                      _interval(reminderMinutes(store, source)),
                      textAlign: TextAlign.end,
                    ),
                  );
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: dark
                                ? const Color(0xff192231)
                                : const Color(0xfff5f7fa),
                            foregroundColor: accent,
                            child: Icon(icon, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RecordText(
                                  source.title,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${source.type.label(copy)} • ${copy.date(source.date.toLocal())}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!stackTiming) ...[
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 100),
                              child: timing,
                            ),
                          ],
                        ],
                      ),
                      if (stackTiming)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: timing,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ],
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
        toolbarHeight: MediaQuery.textScalerOf(context)
            .scale(72)
            .clamp(72, 150),
        leadingWidth: 62,
        leading: Center(
          child: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: dark
                  ? colors.outlineVariant
                  : const Color(0xffeff3f8),
              foregroundColor: colors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        titleSpacing: 0,
        title: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                copy.choose('یادآورها و اعلان‌ها', 'Reminders & alerts'),
                style: constraints.maxWidth < 225
                    ? theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      )
                    : null,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                copy.choose('اعلان‌های محلی', 'Local notifications'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: copy.choose(
              'زمان پیش‌فرض یادآوری',
              'Default reminder timing',
            ),
            icon: Icon(Icons.settings_outlined, color: colors.primary),
            onPressed: _edit,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                for (final source in sources) _reminderCard(source),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
