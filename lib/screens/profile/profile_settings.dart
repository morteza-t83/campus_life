import 'package:flutter/material.dart';

import '../../app/pin_lock.dart';
import '../../forms/pin_form.dart';
import '../../forms/profile_form.dart';
import '../../localization/semester_copy.dart';
import '../../media/poster_picker.dart';
import '../../storage/semester_store.dart';
import '../../widgets/surface_panel.dart';
import '../data_management_screen.dart';

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({
    super.key,
    required this.active,
    required this.store,
    required this.copy,
    required this.onPreferencesChanged,
    required this.onOpenSemester,
    required this.now,
    this.profilePicker,
    this.pinLock,
  });

  final bool active;
  final SemesterStore store;
  final SemesterCopy copy;
  final VoidCallback onPreferencesChanged;
  final Future<void> Function() onOpenSemester;
  final DateTime Function() now;
  final PosterPicker? profilePicker;
  final PinLock? pinLock;

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  bool _saving = false;
  String? _error;
  SemesterCopy get copy => widget.copy;

  Future<void> _preferences({
    String? locale,
    String? theme,
    int? weekStart,
  }) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final onPreferencesChanged = widget.onPreferencesChanged;
    try {
      await widget.store.updatePreferences(
        locale: locale,
        theme: theme,
        weekStart: weekStart,
      );
      onPreferencesChanged();
    } catch (_) {
      if (mounted) setState(() => _error = copy.saveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _choice<T>(
    String label,
    T value,
    Map<T, String> options,
    ValueChanged<T> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: DropdownButtonFormField<T>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(labelText: label),
      isExpanded: true,
      items: options.entries
          .map(
            (entry) => DropdownMenuItem(
              value: entry.key,
              child: Text(
                entry.value,
                style: entry.key == 'en'
                    ? const TextStyle(fontFamily: 'Inter')
                    : null,
              ),
            ),
          )
          .toList(),
      onChanged: _saving
          ? null
          : (value) {
              if (value != null) onChanged(value);
            },
    ),
  );

  Widget _profileAvatar() => CircleAvatar(
    key: const ValueKey('profile-avatar'),
    radius: 28,
    child: widget.store.profile.image == null
        ? const Icon(Icons.person_outline)
        : ClipOval(
            child: Image.memory(
              widget.store.profile.image!,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) =>
                  const Icon(Icons.person_outline),
            ),
          ),
  );

  @override
  Widget build(BuildContext context) => ListView(
    primary: widget.active ? null : false,
    padding: const EdgeInsets.all(16),
    children: [
      SurfacePanel(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: copy.persian ? null : _profileAvatar(),
            trailing: copy.persian ? _profileAvatar() : null,
            title: Text(
              widget.store.profile.name.isEmpty
                  ? copy.choose('پروفایل دانشجو', 'Student Profile')
                  : widget.store.profile.name,
            ),
            subtitle: Text(
              [
                widget.store.profile.fieldOfStudy,
                widget.store.profile.faculty,
                widget.store.profile.studentNumber,
              ].where((value) => value.isNotEmpty).join('\n'),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('edit-profile'),
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (context) => ProfileForm(
                    store: widget.store,
                    copy: copy,
                    picker: widget.profilePicker ?? DevicePosterPicker(),
                  ),
                ),
              );
              if (mounted) setState(() {});
            },
            icon: const Icon(Icons.edit_outlined),
            label: Text(copy.choose('ویرایش پروفایل', 'Edit Profile')),
          ),
        ],
      ),
      SurfacePanel(
        children: [
          Text(
            copy.choose('تنظیمات ظاهری', 'Appearance'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 20),
          _choice(copy.choose('زبان', 'Language'), copy.persian ? 'fa' : 'en', {
            'fa': 'فارسی',
            'en': 'English',
          }, (value) => _preferences(locale: value)),
          Text(
            copy.choose('پوسته', 'Theme'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                for (final entry in {
                  'light': copy.lightTheme,
                  'dark': copy.darkTheme,
                  'system': copy.systemTheme,
                }.entries)
                  Expanded(
                    child: TextButton(
                      key: ValueKey('theme-${entry.key}'),
                      onPressed: _saving
                          ? null
                          : () => _preferences(theme: entry.key),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        backgroundColor:
                            (widget.store.settings['theme'] ?? 'system') ==
                                entry.key
                            ? Theme.of(context).colorScheme.surface
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: Theme.of(context).textTheme.bodyMedium,
                      ),
                      child: Text(entry.value),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _choice(
            copy.choose('شروع هفته', 'Week starts on'),
            widget.store.weekStart,
            {
              DateTime.saturday: copy.choose('شنبه', 'Saturday'),
              DateTime.sunday: copy.choose('یکشنبه', 'Sunday'),
              DateTime.monday: copy.choose('دوشنبه', 'Monday'),
              DateTime.tuesday: copy.choose('سه‌شنبه', 'Tuesday'),
              DateTime.wednesday: copy.choose('چهارشنبه', 'Wednesday'),
              DateTime.thursday: copy.choose('پنجشنبه', 'Thursday'),
              DateTime.friday: copy.choose('جمعه', 'Friday'),
            },
            (value) => _preferences(weekStart: value),
          ),
          if (_saving) const LinearProgressIndicator(),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      SurfacePanel(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            titleTextStyle: Theme.of(context).textTheme.bodyLarge,
            subtitleTextStyle: Theme.of(context).textTheme.bodyMedium,
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(copy.heading),
            subtitle: Text(
              widget.store.activeSemester?.title ?? copy.emptyTitle,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: widget.onOpenSemester,
          ),
        ],
      ),
      SurfacePanel(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.storage_outlined),
            title: Text(copy.dataManagement),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (context) => DataManagementScreen(
                  store: widget.store,
                  copy: SemesterCopy(
                    Localizations.localeOf(context).languageCode == 'fa',
                  ),
                  now: widget.now,
                  onRestored: widget.onPreferencesChanged,
                ),
              ),
            ),
          ),
        ],
      ),
      if (widget.pinLock case final lock?)
        SurfacePanel(
          children: [
            ListTile(
              key: const ValueKey('app-lock-settings'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lock_outline),
              title: Text(copy.choose('قفل برنامه', 'App Lock')),
              subtitle: Text(
                lock.enabled
                    ? copy.choose('فعال · تغییر پین', 'On · Change PIN')
                    : copy.choose('غیرفعال', 'Off'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => PinForm(copy: copy, lock: lock),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
          ],
        ),
    ],
  );
}
