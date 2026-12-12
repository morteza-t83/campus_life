import 'package:flutter/material.dart';

class ArchivedCourseNotice extends StatelessWidget {
  const ArchivedCourseNotice({super.key, required this.persian});

  final bool persian;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            persian
                ? 'درس‌های بایگانی‌شده فقط قابل مشاهده هستند.'
                : 'Archived Courses are read-only.',
          ),
        ),
      ),
    );
  }
}
