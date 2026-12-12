import 'package:campus_life/app/pin_lock.dart';
import 'package:campus_life/storage/pin_lock.dart';

class FakePinStorage implements ProtectedPinStorage {
  String? record;

  Future<PinLock> open() async {
    final lock = PinLock(this);
    await lock.load();
    return lock;
  }

  @override
  Future<String?> read() async => record;

  @override
  Future<void> write(String value) async => record = value;
}
