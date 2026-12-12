import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../localization/semester_copy.dart';
import '../screens/app_shell.dart';
import '../screens/startup_screen.dart';
import '../media/poster_picker.dart';
import '../storage/semester_store.dart';
import '../reminders/reminder_scheduler.dart';
import '../theme/campus_theme.dart';

class CampusLifeApp extends StatefulWidget {
  const CampusLifeApp({
    super.key,
    required this.openStore,
    this.profilePicker,
    this.posterPicker,
    this.reminderScheduler,
    this.now = DateTime.now,
    this.minimumSplashDuration = Duration.zero,
  });
  final PosterPicker? posterPicker;
  final ReminderScheduler? reminderScheduler;
  final DateTime Function() now;
  final Future<SemesterStore> Function() openStore;
  final PosterPicker? profilePicker;
  final Duration minimumSplashDuration;

  @override
  State<CampusLifeApp> createState() => _CampusLifeAppState();
}

class _CampusLifeAppState extends State<CampusLifeApp> {
  late Future<SemesterStore> _store;
  Timer? _splashTimer;
  String? _previewLocale;
  ThemeMode? _previewTheme;

  @override
  void initState() {
    super.initState();
    _store = _openStore();
    if (widget.minimumSplashDuration > Duration.zero) {
      _splashTimer = Timer(widget.minimumSplashDuration, () {
        setState(() => _splashTimer = null);
      });
    }
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  Future<SemesterStore> _openStore() {
    final future = Future<SemesterStore>.sync(widget.openStore);
    // Retry errors can arrive before FutureBuilder subscribes on the next frame.
    future.ignore();
    return future;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<SemesterStore>(
    future: _store,
    builder: (context, snapshot) {
      final settings = snapshot.data?.settings;
      final locale = Locale(
        _previewLocale ?? (settings?['locale'] == 'en' ? 'en' : 'fa'),
      );
      final copy = SemesterCopy(locale.languageCode == 'fa');
      final mode =
          _previewTheme ??
          switch (settings?['theme']) {
            'light' => ThemeMode.light,
            'dark' => ThemeMode.dark,
            _ => ThemeMode.system,
          };
      return MaterialApp(
        title: 'CampusLife',
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [Locale('fa'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: campusTheme(locale, Brightness.light),
        darkTheme: campusTheme(locale, Brightness.dark),
        themeMode: mode,
        home: !snapshot.hasError && (!snapshot.hasData || _splashTimer != null)
            ? CampusSplash(copy: copy)
            : snapshot.data?.needsOnboarding == true
            ? CampusOnboarding(
                copy: copy,
                locale: locale.languageCode,
                themeMode: mode,
                onLocaleChanged: (value) => setState(() {
                  _previewLocale = value;
                }),
                onThemeChanged: (value) => setState(() {
                  _previewTheme = value;
                }),
                onExit: (applyPreferences) async {
                  await snapshot.data!.completeOnboarding(
                    locale: applyPreferences ? _previewLocale : null,
                    theme: applyPreferences ? _previewTheme?.name : null,
                  );
                  if (mounted) {
                    setState(() {
                      _previewLocale = null;
                      _previewTheme = null;
                    });
                  }
                },
              )
            : snapshot.hasData
            ? AppShell(
                store: snapshot.data!,
                profilePicker: widget.profilePicker,
                posterPicker: widget.posterPicker,
                reminderScheduler: widget.reminderScheduler,
                copy: copy,
                now: widget.now,
                onPreferencesChanged: () => setState(() {}),
              )
            : Scaffold(
                body: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(copy.loadError, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => setState(() {
                              _store = _openStore();
                            }),
                            child: Text(copy.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      );
    },
  );
}
