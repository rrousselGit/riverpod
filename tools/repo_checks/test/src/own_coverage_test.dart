import 'dart:convert';

import 'package:repo_checks/src/own_coverage.dart';
import 'package:test/test.dart';

void main() {
  group('parseVmCoverage', () {
    test('resolves package: and file: sources, and expands ranges', () {
      final json = jsonEncode({
        'type': 'CodeCoverage',
        'coverage': [
          {
            'source': 'package:a/src/a.dart',
            'hits': [1, 2, '3-5', 0, 1, 1],
          },
          {
            'source': 'file:///repo/a/test/a_test.dart',
            'hits': [4, 1],
          },
          {
            'source': 'package:other/other.dart',
            'hits': [1, 1],
          },
          {
            'source': 'dart:core',
            'hits': [1, 1],
          },
        ],
      });

      expect(parseVmCoverage(json, {'a': '/repo/a/lib'}), {
        '/repo/a/lib/src/a.dart': {1: 3, 3: 0, 4: 0, 5: 0},
        '/repo/a/test/a_test.dart': {4: 1},
      });
    });

    test('adds up the hits of a source listed more than once', () {
      final json = jsonEncode({
        'coverage': [
          {
            'source': 'package:a/a.dart',
            'hits': [1, 1, 2, 0],
          },
          {
            'source': 'package:a/a.dart',
            'hits': [1, 2, 2, 0],
          },
        ],
      });

      expect(parseVmCoverage(json, {'a': '/a/lib'}), {
        '/a/lib/a.dart': {1: 3, 2: 0},
      });
    });

    test('reads an empty report, of a test file whose tests all skip', () {
      expect(parseVmCoverage('{}', {'a': '/a/lib'}), isEmpty);
    });

    test('rejects reports without coverage', () {
      expect(
        () => parseVmCoverage('{"type":"CodeCoverage"}', {'a': '/a/lib'}),
        throwsFormatException,
      );
      expect(
        () => parseVmCoverage('{"coverage":null}', {'a': '/a/lib'}),
        throwsFormatException,
      );
    });

    test('rejects malformed entries', () {
      expect(
        () => parseVmCoverage(
          jsonEncode({
            'coverage': [
              {'source': 'package:a/a.dart'},
            ],
          }),
          {'a': '/a/lib'},
        ),
        throwsFormatException,
      );
      expect(
        () => parseVmCoverage(
          jsonEncode({
            'coverage': [
              {
                'source': 'package:a/a.dart',
                'hits': [true, 1],
              },
            ],
          }),
          {'a': '/a/lib'},
        ),
        throwsFormatException,
      );
    });
  });

  group('parseLcov', () {
    test('resolves relative paths against the base', () {
      const lcov = '''
SF:lib/a.dart
DA:1,2
DA:2,0
LF:2
LH:1
end_of_record
SF:/abs/b.dart
DA:3,1
end_of_record
SF:../other/lib/c.dart
DA:1,0
end_of_record
''';

      expect(parseLcov(lcov, '/repo/a'), {
        '/repo/a/lib/a.dart': {1: 2, 2: 0},
        '/abs/b.dart': {3: 1},
        '/repo/other/lib/c.dart': {1: 0},
      });
    });
  });

  group('ownCoverage', () {
    test('only counts the hits of the tests of each file', () {
      final coverage = ownCoverage(
        suites: {
          '/t/a_test.dart': {
            '/l/a.dart': {1: 1, 2: 0},
            '/l/b.dart': {1: 5, 2: 5},
          },
          '/t/b_test.dart': {
            '/l/b.dart': {1: 1, 2: 0},
          },
        },
        owners: {
          '/t/a_test.dart': {'/l/a.dart'},
          '/t/b_test.dart': {'/l/b.dart'},
        },
        include: (_) => true,
      );

      expect(coverage, {
        '/l/a.dart': {1: 1, 2: 0},
        // Line 2 is only run by the test of a.dart.
        '/l/b.dart': {1: 1, 2: 0},
      });
    });

    test('keeps files that only other tests load, as not covered', () {
      final coverage = ownCoverage(
        suites: {
          '/t/a_test.dart': {
            '/l/a.dart': {1: 1},
            '/l/untested.dart': {1: 3, 4: 1},
          },
          '/t/misc_test.dart': {
            '/l/a.dart': {1: 9, 2: 9},
          },
        },
        owners: {
          '/t/a_test.dart': {'/l/a.dart'},
        },
        include: (_) => true,
      );

      expect(coverage, {
        '/l/a.dart': {1: 1, 2: 0},
        '/l/untested.dart': {1: 0, 4: 0},
      });
    });

    test('adds up the hits of every test of a file', () {
      final coverage = ownCoverage(
        suites: {
          '/t/a_test.dart': {
            '/l/a.dart': {1: 1, 2: 0},
          },
          '/t/fixtures_test.dart': {
            '/l/a.dart': {1: 0, 2: 2},
          },
        },
        owners: {
          '/t/a_test.dart': {'/l/a.dart'},
          '/t/fixtures_test.dart': {'/l/a.dart'},
        },
        include: (_) => true,
      );

      expect(coverage, {
        '/l/a.dart': {1: 1, 2: 2},
      });
    });

    test('leaves out the files that include rejects', () {
      final coverage = ownCoverage(
        suites: {
          '/t/a_test.dart': {
            '/l/a.dart': {1: 1},
            '/t/a_test.dart': {1: 1},
          },
        },
        owners: {
          '/t/a_test.dart': {'/l/a.dart'},
        },
        include: (path) => path.startsWith('/l/'),
      );

      expect(coverage, {
        '/l/a.dart': {1: 1},
      });
    });
  });

  test('formatLcov sorts files and lines', () {
    expect(
      formatLcov({
        '/b.dart': {2: 0, 1: 4},
        '/a.dart': {1: 0},
      }),
      '''
SF:/a.dart
DA:1,0
LF:1
LH:0
end_of_record
SF:/b.dart
DA:1,4
DA:2,0
LF:2
LH:1
end_of_record
''',
    );
  });
}
