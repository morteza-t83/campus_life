import 'package:flutter/material.dart';

import '../app/pin_lock.dart';
import '../localization/semester_copy.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({
    super.key,
    required this.copy,
    required this.onUnlock,
    this.onBiometrics,
  });

  final SemesterCopy copy;
  final bool Function(String pin) onUnlock;
  final BiometricAuthenticator? onBiometrics;

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _pin = '';
  bool _incorrect = false;
  bool _authenticating = false;
  bool _biometricFailed = false;

  Future<void> _unlockBiometrically() async {
    setState(() {
      _authenticating = true;
      _incorrect = false;
      _biometricFailed = false;
    });
    final success = await widget.onBiometrics!(
      widget.copy.choose('ورود به کمپس لایف', 'Unlock CampusLife'),
      widget.copy.persian,
    );
    if (mounted) {
      setState(() {
        _authenticating = false;
        _biometricFailed = !success;
      });
    }
  }

  void _digit(int digit) {
    final pin = '$_pin$digit';
    if (pin.length == PinLock.pinLength && widget.onUnlock(pin)) return;
    setState(() {
      _biometricFailed = false;
      _incorrect = pin.length == PinLock.pinLength;
      _pin = _incorrect ? '' : pin;
    });
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? const Color(0xff3b82f6) : colors.primary;
    final biometricForeground = dark ? const Color(0xff60a5fa) : accent;
    final biometricBorder = dark ? accent : const Color(0xffbfdbfe);
    final biometricBackground = dark
        ? const Color(0xff172337)
        : const Color(0xffeef5ff);
    final biometricLabel = copy.choose(
      'ورود با احراز هویت زیستی',
      'Unlock with biometrics',
    );
    final prompt = _incorrect
        ? copy.choose(
            'پین اشتباه است. دوباره تلاش کنید.',
            'Incorrect PIN. Try again.',
          )
        : _biometricFailed
        ? copy.choose(
            'احراز هویت زیستی انجام نشد. پین را وارد کنید.',
            'Biometrics did not unlock the app. Enter your PIN.',
          )
        : copy.choose('پین ۴ رقمی را وارد کنید', 'Enter your four-digit PIN');

    final useBiometrics = _authenticating ? null : _unlockBiometrically;

    Widget number(int digit) => OutlinedButton(
      key: ValueKey('unlock-digit-$digit'),
      onPressed: () => _digit(digit),
      style: OutlinedButton.styleFrom(
        fixedSize: const Size.square(68),
        padding: EdgeInsets.zero,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        side: BorderSide(color: colors.outlineVariant),
        shape: const CircleBorder(),
      ),
      child: Text(
        copy.persian ? '۰۱۲۳۴۵۶۷۸۹'[digit] : '$digit',
        style: theme.textTheme.headlineMedium,
      ),
    );

    return Scaffold(
      key: const ValueKey('pin-lock-screen'),
      backgroundColor: dark ? const Color(0xff11151e) : const Color(0xfff5f7f9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: widget.onBiometrics == null
                ? const EdgeInsets.fromLTRB(20, 24, 20, 52)
                : const EdgeInsets.fromLTRB(20, 76, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: colors.outlineVariant),
                    color: colors.surface,
                  ),
                  child: Image.asset(
                    'assets/brand/campus_life_logo.png',
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  copy.choose('ورود به کمپس لایف', 'Unlock CampusLife'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    prompt,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _incorrect
                          ? colors.error
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Semantics(
                  label: copy.choose(
                    '${_pin.length} از ۴ رقم',
                    '${_pin.length} of 4 digits',
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var index = 0; index < PinLock.pinLength; index++)
                          Container(
                            width: 14,
                            height: 14,
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: index < _pin.length
                                  ? accent
                                  : colors.surface,
                              border: Border.all(
                                width: 2,
                                color: index < _pin.length
                                    ? accent
                                    : dark
                                    ? const Color(0xff475569)
                                    : const Color(0xffcbd5e1),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 38),
                SizedBox(
                  width: 268,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      children: [
                        for (var row = 0; row < 3; row++) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              for (var column = 1; column <= 3; column++)
                                number(row * 3 + column),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (widget.onBiometrics != null)
                              SizedBox.square(
                                dimension: 68,
                                child: IconButton.outlined(
                                  onPressed: useBiometrics,
                                  icon: Icon(
                                    Icons.fingerprint_rounded,
                                    semanticLabel: biometricLabel,
                                  ),
                                  style: IconButton.styleFrom(
                                    foregroundColor: biometricForeground,
                                    backgroundColor: biometricBackground,
                                    side: BorderSide(color: biometricBorder),
                                  ),
                                ),
                              )
                            else
                              const SizedBox(width: 68),
                            number(0),
                            SizedBox.square(
                              dimension: 68,
                              child: IconButton(
                                onPressed: _pin.isEmpty
                                    ? null
                                    : () => setState(() {
                                        _pin = _pin.substring(
                                          0,
                                          _pin.length - 1,
                                        );
                                      }),
                                icon: Icon(
                                  Icons.backspace_outlined,
                                  size: 20,
                                  semanticLabel: copy.choose(
                                    'حذف آخرین رقم',
                                    'Delete last digit',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.onBiometrics != null) ...[
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 268,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: useBiometrics,
                      icon: const Icon(Icons.fingerprint_rounded, size: 20),
                      iconAlignment: copy.persian
                          ? IconAlignment.end
                          : IconAlignment.start,
                      label: Text(biometricLabel),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: biometricForeground,
                        backgroundColor: biometricBackground,
                        side: BorderSide(color: biometricBorder),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
