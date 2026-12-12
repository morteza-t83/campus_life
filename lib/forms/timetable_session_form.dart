import 'package:flutter/material.dart';

import 'archived_course_notice.dart';

import '../localization/semester_copy.dart';
import '../models/timetable_session.dart';
import '../localization/timetable_copy.dart';
import '../storage/semester_store.dart';

class TimetableSessionForm extends StatefulWidget {
  const TimetableSessionForm({
    super.key,
    required this.store,
    required this.copy,
    required this.weekday,
    this.session,
  });

  final SemesterStore store;
  final SemesterCopy copy;
  final int weekday;
  final TimetableSession? session;

  @override
  State<TimetableSessionForm> createState() => _TimetableSessionFormState();
}

class _TimetableSessionFormState extends State<TimetableSessionForm> {
  late String _courseId;
  late int _weekday;
  late int _start;
  late int _end;
  late bool _weekly;
  late final TextEditingController _room;
  bool _saving = false;
  String? _error;

  SemesterCopy get copy => widget.copy;

  @override
  void initState() {
    super.initState();
    final session = widget.session;
    _courseId = session?.courseId ?? widget.store.activeCourses.first.id;
    _weekday = session?.weekday ?? widget.weekday;
    _start = session?.startMinute ?? 480;
    _end = session?.endMinute ?? 540;
    _weekly = session?.weekly ?? true;
    _room = TextEditingController(
      text: session?.room ?? widget.store.course(_courseId).defaultRoom,
    );
  }

  @override
  void dispose() {
    _room.dispose();
    super.dispose();
  }

  TimeOfDay _time(int minute) =>
      TimeOfDay(hour: minute ~/ 60, minute: minute % 60);

  Future<void> _pickTime({required bool start}) async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time(start ? _start : _end),
    );
    if (!mounted || time == null) return;
    final minute = time.hour * 60 + time.minute;
    setState(() {
      if (start) {
        _start = minute;
      } else {
        _end = minute;
      }
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_start >= _end) {
      setState(
        () => _error = copy.choose(
          'زمان پایان باید بعد از زمان شروع باشد.',
          'End time must be after start time.',
        ),
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.store.saveTimetableSession(
        TimetableSession(
          id:
              widget.session?.id ??
              DateTime.now().microsecondsSinceEpoch.toString(),
          courseId: _courseId,
          weekday: _weekday,
          startMinute: _start,
          endMinute: _end,
          room: _room.text.trim(),
          weekly: _weekly,
        ),
      );
      if (mounted) Navigator.of(context).pop(_weekday);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = copy.saveError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.session != null &&
        !widget.store.canEditCourse(widget.session!.courseId)) {
      return ArchivedCourseNotice(persian: widget.copy.persian);
    }
    final hasConflict = widget.store.hasTimetableConflict(
      weekday: _weekday,
      startMinute: _start,
      endMinute: _end,
      editingSessionId: widget.session?.id,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.session == null
              ? copy.choose('افزودن جلسه', 'Add session')
              : copy.choose('ویرایش جلسه', 'Edit session'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _courseId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: copy.choose('درس', 'Course'),
              ),
              items: [
                for (final course in widget.store.activeCourses)
                  DropdownMenuItem(value: course.id, child: Text(course.title)),
              ],
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value == null) return;
                      setState(() {
                        if (_room.text ==
                            widget.store.course(_courseId).defaultRoom) {
                          _room.text = widget.store.course(value).defaultRoom;
                        }
                        _courseId = value;
                      });
                    },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _weekday,
              decoration: InputDecoration(
                labelText: copy.choose('روز هفته', 'Weekday'),
              ),
              items: [
                for (final constDay in const [6, 7, 1, 2, 3, 4, 5])
                  DropdownMenuItem(
                    value: constDay,
                    child: Text(timetableDay(copy, constDay)),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value != null) setState(() => _weekday = value);
                    },
            ),
            ListTile(
              title: Text(copy.choose('زمان شروع', 'Start time')),
              trailing: Text(_time(_start).format(context)),
              onTap: _saving ? null : () => _pickTime(start: true),
            ),
            ListTile(
              title: Text(copy.choose('زمان پایان', 'End time')),
              trailing: Text(_time(_end).format(context)),
              onTap: _saving ? null : () => _pickTime(start: false),
            ),
            TextField(
              controller: _room,
              enabled: !_saving,
              decoration: InputDecoration(
                labelText: copy.choose('کلاس', 'Room'),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(copy.choose('تکرار هفتگی', 'Repeat weekly')),
              value: _weekly,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _weekly = value),
            ),
            if (_error case final error?)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (hasConflict)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.warning_amber_rounded),
                title: Semantics(
                  liveRegion: true,
                  child: Text(timetableConflictWarning(copy)),
                ),
              ),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(copy.choose('ذخیره', 'Save')),
            ),
          ],
        ),
      ),
    );
  }
}
