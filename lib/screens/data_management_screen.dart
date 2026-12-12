import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../storage/backup_export.dart';
import '../storage/semester_store.dart';
import '../theme/typography.dart';

class DataManagementScreen extends StatefulWidget {
  const DataManagementScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.now,
    this.save = saveDeviceBackup,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final DateTime Function() now;
  final BackupFileSaver save;

  @override
  State<DataManagementScreen> createState() => _DataManagementScreenState();
}

class _DataManagementScreenState extends State<DataManagementScreen> {
  late final _storageBytes = widget.store.storageBytes();
  bool _exporting = false;
  String? _feedback;

  Future<void> _export() async {
    setState(() {
      _exporting = true;
      _feedback = null;
    });
    final copy = widget.copy;
    final String feedback;
    try {
      final saved = await exportBackup(widget.store, widget.now(), widget.save);
      feedback = saved
          ? copy.choose('فایل پشتیبان ذخیره شد.', 'Backup saved.')
          : copy.choose('خروجی پشتیبان لغو شد.', 'Backup export canceled.');
    } catch (_) {
      if (mounted) {
        _finish(
          copy.choose(
            'ذخیره فایل پشتیبان ممکن نبود. دوباره تلاش کنید.',
            'Could not save the backup. Please try again.',
          ),
        );
      }
      return;
    }
    if (mounted) _finish(feedback);
  }

  void _finish(String feedback) {
    setState(() {
      _exporting = false;
      _feedback = feedback;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final copy = widget.copy;
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final teal = dark ? const Color(0xff99f6e4) : const Color(0xff0f766e);
    final courseCount = widget.store.courseCount;
    final assignmentCount = widget.store.assignments.length;
    Widget panel(Widget child, {Color? fill, Color? border}) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fill ?? colors.surface,
        border: Border.all(color: border ?? colors.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(copy.dataManagement),
            Text(
              copy.choose('ذخیره‌سازی آفلاین', 'Offline storage'),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            panel(
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(copy.choose('حریم خصوصی محلی', 'Local privacy')),
                        Text(
                          copy.choose(
                            'داده‌های برنامه روی دستگاه شما ذخیره می‌شوند.',
                            'App data is stored on your device.',
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(Icons.storage_outlined, color: teal),
                ],
              ),
              fill: dark ? const Color(0xff134e4a) : const Color(0xfff0fdfa),
              border: teal,
            ),
            const SizedBox(height: 14),
            panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(copy.choose('وضعیت حافظه', 'Storage status')),
                  FutureBuilder<int>(
                    future: _storageBytes,
                    builder: (context, snapshot) {
                      final bytes = snapshot.data;
                      if (bytes == null) return const SizedBox.shrink();
                      final size = copy.number(
                        (bytes / (1024 * 1024)).toStringAsFixed(2),
                      );
                      return Text(
                        copy.choose('$size مگابایت', '$size MiB'),
                        style: theme.textTheme.bodySmall,
                      );
                    },
                  ),
                  Text(
                    copy.choose(
                      '${copy.number(courseCount)} درس • ${copy.number(assignmentCount)} تمرین',
                      '$courseCount courses • $assignmentCount assignments',
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(copy.choose('خروجی پشتیبان', 'Backup export')),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _exporting ? null : _export,
                    icon: const Icon(Icons.download_outlined),
                    label: Text.rich(
                      CampusTypography.recordText(
                        copy.choose('دریافت فایل JSON', 'Save JSON file'),
                      ),
                    ),
                  ),
                  if (_exporting) const LinearProgressIndicator(),
                  if (_feedback case final feedback?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(liveRegion: true, child: Text(feedback)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
