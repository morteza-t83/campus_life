import 'package:flutter/material.dart';

import '../localization/semester_copy.dart';
import '../theme/campus_theme.dart';
import '../theme/typography.dart';

class CampusSplash extends StatelessWidget {
  const CampusSplash({super.key, required this.copy});

  final SemesterCopy copy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brand = CampusTypography.forLocale(const Locale('en'));
    return _StartupLayout(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 38),
      children: [
        Text(
          'CampusLife v1.0',
          style: brand.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
        const Spacer(),
        Container(
          width: 148,
          height: 148,
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark
                ? const Color(0xff121a2b)
                : Colors.white,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(36),
          ),
          padding: const EdgeInsets.all(18),
          child: Image.asset('assets/brand/campus_life_logo.png'),
        ),
        const SizedBox(height: 8),
        Text(
          'کمپس لایف',
          style: CampusTypography.forLocale(const Locale('fa')).headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'CampusLife',
          style: brand.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.primary,
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 180,
          child: LinearProgressIndicator(
            minHeight: 5,
            borderRadius: BorderRadius.circular(8),
            semanticsLabel: copy.choose('در حال بارگذاری', 'Loading'),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          copy.choose('در حال بارگذاری…', 'Loading…'),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class CampusOnboarding extends StatefulWidget {
  const CampusOnboarding({
    super.key,
    required this.copy,
    required this.locale,
    required this.themeMode,
    required this.onLocaleChanged,
    required this.onThemeChanged,
    required this.onExit,
  });

  final SemesterCopy copy;
  final String locale;
  final ThemeMode themeMode;
  final ValueChanged<String> onLocaleChanged;
  final ValueChanged<ThemeMode> onThemeChanged;
  final Future<void> Function(bool applyPreferences) onExit;

  @override
  State<CampusOnboarding> createState() => _CampusOnboardingState();
}

class _CampusOnboardingState extends State<CampusOnboarding> {
  bool _choosingPreferences = false;
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _exit({required bool applyPreferences}) async {
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.onExit(applyPreferences);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _back() => setState(() {
    _choosingPreferences = false;
    _saveFailed = false;
  });

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return PopScope(
      canPop: !_choosingPreferences && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _choosingPreferences && !_saving) _back();
      },
      child: _StartupLayout(
        padding: EdgeInsets.fromLTRB(
          24,
          _choosingPreferences ? 24 : 56,
          24,
          20,
        ),
        children: _choosingPreferences
            ? [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        copy.choose('زبان و پوسته', 'Language and appearance'),
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                    IconButton(
                      icon: const BackButtonIcon(),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: _saving ? null : _back,
                    ),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    copy.choose(
                      'زبان و ظاهر برنامه را انتخاب کنید.',
                      'Choose the app’s language and appearance.',
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                _language('fa', 'فارسی', 'تقویم شمسی • راست‌چین'),
                const SizedBox(height: 18),
                _language('en', 'English', 'Gregorian Calendar • LTR'),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(copy.choose('پوسته برنامه:', 'App theme')),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _theme(
                      ThemeMode.system,
                      Icons.desktop_windows_outlined,
                      copy.systemTheme,
                    ),
                    const SizedBox(width: 10),
                    _theme(ThemeMode.dark, Icons.dark_mode, copy.darkTheme),
                    const SizedBox(width: 10),
                    _theme(
                      ThemeMode.light,
                      Icons.light_mode_outlined,
                      copy.lightTheme,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _primary(
                  copy.choose('شروع استفاده', 'Finish'),
                  () => _exit(applyPreferences: true),
                ),
                _error(),
              ]
            : [
                CircleAvatar(
                  radius: 65,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.primary,
                  child: const Icon(Icons.book, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  copy.choose('کمپس لایف', 'CampusLife'),
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                Text(
                  copy.choose(
                    'مدیریت آفلاین زندگی دانشگاهی',
                    'Manage your academic life offline',
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  copy.choose(
                    'کلاس‌ها، تکالیف، پروژه‌ها و امتحانات خود را بدون نیاز به اینترنت مدیریت کنید.',
                    'Manage your classes, assignments, projects and exams offline.',
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                const SizedBox(height: 24),
                _error(),
                _primary(
                  copy.choose('شروع', 'Get started'),
                  () => setState(() {
                    _choosingPreferences = true;
                    _saveFailed = false;
                  }),
                ),
                const SizedBox(height: 6),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onSurfaceVariant,
                  ),
                  onPressed: _saving
                      ? null
                      : () => _exit(applyPreferences: false),
                  child: Text(copy.choose('ورود بدون تنظیمات', 'Skip setup')),
                ),
              ],
      ),
    );
  }

  Widget _error() => _saveFailed
      ? Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(widget.copy.saveError, textAlign: TextAlign.center),
        )
      : const SizedBox.shrink();

  Widget _primary(String label, VoidCallback action) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        textStyle: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      onPressed: _saving ? null : action,
      child: Text(_saving ? widget.copy.saving : label),
    ),
  );

  Widget _language(String value, String title, String subtitle) {
    final selected = widget.locale == value;
    final colors = Theme.of(context).colorScheme;
    final typography = CampusTypography.forLocale(Locale(value));
    return _ChoiceTile(
      selected: selected,
      background: selected ? colors.primaryContainer : colors.surface,
      onTap: _saving ? null : () => widget.onLocaleChanged(value),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: typography.bodyLarge?.copyWith(
                    color: selected ? colors.primary : colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  style: typography.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            selected
                ? Icons.check_circle_outline
                : Icons.radio_button_unchecked,
            color: selected ? colors.primary : colors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _theme(ThemeMode mode, IconData icon, String label) {
    final theme = Theme.of(context);
    final selected = mode == widget.themeMode;
    final preview = switch (mode) {
      ThemeMode.light => campusColors(Brightness.light),
      ThemeMode.dark => campusColors(Brightness.dark),
      ThemeMode.system => campusColors(
        MediaQuery.platformBrightnessOf(context),
      ),
    };
    return Expanded(
      child: _ChoiceTile(
        selected: selected,
        background: preview.surface,
        onTap: _saving ? null : () => widget.onThemeChanged(mode),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 58),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: mode == ThemeMode.system
                    ? preview.onSurfaceVariant
                    : preview.primary,
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: preview.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartupLayout extends StatelessWidget {
  const _StartupLayout({required this.padding, required this.children});

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: padding,
                  child: Column(children: children),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.selected,
    required this.background,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final Color background;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: selected ? colors.primary : colors.outlineVariant,
        width: selected ? 2 : 1,
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: background,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}
