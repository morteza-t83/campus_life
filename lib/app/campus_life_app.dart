import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../localization/semester_copy.dart';
import '../screens/app_shell.dart';
import '../media/poster_picker.dart';
import '../storage/semester_store.dart';
import '../theme/campus_theme.dart';

class CampusLifeApp extends StatefulWidget {
  const CampusLifeApp({
    super.key,
    required this.openStore,
    this.profilePicker,
    this.posterPicker,
    this.now = DateTime.now,
  });
  final PosterPicker? posterPicker;
  final DateTime Function() now;
  final Future<SemesterStore> Function() openStore;
  final PosterPicker? profilePicker;

  @override
  State<CampusLifeApp> createState() => _CampusLifeAppState();
}

class _CampusLifeAppState extends State<CampusLifeApp> {
  late Future<SemesterStore> _store;

  @override
  void initState() {
    super.initState();
    _store = _openStore();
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
      final locale = Locale(settings?['locale'] == 'en' ? 'en' : 'fa');
      final copy = SemesterCopy(locale.languageCode == 'fa');
      final mode = switch (settings?['theme']) {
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
        home: snapshot.hasData
            ? AppShell(
                store: snapshot.data!,
                profilePicker: widget.profilePicker,
                posterPicker: widget.posterPicker,
                copy: copy,
                now: widget.now,
                onPreferencesChanged: () => setState(() {}),
              )
            : Scaffold(
                body: SafeArea(
                  child: Center(
                    child: snapshot.hasError
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  copy.loadError,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                FilledButton(
                                  onPressed: () => setState(() {
                                    _store = _openStore();
                                  }),
                                  child: Text(copy.retry),
                                ),
                              ],
                            ),
                          )
                        : const CircularProgressIndicator(),
                  ),
                ),
              ),
      );
    },
  );
}
