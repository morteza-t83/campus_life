import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'semester_form.dart';
import 'semester_localization.dart';
import 'semester_store.dart';
import 'typography.dart';

class CampusLifeApp extends StatefulWidget {
  const CampusLifeApp({super.key, required this.openStore});
  final Future<SemesterStore> Function() openStore;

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
        theme: _theme(locale, Brightness.light),
        darkTheme: _theme(locale, Brightness.dark),
        themeMode: mode,
        home: snapshot.hasData
            ? SemesterHome(store: snapshot.data!, copy: copy)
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

ThemeData _theme(Locale locale, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final primary = dark ? const Color(0xff8ab4f8) : const Color(0xff2563eb);
  final surface = dark ? const Color(0xff181f2b) : Colors.white;
  final border = dark ? const Color(0xff334155) : const Color(0xffe2e8f0);
  final scheme =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        onPrimary: dark ? const Color(0xff0f172a) : Colors.white,
        surface: surface,
        onSurface: dark ? const Color(0xffe2e8f0) : const Color(0xff0f172a),
        onSurfaceVariant: dark
            ? const Color(0xff94a3b8)
            : const Color(0xff64748b),
        primaryContainer: dark
            ? const Color(0xff243b61)
            : const Color(0xffeff6ff),
        outlineVariant: border,
      );
  final outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: border),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xff0f141c)
        : const Color(0xfff8fafc),
    fontFamily: locale.languageCode == 'fa' ? 'B Nazanin' : 'Inter',
    fontFamilyFallback: [locale.languageCode == 'fa' ? 'Inter' : 'B Nazanin'],
    textTheme: CampusTypography.forLocale(locale),
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 72,
      centerTitle: false,
      shape: Border(bottom: BorderSide(color: border)),
      titleTextStyle: CampusTypography.forLocale(locale).headlineMedium
          ?.copyWith(color: scheme.onSurface),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: BorderSide(color: primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      errorMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

class SemesterHome extends StatefulWidget {
  const SemesterHome({super.key, required this.store, required this.copy});
  final SemesterStore store;
  final SemesterCopy copy;

  @override
  State<SemesterHome> createState() => _SemesterHomeState();
}

class _SemesterHomeState extends State<SemesterHome> {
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
                        copy.noCourses,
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
