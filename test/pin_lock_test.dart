import 'package:campus_life/app/pin_lock.dart';
import 'package:campus_life/storage/pin_lock.dart';
import 'package:flutter_test/flutter_test.dart';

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

void main() {
  test(
    'activation stores a verifier and a cold start requires the PIN',
    () async {
      final storage = FakePinStorage();
      final initial = await storage.open();
      expect(initial.enabled, isFalse);
      expect(initial.locked, isFalse);
      expect(await initial.enable('123'), isFalse);
      expect(await initial.enable('0123'), isTrue);
      expect(storage.record, isNot('0123'));

      final reopened = await storage.open();
      expect(reopened.locked, isTrue);
      expect(reopened.unlock('1234'), isFalse);
      expect(reopened.locked, isTrue);
      expect(reopened.unlock('0123'), isTrue);
      expect(reopened.locked, isFalse);
    },
  );

  test(
    'changing the PIN requires the current PIN and persists the replacement',
    () async {
      final storage = FakePinStorage();
      final lock = await storage.open();
      await lock.enable('0123');
      expect(await lock.change('1111', '4567'), isFalse);
      expect(await lock.change('0123', '4567'), isTrue);
      final reopened = await storage.open();
      expect(reopened.unlock('0123'), isFalse);
      expect(reopened.unlock('4567'), isTrue);
    },
  );
}
