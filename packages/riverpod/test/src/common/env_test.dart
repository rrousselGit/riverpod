import 'package:riverpod/src/common/env.dart';
import 'package:test/test.dart';

void main() {
  test('tests run in debug mode', () {
    expect(kDebugMode, true);
    expect(kReleaseMode, false);
    expect(kProfileMode, false);
  });
}
