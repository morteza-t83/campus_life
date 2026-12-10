import 'package:flutter/material.dart';

import '../forms/semester_form.dart';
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
  Future<void> _create() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) =>
            SemesterForm(store: widget.store, copy: widget.copy),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final semester = widget.store.activeSemester;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(copy.heading)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: semester == null
                  ? [
                      const SizedBox(height: 32),
                      Icon(
                        Icons.school_outlined,
                        size: 48,
                        color: colors.primary,
                      ),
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
                    ]
                  : [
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
                            Text(
                              copy.current,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              semester.title,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: colors.primary),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              copy.range(semester),
                              textDirection: TextDirection.ltr,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${copy.number(semester.totalCredits)} ${copy.credits}',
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
                      const SizedBox(height: 24),
                      Text(
                        widget.store.activeCourses.isEmpty
                            ? copy.noCourses
                            : '${copy.number(widget.store.activeCourses.length)} ${copy.choose('درس', 'Courses')}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}
