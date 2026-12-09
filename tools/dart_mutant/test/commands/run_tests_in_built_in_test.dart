@Tags(['process'])
@Timeout(Duration(minutes: 8))
library;

import 'dart:convert';
import 'dart:io';

import 'package:dart_mutant/dart_mutant.dart';
import 'package:dart_mutant/src/args.dart';
import 'package:dart_mutant/src/commands/run.dart';
import 'package:test/test.dart';

const _mix = '''
int mix(int a, int b, int c) {
  final first = a * 2 + b * 3 - c * 4;
  final second = (a - b) * (b + c) - (c - a) * 5;
  final third = a > b ? a + 6 : b - 7;
  return first + second * 8 - third * 9;
}

int twice(int n) => n * 2;
''';

const _mixTest = '''
import 'package:member/mix.dart';
import 'package:test/test.dart';

void main() {
  group('mix', () {
    test('one way', () => expect(mix(1, 2, 3), -79));
    test('the other way', () => expect(mix(3, 2, 1), 31));
  });
  group('twice', () {
    test('of two', () => expect(twice(2), 4));
  });
}
''';

/// The fork's own: the mutants of a member of a pub workspace built into
/// the file, with the tests in another member (`--tests-in`), and a "name"
/// in the plan. With the real `dart`, on a workspace in a temporary
/// directory.
void main() {
  late Directory dir;
  final out = <String>[];
  final err = <String>[];

  void write(String path, String content) => File('${dir.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(content);

  setUpAll(() {
    dir = Directory(
      Directory.systemTemp
          .createTempSync('dart_mutant_tests_in_')
          .resolveSymbolicLinksSync(),
    );
    write('pubspec.yaml', '''
name: tests_in_fixture
publish_to: none
environment:
  sdk: ^3.11.0
workspace:
  - member
  - checks
''');
    write('member/pubspec.yaml', '''
name: member
publish_to: none
environment:
  sdk: ^3.11.0
resolution: workspace
''');
    write('checks/pubspec.yaml', '''
name: checks
publish_to: none
environment:
  sdk: ^3.11.0
resolution: workspace
dependencies:
  member: any
dev_dependencies:
  test: ^1.27.0
''');
    write('member/lib/mix.dart', _mix);
    write('checks/test/mix_test.dart', _mixTest);
    for (final name in [null, '^mix ', '^twice ']) {
      write(
        'plan_${name?.substring(1).trim()}.json',
        jsonEncode({
          'version': 1,
          'targets': [
            {
              'file': 'lib/mix.dart',
              'tests': ['test/mix_test.dart'],
              'name': ?name,
            },
          ],
        }),
      );
    }
    // The packages are in the cache: this package depends on `test` too.
    final pubGet = Process.runSync(Platform.resolvedExecutable, [
      'pub',
      'get',
      '--offline',
    ], workingDirectory: dir.path);
    expect(pubGet.exitCode, 0, reason: '${pubGet.stdout}${pubGet.stderr}');
  });

  tearDownAll(() => dir.deleteSync(recursive: true));

  setUp(() {
    out.clear();
    err.clear();
  });

  /// The mutants of `lib/mix.dart` as `line:column Mutator: Status`, with
  /// the tests the plan of [name] names.
  Future<List<String>> mutate({required bool schemata, String? name}) async {
    final report = '${dir.path}/report.json';
    await runMutation(
      RunArgs(
        dir: '${dir.path}/member',
        testsIn: '${dir.path}/checks',
        plan: '${dir.path}/plan_${name?.substring(1).trim()}.json',
        force: true,
        jobs: 2,
        schemata: schemata,
        report: report,
        command: [Platform.resolvedExecutable, 'test'],
      ),
      Io(out: out.add, err: err.add),
      buildInFrom: 0,
    );
    expect(File('${dir.path}/member/lib/mix.dart').readAsStringSync(), _mix);
    expect(
      File('${dir.path}/checks/test/mix_test.dart').readAsStringSync(),
      _mixTest,
    );
    final decoded =
        jsonDecode(File(report).readAsStringSync()) as Map<String, Object?>;
    final file =
        (decoded['files']! as Map<String, Object?>)['lib/mix.dart']!
            as Map<String, Object?>;
    return [
      for (final mutant
          in (file['mutants']! as List).cast<Map<String, Object?>>())
        '${(mutant['location']! as Map<String, Object?>)['start']} ${mutant['mutatorName']}: '
            '${mutant['status']}',
    ];
  }

  bool builtIn(String line) =>
      line.contains('killed with the mutants built in');

  test(
    'the mutants are built in for tests in another package of the '
    'workspace, with the statuses of a start of the test runner each',
    () async {
      final together = await mutate(schemata: true);
      expect(out.where(builtIn), hasLength(1));
      expect(err.where((line) => line.contains('of its own')), isEmpty);

      out.clear();
      final oneByOne = await mutate(schemata: false);
      expect(out.where(builtIn), isEmpty);
      expect(together, oneByOne);
      expect(together.where((mutant) => mutant.endsWith('Killed')), isNotEmpty);
    },
  );

  test('with a "name" in the plan the mutants are built in as well, and '
      'only the tests of that name are run', () async {
    final all = await mutate(schemata: true);

    for (final name in ['^mix ', '^twice ']) {
      out.clear();
      final together = await mutate(schemata: true, name: name);
      expect(out.where(builtIn), hasLength(1), reason: name);

      out.clear();
      final oneByOne = await mutate(schemata: false, name: name);
      expect(together, oneByOne, reason: name);
      // Some mutants are only killed by the tests of the other name.
      expect(together, isNot(all), reason: name);
      expect(
        together.where((mutant) => mutant.endsWith('Killed')),
        isNotEmpty,
        reason: name,
      );
    }
  });
}
