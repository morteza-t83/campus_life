import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class ProtectedPinStorage {
  Future<String?> read();
  Future<void> write(String verifier);
}

class DevicePinStorage implements ProtectedPinStorage {
  const DevicePinStorage();

  static const _key = 'campus_life_pin_v1';
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String verifier) =>
      _storage.write(key: _key, value: verifier);
}
