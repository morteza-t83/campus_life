import 'package:flutter/material.dart';

import '../../app/pin_lock.dart';
import '../../forms/pin_form.dart';
import '../../forms/profile_form.dart';
import '../../localization/semester_copy.dart';
import '../../media/poster_picker.dart';
import '../../storage/semester_store.dart';
import '../../widgets/surface_panel.dart';
import '../../widgets/record_text.dart';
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

  ThemeData get theme => Theme.of(context);
  ColorScheme get colors => theme.colorScheme;

  Widget _settingsPanel(Widget child, {double radius = 12}) => SurfacePanel(
    radius: radius,
    margin: const EdgeInsets.only(bottom: 12),
    padding: EdgeInsets.zero,
    color: theme.brightness == Brightness.dark ? const Color(0xff1f2937) : null,
    children: [child],
  );

  Widget _choice<T>(
    IconData icon,
    String label,
    T value,
    Map<T, String> options,
    ValueChanged<T> onChanged,
  ) => _settingsPanel(
    DropdownButtonFormField<T>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        filled: false,
        isDense: true,
        prefixIcon: Icon(icon, color: colors.primary),
        enabledBorder: InputBorder.none,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 8, 14, 8),
      ),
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
    radius: 27,
    backgroundColor: colors.primaryContainer,
    foregroundColor: colors.primary,
    child: widget.store.profile.image == null
        ? const Icon(Icons.person_outline)
        : ClipOval(
            child: Image.memory(
              widget.store.profile.image!,
              width: 54,
              height: 54,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) =>
                  const Icon(Icons.person_outline),
            ),
          ),
  );

  bool _selectedTheme(String value) =>
      (widget.store.settings['theme'] ?? 'system') == value;

  Widget _settingValue(String value) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 108),
    child: RecordText(
      value,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListView(
    primary: widget.active ? null : false,
    padding: const EdgeInsets.all(16),
    children: [
      _settingsPanel(
        InkWell(
          key: const ValueKey('edit-profile'),
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 66),
              child: Row(
                children: [
                  if (!copy.persian) ...[
                    _profileAvatar(),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RecordText(
                          widget.store.profile.name.isEmpty
                              ? copy.choose('پروفایل دانشجو', 'Student Profile')
                              : widget.store.profile.name,
                          style: theme.textTheme.headlineMedium,
                        ),
                        RecordText(
                          [
                            widget.store.profile.fieldOfStudy,
                            widget.store.profile.faculty,
                          ].where((value) => value.isNotEmpty).join(' • '),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        if (widget.store.profile.studentNumber.isNotEmpty)
                          RecordText(
                            widget.store.profile.studentNumber,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: colors.primary,
                    semanticLabel: copy.choose(
                      'ویرایش پروفایل',
                      'Edit Profile',
                    ),
                  ),
                  if (copy.persian) ...[
                    const SizedBox(width: 8),
                    _profileAvatar(),
                  ],
                ],
              ),
            ),
          ),
        ),
        radius: 16,
      ),
      _settingsPanel(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              Icon(
                theme.brightness == Brightness.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: colors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(copy.choose('پوسته ظاهری', 'Appearance'))),
              Flexible(
                flex: 2,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 196),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    border: Border.all(color: colors.outlineVariant),
                    borderRadius: BorderRadius.circular(8),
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
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              foregroundColor: _selectedTheme(entry.key)
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                              backgroundColor: _selectedTheme(entry.key)
                                  ? colors.primaryContainer
                                  : Colors.transparent,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(6),
                                ),
                              ),
                              textStyle: theme.textTheme.bodySmall,
                            ),
                            child: Text(
                              entry.value,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      _settingsPanel(
        ListTile(
          dense: true,
          leading: Icon(Icons.book_outlined, color: colors.primary),
          title: Text(copy.heading),
          trailing: _settingValue(
            widget.store.activeSemester?.title ?? copy.emptyTitle,
          ),
          onTap: widget.onOpenSemester,
        ),
      ),
      _choice(
        Icons.language,
        copy.choose('زبان', 'Language'),
        copy.persian ? 'fa' : 'en',
        {'fa': 'فارسی', 'en': 'English'},
        (value) => _preferences(locale: value),
      ),
      _choice(
        Icons.date_range_outlined,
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
      if (_error != null) Text(_error!, style: TextStyle(color: colors.error)),
      _settingsPanel(
        ListTile(
          dense: true,
          leading: Icon(Icons.storage_outlined, color: colors.secondary),
          title: Text(copy.dataManagement),
          trailing: _settingValue(
            copy.choose('پشتیبان و بازیابی', 'Backup and restore'),
          ),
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
      ),
      if (widget.pinLock case final lock?) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            copy.choose('امنیت و ورود', 'Security and sign-in'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        _settingsPanel(
          ListTile(
            key: const ValueKey('app-lock-settings'),
            dense: true,
            leading: Icon(Icons.lock_outline, color: colors.primary),
            title: Text(copy.choose('قفل برنامه', 'App Lock')),
            trailing: _settingValue(
              lock.enabled
                  ? copy.choose('فعال · تغییر پین', 'On · Change PIN')
                  : copy.choose('غیرفعال', 'Off'),
            ),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => PinForm(copy: copy, lock: lock),
                ),
              );
              if (mounted) setState(() {});
            },
          ),
        ),
      ],
    ],
  );
}
