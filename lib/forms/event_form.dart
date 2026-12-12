import 'dart:convert';

import 'package:flutter/material.dart';

import '../localization/event_copy.dart';
import '../media/poster_picker.dart';
import '../models/event.dart';
import '../models/reminder_timing.dart';
import '../storage/semester_store.dart';
import 'activity_date_field.dart';
import 'activity_time_field.dart';

class EventForm extends StatefulWidget {
  const EventForm({
    super.key,
    required this.store,
    required this.copy,
    required this.picker,
    this.event,
  });
  final SemesterStore store;
  final EventCopy copy;
  final PosterPicker picker;
  final Event? event;
  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final _form = GlobalKey<FormState>();
  late final _id = widget.event?.id ?? widget.store.newEventId();
  late final _title = TextEditingController(text: widget.event?.title);
  late final _description = TextEditingController(
    text: widget.event?.description,
  );
  late final _location = TextEditingController(text: widget.event?.location);
  late final _organizer = TextEditingController(text: widget.event?.organizer);
  late final _date = TextEditingController(
    text: widget.event == null ? '' : widget.copy.date(widget.event!.dateTime),
  );
  late final _time = TextEditingController(
    text: widget.event == null ? '' : widget.copy.clock(widget.event!.dateTime),
  );
  late EventCategory _category =
      widget.event?.category ?? EventCategory.personal;
  late String? _poster = widget.event?.poster;
  late int _reminder = widget.event == null || widget.event!.useDefaultReminder
      ? reminderDefaultOption
      : widget.event!.reminderMinutes ?? reminderOff;
  bool _busy = false;
  String? _error;
  EventCopy get copy => widget.copy;
  @override
  void dispose() {
    for (final controller in [
      _title,
      _description,
      _location,
      _organizer,
      _date,
      _time,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bytes = await widget.picker.pick();
      if (mounted && bytes != null) {
        setState(() => _poster = base64Encode(bytes));
      }
    } catch (_) {
      if (mounted) setState(() => _error = copy.posterError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final day = copy.parseDate(_date.text)!;
      final time = copy.parseTime(_time.text)!;
      await widget.store.saveEvent(
        Event(
          id: _id,
          title: _title.text,
          description: _description.text,
          location: _location.text,
          organizer: _organizer.text,
          category: _category,
          dateTime: DateTime(day.year, day.month, day.day, time.$1, time.$2),
          poster: _poster,
          reminderMinutes: _reminder >= 0 ? _reminder : null,
          useDefaultReminder: _reminder == reminderDefaultOption,
        ),
      );
      if (mounted) Navigator.of(context).pop(_id);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = copy.saveError;
        });
      }
    }
  }

  Widget _field(
    String key,
    TextEditingController controller,
    String label, {
    int lines = 1,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: TextFormField(
      key: ValueKey(key),
      controller: controller,
      enabled: !_busy,
      maxLines: lines,
      decoration: InputDecoration(labelText: label),
      validator: validator,
    ),
  );
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.event == null ? copy.addEvent : copy.edit),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  _field(
                    'event-title',
                    _title,
                    copy.eventTitle,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? copy.choose('عنوان را وارد کنید.', 'Enter a title.')
                        : null,
                  ),
                  _field(
                    'event-description',
                    _description,
                    copy.description,
                    lines: 3,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: ActivityDateField(
                      fieldKey: const ValueKey('event-date'),
                      controller: _date,
                      copy: copy,
                      enabled: !_busy,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: ActivityTimeField(
                      fieldKey: const ValueKey('event-time'),
                      controller: _time,
                      copy: copy,
                      label: copy.time,
                      enabled: !_busy,
                    ),
                  ),
                  _field('event-location', _location, copy.location),
                  _field('event-organizer', _organizer, copy.organizer),
                  DropdownButtonFormField<EventCategory>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: copy.category),
                    items: [
                      for (final value in EventCategory.values)
                        DropdownMenuItem(
                          value: value,
                          child: Text(copy.categoryName(value)),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _category = value!),
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<int>(
                    initialValue: _reminder,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: copy.reminder),
                    items: [
                      for (final value in {
                        reminderDefaultOption,
                        ...reminderIntervals,
                        _reminder,
                      })
                        DropdownMenuItem(
                          value: value,
                          child: Text(
                            value == reminderDefaultOption
                                ? copy.choose('پیش‌فرض', 'Default')
                                : copy.reminderName(value),
                          ),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _reminder = value);
                            }
                          },
                  ),
                  const SizedBox(height: 20),
                  if (_poster != null) ...[
                    Image.memory(
                      base64Decode(_poster!),
                      height: 180,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Text(copy.posterError),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _poster = null),
                      child: Text(copy.removePoster),
                    ),
                  ],
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _pick,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(copy.poster),
                  ),
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('save-event'),
                    onPressed: _busy ? null : _save,
                    child: Text(_busy ? copy.saving : copy.save),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    child: Text(copy.cancel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
