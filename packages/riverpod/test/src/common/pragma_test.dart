import 'package:riverpod/src/common/pragma.dart';
import 'package:test/test.dart';

void main() {
  test('the pragmas are those the VM knows', () {
    expect(preferInline.name, 'vm:prefer-inline');
    expect(preferInline.options, null);

    expect(notifyDebuggerOnException.name, 'vm:notify-debugger-on-exception');
    expect(notifyDebuggerOnException.options, null);
  });
}
