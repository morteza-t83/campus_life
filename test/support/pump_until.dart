import 'package:flutter_test/flutter_test.dart';

Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String reason,
  Duration frame = const Duration(milliseconds: 50),
}) async {
  for (var attempt = 0; attempt < 200 && !condition(); attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(frame);
  }
  expect(condition(), isTrue, reason: reason);
}
