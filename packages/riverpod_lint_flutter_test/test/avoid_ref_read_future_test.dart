import 'package:path/path.dart' as p;
import 'package:riverpod_lint/src/lints/avoid_ref_read_future.dart';
import 'package:test/test.dart';

import 'run_rule.dart';

void main() {
  test(
    'reports exactly the lines that the fixture ignores',
    // Resolving the fixture, which imports Flutter, is slow on a cold run.
    timeout: const Timeout.factor(4),
    () async {
      final (:unit, :diagnostics) = await runRule(
        AvoidRefReadFuture(),
        p.normalize(p.absolute('test', 'lints', 'avoid_ref_read_future.dart')),
      );

      final lines = unit.content.split('\n');
      final ignoredLines = [
        for (var i = 0; i < lines.length; i++)
          if (lines[i].trim() ==
              '// ignore: riverpod_lint/avoid_ref_read_future')
            i + 2,
      ];

      expect(ignoredLines, isNotEmpty);
      expect(
        diagnostics.map((e) => unit.lineInfo.getLocation(e.offset).lineNumber),
        ignoredLines,
      );
    },
  );
}
