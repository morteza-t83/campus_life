import 'package:flutter/material.dart';

import '../widgets/route_header.dart';

import 'package:flutter/services.dart';

import '../localization/semester_copy.dart';
import '../storage/backup_export.dart';
import '../storage/backup_import.dart';
import '../storage/semester_store.dart';
import '../theme/typography.dart';

class DataManagementScreen extends StatefulWidget {
  const DataManagementScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.now,
    this.save = saveDeviceBackup,
    this.pick = pickDeviceBackup,
    this.onRestored,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final DateTime Function() now;
  final BackupFileSaver save;
  final BackupFilePicker pick;
  final VoidCallback? onRestored;

  @override
  State<DataManagementScreen> createState() => _DataManagementScreenState();
}

class _DataManagementScreenState extends State<DataManagementScreen> {
  late var _storageBytes = widget.store.storageBytes();
  bool _exporting = false;
  bool _importing = false;
  bool _replacing = false;
  bool _restored = false;
  String? _feedback;
  String? _restoreFeedback;

  Future<void> _import() async {
    setState(() {
      _importing = true;
      _restoreFeedback = null;
      _restored = false;
    });
    final copy = widget.copy;
    String? feedback;
    try {
      final bytes = await widget.pick();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      if (bytes == null) {
        feedback = copy.choose('بازیابی لغو شد.', 'Restore canceled.');
        return;
      }
      final backup = await widget.store.validateBackup(bytes);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            copy.choose('داده‌ها جایگزین شوند؟', 'Replace app data?'),
          ),
          content: Text(
            copy.choose(
              'همه داده‌های فعلی برنامه با داده‌های فایل پشتیبان جایگزین می‌شوند.',
              'All current app data will be replaced with data from the backup.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(copy.choose('جایگزینی داده‌ها', 'Replace data')),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (confirmed != true) {
        feedback = copy.choose('بازیابی لغو شد.', 'Restore canceled.');
        return;
      }
      setState(() => _replacing = true);
      await widget.store.restoreBackup(backup);
      if (!mounted) return;
      _storageBytes = widget.store.storageBytes();
      _restored = true;
      widget.onRestored?.call();
    } on FormatException {
      feedback = copy.choose(
        'فایل پشتیبان نامعتبر یا پشتیبانی‌نشده است.',
        'The backup file is invalid or unsupported.',
      );
    } catch (error) {
      feedback = error is PlatformException && error.code == 'backup_too_large'
          ? copy.choose(
              'فایل پشتیبان برای بازیابی در این دستگاه بیش از حد بزرگ است.',
              'The backup is too large to restore on this device.',
            )
          : copy.choose(
              'بازیابی ممکن نبود. دوباره تلاش کنید.',
              'Could not restore the backup. Please try again.',
            );
    } finally {
      if (mounted) {
        setState(() {
          _importing = false;
          _replacing = false;
          _restoreFeedback = feedback;
        });
      }
    }
  }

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
    } catch (error) {
      if (mounted) {
        _finish(
          error is PlatformException && error.code == 'backup_too_large'
              ? copy.choose(
                  'فایل پشتیبان برای ذخیره در این دستگاه بیش از حد بزرگ است.',
                  'The backup is too large to save on this device.',
                )
              : copy.choose(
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
    final restoreFeedback = _restored
        ? copy.choose('داده‌ها بازیابی شدند.', 'Data restored.')
        : _restoreFeedback;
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

    final scaffold = Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context),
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
                    onPressed: _exporting || _importing ? null : _export,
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
            const SizedBox(height: 14),
            panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    copy.choose('بازیابی اطلاعات', 'Data restore'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _exporting || _importing ? null : _import,
                    iconAlignment: copy.persian
                        ? IconAlignment.end
                        : IconAlignment.start,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: dark
                          ? colors.surface
                          : theme.scaffoldBackgroundColor,
                      foregroundColor: colors.onSurface,
                      side: BorderSide(color: colors.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(Icons.book_outlined, color: colors.primary),
                    label: Text.rich(
                      CampusTypography.recordText(
                        copy.choose('انتخاب فایل JSON', 'Select JSON file'),
                      ),
                    ),
                  ),
                  if (_importing && ModalRoute.isCurrentOf(context) == true)
                    const LinearProgressIndicator(),
                  if (restoreFeedback case final feedback?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(liveRegion: true, child: Text(feedback)),
                    ),
                ],
              ),
              fill: dark ? const Color(0xff1f2937) : null,
            ),
          ],
        ),
      ),
    );
    return PopScope(canPop: !_replacing, child: scaffold);
  }
}
