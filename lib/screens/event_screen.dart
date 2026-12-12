import 'dart:convert';

import 'package:flutter/material.dart';

import '../widgets/route_header.dart';
import '../widgets/surface_panel.dart';
import '../widgets/record_text.dart';

import '../forms/event_form.dart';
import '../localization/event_copy.dart';
import '../media/poster_picker.dart';
import '../reminders/reminder_scheduler.dart';
import '../storage/semester_store.dart';

class EventScreen extends StatefulWidget {
  const EventScreen({
    super.key,
    required this.store,
    required this.copy,
    required this.picker,
    required this.eventId,
  });
  final SemesterStore store;
  final EventCopy copy;
  final PosterPicker picker;
  final String eventId;
  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  @override
  Widget build(BuildContext context) {
    final event = widget.store.events.firstWhere((e) => e.id == widget.eventId);
    final copy = widget.copy;
    final minutes = event.useDefaultReminder
        ? reminderDefault(widget.store)
        : event.reminderMinutes;
    return Scaffold(
      appBar: AppBar(
        leading: routeBackButton(context),
        title: Text(copy.events),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SurfacePanel(
                  children: [
                    RecordText(
                      event.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${copy.date(event.dateTime)} · ${copy.clock(event.dateTime)}',
                    ),
                    Text(copy.categoryName(event.category)),
                    const SizedBox(height: 16),
                    if (event.description.isNotEmpty)
                      RecordText(event.description),
                    if (event.location.isNotEmpty)
                      SelectableText('${copy.location}: ${event.location}'),
                    if (event.organizer.isNotEmpty)
                      Text('${copy.organizer}: ${event.organizer}'),
                    Text('${copy.reminder}: ${copy.reminderName(minutes)}'),
                    if (event.poster != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Image.memory(
                          base64Decode(event.poster!),
                          height: 240,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Text(copy.posterError),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(copy.edit),
                  onPressed: () async {
                    await Navigator.of(context).push<String>(
                      MaterialPageRoute(
                        builder: (_) => EventForm(
                          store: widget.store,
                          copy: copy,
                          picker: widget.picker,
                          event: event,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
