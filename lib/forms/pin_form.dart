import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../localization/semester_copy.dart';
import '../app/pin_lock.dart';

class PinForm extends StatefulWidget {
  const PinForm({super.key, required this.copy, required this.lock});

  final SemesterCopy copy;
  final PinLock lock;

  @override
  State<PinForm> createState() => _PinFormState();
}

class _PinFormState extends State<PinForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirmation = TextEditingController();
  late final _changing = widget.lock.enabled;
  bool _saving = false;
  bool _usingBiometrics = false;
  String? _error;

  SemesterCopy get copy => widget.copy;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save({bool biometric = false}) async {
    if (_saving) return;
    _usingBiometrics = biometric;
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    String? error;
    try {
      final success = biometric
          ? await widget.lock.changeWithBiometrics(
              _new.text,
              copy.choose('تغییر پین برنامه', 'Change the CampusLife PIN'),
              copy.persian,
            )
          : _changing
          ? await widget.lock.change(_current.text, _new.text)
          : await widget.lock.enable(_new.text);
      if (success) {
        if (mounted) Navigator.of(context).pop();
        return;
      }
      error = biometric
          ? copy.choose(
              'احراز هویت زیستی انجام نشد. پین فعلی را وارد کنید.',
              'Biometrics did not authorize the change. Enter your current PIN.',
            )
          : copy.choose(
              'پین فعلی اشتباه است.',
              'The current PIN is incorrect.',
            );
    } catch (_) {
      error = copy.choose(
        'ذخیرهٔ پین انجام نشد. دوباره تلاش کنید.',
        'Could not save your PIN. Try again.',
      );
    }
    if (mounted) {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  Widget _field(String label, TextEditingController controller) =>
      TextFormField(
        controller: controller,
        enabled: !_saving,
        decoration: InputDecoration(labelText: label, counterText: ''),
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        keyboardType: TextInputType.number,
        textDirection: TextDirection.ltr,
        maxLength: PinLock.pinLength,
        inputFormatters: [
          TextInputFormatter.withFunction(
            (_, value) => value.copyWith(
              text: value.text.replaceAllMapped(
                RegExp('[۰-۹٠-٩]'),
                (match) => ((match[0]!.codeUnitAt(0) & 0xf)).toString(),
              ),
            ),
          ),
          FilteringTextInputFormatter.digitsOnly,
        ],
        validator: (value) {
          if (controller == _current && _usingBiometrics) {
            return null;
          }
          if (!PinLock.validPin(value ?? '')) {
            return copy.choose('چهار رقم وارد کنید.', 'Enter four digits.');
          }
          if (controller == _confirmation && value != _new.text) {
            return copy.choose(
              'پین‌ها یکسان نیستند.',
              'The PINs do not match.',
            );
          }
          return null;
        },
      );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          _changing
              ? copy.choose('تغییر پین', 'Change PIN')
              : copy.choose('فعال‌سازی قفل برنامه', 'Enable App Lock'),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_changing)
                _field(copy.choose('پین فعلی', 'Current PIN'), _current)
              else
                Text(
                  copy.choose(
                    'اگر پین خود را فراموش کنید و نتوانید از احراز هویت زیستی استفاده کنید، بازیابی دسترسی در برنامه ممکن نیست.',
                    'If you forget your PIN and cannot authenticate with biometrics, there is no in-app recovery.',
                  ),
                ),
              const SizedBox(height: 16),
              _field(copy.choose('پین جدید', 'New PIN'), _new),
              const SizedBox(height: 12),
              _field(
                copy.choose('تکرار پین جدید', 'Confirm PIN'),
                _confirmation,
              ),
              if (_error case final error?) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(
                  _changing
                      ? copy.choose('ذخیرهٔ پین', 'Save PIN')
                      : copy.choose('فعال‌سازی قفل', 'Enable Lock'),
                ),
              ),
              if (_changing && widget.lock.hasBiometricAuthenticator)
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => _save(biometric: true),
                  icon: const Icon(Icons.fingerprint),
                  label: Text(
                    copy.choose(
                      'ذخیره با احراز هویت زیستی',
                      'Save with biometrics',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
