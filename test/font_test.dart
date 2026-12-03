import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bundled Sora fonts load offline from assets', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Proves the declared font assets exist and parse — no network involved.
    for (final file in [
      'assets/fonts/Sora-Regular.ttf',
      'assets/fonts/Sora-Medium.ttf',
      'assets/fonts/Sora-SemiBold.ttf',
      'assets/fonts/Sora-Bold.ttf',
    ]) {
      final data = await rootBundle.load(file);
      expect(data.lengthInBytes, greaterThan(10000));
      final loader = FontLoader('Sora')..addFont(Future.value(data));
      await loader.load();
    }
  });
}
