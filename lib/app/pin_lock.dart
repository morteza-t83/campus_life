import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../storage/pin_lock.dart';

typedef BiometricAuthenticator = Future<bool> Function(
  String reason,
  bool persian,
);

class PinLock extends ChangeNotifier {
  PinLock(this._storage, {this._authenticateBiometrically});

  static const pinLength = 4;
  final ProtectedPinStorage _storage;
  final BiometricAuthenticator? _authenticateBiometrically;
  bool _authenticating = false;
  bool _disposed = false;
  int _backgroundCount = 0;
  String? _verifier;
  bool _locked = false;
  bool _writing = false;
  DateTime? _backgroundedAt;

  // This device-only record is both the enable preference and the verifier.
  // A single write avoids leaving settings and the credential out of sync.
  Future<void> load() async {
    final record = await _storage.read();
    if (record != null && !RegExp(r'^[0-9a-f]{96}$').hasMatch(record)) {
      throw const FormatException('Invalid protected PIN record');
    }
    _verifier = record;
    _locked = enabled;
  }

  bool get enabled => _verifier != null;
  bool get locked => _locked;
  bool get backgrounded => _backgroundedAt != null;
  bool get canOpenContent => !enabled || (!locked && !backgrounded);
  bool get hasBiometricAuthenticator => _authenticateBiometrically != null;

  Future<bool> _verifyBiometrics(String reason, bool persian) async {
    final authenticate = _authenticateBiometrically;
    if (authenticate == null || _authenticating || backgrounded) return false;
    final backgroundCount = _backgroundCount;
    _authenticating = true;
    try {
      return await authenticate(reason, persian) &&
          !_disposed &&
          backgroundCount == _backgroundCount;
    } catch (_) {
      return false;
    } finally {
      _authenticating = false;
    }
  }

  Future<bool> unlockWithBiometrics(String reason, bool persian) async {
    if (!locked || !await _verifyBiometrics(reason, persian) || !locked) {
      return false;
    }
    _locked = false;
    notifyListeners();
    return true;
  }

  static final _pinPattern = RegExp('^[0-9]{$pinLength}\$');
  static bool validPin(String pin) => _pinPattern.hasMatch(pin);

  static String _digest(String salt, String pin) =>
      Hmac(sha256, ascii.encode(salt)).convert(ascii.encode(pin)).toString();

  bool _matches(String pin) {
    final record = _verifier;
    if (record == null || !validPin(pin)) return false;
    final salt = record.substring(0, 32);
    final digest = _digest(salt, pin);
    var difference = 0;
    for (var index = 0; index < digest.length; index++) {
      difference |= record.codeUnitAt(32 + index) ^ digest.codeUnitAt(index);
    }
    return difference == 0;
  }

  bool unlock(String pin) {
    if (!_matches(pin)) return false;
    _locked = false;
    notifyListeners();
    return true;
  }

  Future<bool> enable(String pin) async {
    if (enabled || _writing || !validPin(pin)) return false;
    await _save(pin);
    return true;
  }

  Future<bool> change(String current, String replacement) async {
    if (!canOpenContent ||
        _writing ||
        !_matches(current) ||
        !validPin(replacement)) {
      return false;
    }
    await _save(replacement);
    return true;
  }

  Future<bool> changeWithBiometrics(
    String replacement,
    String reason,
    bool persian,
  ) async {
    if (!enabled || !canOpenContent || _writing || !validPin(replacement)) {
      return false;
    }
    final verifier = _verifier;
    if (!await _verifyBiometrics(reason, persian) ||
        !canOpenContent ||
        _writing ||
        verifier != _verifier) {
      return false;
    }
    await _save(replacement);
    return true;
  }

  Future<void> _save(String pin) async {
    _writing = true;
    try {
      final random = Random.secure();
      final salt = List.generate(
        16,
        (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
      final verifier = salt + _digest(salt, pin);
      await _storage.write(verifier);
      _verifier = verifier;
    } finally {
      _writing = false;
    }
  }

  void background(DateTime now) {
    if (backgrounded) return;
    _backgroundCount++;
    _backgroundedAt = now;
    notifyListeners();
  }

  void resume(DateTime now) {
    final backgroundedAt = _backgroundedAt;
    _backgroundedAt = null;
    if (enabled &&
        backgroundedAt != null &&
        now.difference(backgroundedAt) > const Duration(seconds: 30)) {
      _locked = true;
    }
    if (backgroundedAt != null) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
