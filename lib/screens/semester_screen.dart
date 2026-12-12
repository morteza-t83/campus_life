import 'package:flutter/material.dart';

import '../widgets/route_header.dart';

import '../forms/semester_form.dart';
import '../models/semester.dart';
import '../widgets/record_text.dart';
import 'semester_archive_screen.dart';
import '../localization/semester_copy.dart';
import '../storage/semester_store.dart';

class SemesterScreen extends StatefulWidget {
  const SemesterScreen({super.key, required this.store, required this.copy});
  final SemesterStore store;
  final SemesterCopy copy;

  @override
  State<SemesterScreen> createState() => _SemesterScreenState();
}

class _SemesterScreenState extends State<SemesterScreen> {
  Future<void> _create([String? archiveSemesterId]) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => SemesterForm(
          store: widget.store,
          copy: widget.copy,
          archiveSemesterId: archiveSemesterId,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _confirmEnd(Semester semester) async {
    final copy = widget.copy;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;
        final actionShape = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        );
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          constraints: const BoxConstraints(minWidth: 364, maxWidth: 364),
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.outlineVariant),
          ),
          icon: Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.errorContainer,
                border: Border.all(color: colors.error.withValues(alpha: 0.3)),
              ),
              child: Icon(Icons.warning_amber_rounded, color: colors.error),
            ),
          ),
          title: Text(
            copy.choose('اتمام نیم‌سال جاری؟', 'End the current Semester?'),
          ),
          content: Text(
            copy.choose(
              'درس‌ها و فعالیت‌ها بایگانی می‌شوند و نیم‌سال جدید خالی خواهد بود.',
              'Courses and activities will be archived, and the new Semester will start empty.',
            ),
            textAlign: TextAlign.center,
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
          actions: [
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.error,
                      foregroundColor: colors.onError,
                      shape: actionShape,
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(
                      copy.choose('آرشیو و شروع', 'Archive and start'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: actionShape,
                      side: BorderSide(color: colors.outlineVariant),
                      foregroundColor: colors.onSurface,
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(copy.choose('انصراف', 'Cancel')),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) await _create(semester.id);
  }

  void _openArchive(Semester semester) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SemesterArchiveScreen(
          semester: semester,
          store: widget.store,
          copy: widget.copy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final semester = widget.store.activeSemester;
    final history = widget.store.semesters
        .where((term) => term.isArchived)
        .toList()
        .reversed;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(copy.heading),
            Text(
              copy.choose(
                'نیم‌سال جاری و بایگانی',
                'Current term and archives',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (semester == null) ...[
                  const SizedBox(height: 32),
                  Icon(Icons.school_outlined, size: 48, color: colors.primary),
                  const SizedBox(height: 20),
                  Text(
                    copy.emptyTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    copy.emptyBody,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _create,
                    icon: const Icon(Icons.add),
                    label: Text(copy.add),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      border: Border.all(color: colors.primary),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: RecordText(
                                semester.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 3,
                                ),
                                child: Text(
                                  copy.current,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(color: colors.onPrimary),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          children: [
                            Text(
                              '${copy.number(widget.store.activeCourses.length)} ${copy.choose('درس', 'Courses')}',
                            ),
                            const Text('·'),
                            Text(
                              '${copy.number(semester.totalCredits)} ${copy.credits}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          copy.range(semester),
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (widget.store.activeCourses.isEmpty)
                          Text(copy.noCourses),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: colors.surface,
                              side: BorderSide(color: colors.outlineVariant),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              minimumSize: const Size(144, 36),
                            ),
                            onPressed: () => _confirmEnd(semester),
                            child: Text(
                              copy.choose('اتمام نیم‌سال', 'End Semester'),
                            ),
                          ),
                        ),
                        if (semester.gpa != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${copy.choose('معدل', 'GPA')}: ${copy.number(semester.gpa!)}',
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (history.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(copy.choose('نیم‌سال‌های پیشین', 'Previous Semesters')),
                  for (final term in history)
                    Card(
                      margin: const EdgeInsets.only(top: 12),
                      elevation: 0,
                      color: colors.brightness == Brightness.dark
                          ? const Color(0xff1f2937)
                          : colors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: colors.outlineVariant),
                      ),
                      child: ListTile(
                        title: RecordText(term.title),
                        subtitle: Text(
                          [
                            if (term.gpa != null)
                              '${copy.choose('معدل', 'GPA')} ${copy.number(term.gpa!)}',
                            '${copy.number(term.totalCredits)} ${copy.credits}',
                          ].join(' · '),
                        ),
                        onTap: () => _openArchive(term),
                      ),
                    ),
                ],
                if (semester != null) ...[
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _confirmEnd(semester),
                    icon: const Icon(Icons.add),
                    label: Text(
                      copy.choose('ایجاد نیم‌سال جدید', 'Start a new Semester'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
