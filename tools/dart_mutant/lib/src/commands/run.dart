import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../args.dart';
import '../driver.dart';
import '../flutter_batch.dart';
import '../io/analysis.dart';
import '../io/files.dart';
import '../io/lock.dart';
import '../io/process.dart';
import '../io/report_files.dart';
import '../io/work_copies.dart';
import '../json.dart';
import '../memory.dart';
import '../mutant.dart';
import '../mutation_run.dart';
import '../output.dart';
import '../parallel.dart';
import '../plan.dart';
import '../schemata.dart';
import '../shard.dart';
import '../syntax_mutators.dart';
import 'built_in.dart';
import 'flutter_batch.dart';

/// Where a run keeps what must survive it, below the package. `.dart_tool`
/// is ignored by git in every Dart project.
const stateDir = '.dart_tool/dart_mutant';

/// Where the report goes when `--report` does not say, below the package.
const defaultReport = 'reports/mutation/mutation.json';

String _inPackage(String root, String relativePath) =>
    p.joinAll([root, ...relativePath.split('/')]);

/// How many syntax mutants the file [path] of the package in [root] has,
/// for [ShardPlan]: 0 when it cannot be read.
int _syntaxMutantsIn(String root, String path) {
  try {
    return findSyntaxMutants(readText(_inPackage(root, path))).mutants.length;
  } on FileSystemException {
    return 0;
  } on FormatException {
    return 0;
  }
}

/// The `pubspec.yaml` of the package in [root], or `''` when it cannot be
/// read.
String _readOrEmpty(String root) {
  try {
    return readText(_inPackage(root, 'pubspec.yaml'));
  } on FileSystemException {
    return '';
  }
}

/// Why the package in [testRoot], which holds the tests of another one,
/// cannot be copied next to each copy of that one, or `null` when it can.
/// Its copies get a package configuration of their own, written from the
/// one in [configDirectory] (that of its workspace, for a member).
String? _testsCopyObstacle(
  String testRoot,
  String pubspec,
  String? configDirectory,
) {
  if (isWorkspaceRoot(pubspec)) {
    return 'the package with the tests is the root of a pub workspace';
  }
  final config = configDirectory == null
      ? null
      : File(p.join(configDirectory, 'package_config.json'));
  if (config == null || !config.existsSync()) {
    return 'the package with the tests has no .dart_tool/package_config.json';
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(readText(config.path));
  } on FormatException {
    return 'the .dart_tool/package_config.json of the package with the tests '
        'is not valid JSON';
  } on FileSystemException {
    return 'the .dart_tool/package_config.json of the package with the tests '
        'cannot be read';
  }
  if (asObject(decoded)?['packages'] is! List) {
    return 'the .dart_tool/package_config.json of the package with the tests '
        'lists no packages';
  }
  return null;
}

/// True when [other] is the directory [root], named by another path.
bool _samePackage(String root, String other) {
  try {
    return Directory(root).resolveSymbolicLinksSync() ==
        Directory(other).resolveSymbolicLinksSync();
  } on FileSystemException {
    return false;
  }
}

/// Why the mutants of [targets] (in [root]) cannot be run from copies when
/// one of them is in the package with the tests, [testRoot], or `null`. The
/// tests import that file from the copy of [testRoot], where no mutant is
/// written.
String? _targetWithTests(String root, String testRoot, List<Target> targets) {
  final package = Directory(root).resolveSymbolicLinksSync();
  final tests = Directory(testRoot).resolveSymbolicLinksSync();
  for (final target in targets) {
    final file = p.normalize(p.join(package, target.file));
    if (p.isWithin(tests, file)) {
      return '${target.file} is in the package with the tests';
    }
  }
  return null;
}

/// Why the package with the tests, [testRoot], cannot be copied when a
/// symbolic link in it leads into the package that is mutated, [root], or
/// `null`. The copy of the link would still lead to the package, where no
/// mutant is written.
String? _linkIntoPackage(String root, String testRoot) {
  final package = Directory(root).resolveSymbolicLinksSync();
  final pending = [Directory(testRoot)];
  while (pending.isNotEmpty) {
    for (final entity in pending.removeLast().listSync(followLinks: false)) {
      final name = p.basename(entity.path);
      if (entity is Link) {
        final String target;
        try {
          target = File(entity.path).resolveSymbolicLinksSync();
        } on FileSystemException {
          continue;
        }
        if (target == package || p.isWithin(package, target)) {
          return '${p.relative(entity.path, from: testRoot)} in the package '
              'with the tests is a link into the package';
        }
      } else if (entity is Directory && name != '.dart_tool') {
        pending.add(entity);
      }
    }
  }
  return null;
}

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) {
      return false;
    }
  }
  return true;
}

String _reason(FileSystemException error) =>
    error.osError?.message ?? error.message;

/// The files of a run below [stateDir].
class _State {
  _State(String root) : dir = _inPackage(root, stateDir);

  final String dir;

  Directory get backups => Directory(p.join(dir, 'backup'));

  /// The copy of a file as it was before the run changed it.
  File backupOf(String path) => File(_inPackage(backups.path, path));

  /// The copy of the mutant that the run put in a file last. What a killed
  /// run left behind is recognised by it.
  File placedOf(String path) => File(_inPackage(p.join(dir, 'placed'), path));

  File get incremental => File(p.join(dir, 'incremental.json'));

  /// The file whose lock keeps a second run out of the package.
  String get lock => p.join(dir, 'lock');

  /// Where the working copies of a run with more than one job are.
  String get work => p.join(dir, 'work');

  File get _staging => File(p.join(dir, 'staging'));

  /// Gives [target] the content [bytes] in one step: the content is written
  /// next to the backups and renamed over the file, so the file is never
  /// half-written, whenever the process dies.
  void put(File target, List<int> bytes) {
    _staging.parent.createSync(recursive: true);
    _staging.writeAsBytesSync(bytes, flush: true);
    _staging.renameSync(target.path);
  }

  void removeStaging() {
    if (_staging.existsSync()) {
      _staging.deleteSync();
    }
  }
}

void _delete(File file) {
  if (file.existsSync()) {
    file.deleteSync();
  }
}

/// A file while a mutant may be in it.
class _Active {
  _Active(this.path, this.file, this.original, this.backup, this.placed);

  final String path;
  final File file;
  final Uint8List original;
  final File backup;
  final File placed;

  /// What the run wrote last, when it is not [original].
  List<int>? written;
}

/// Puts back the files that a killed run (SIGKILL, power loss) left with a
/// mutant in them. Returns what could not be put back.
List<String> _recover(String root, _State state, Io io) {
  final problems = <String>[];
  state.removeStaging();
  if (!state.backups.existsSync()) {
    return problems;
  }
  for (final entity in state.backups.listSync(recursive: true)) {
    if (entity is! File) {
      continue;
    }
    final path = p
        .split(p.relative(entity.path, from: state.backups.path))
        .join('/');
    final file = File(_inPackage(root, path));
    final placed = state.placedOf(path);
    final kept =
        'The content of before that run is in $stateDir/backup/$path; '
        'delete that file when you have compared the two';
    try {
      final original = entity.readAsBytesSync();
      if (!file.existsSync()) {
        problems.add(
          '$path: an interrupted run left a backup of this file, and the file '
          'is gone. $kept',
        );
        continue;
      }
      final current = file.readAsBytesSync();
      if (_sameBytes(original, current)) {
        entity.deleteSync();
        _delete(placed);
        continue;
      }
      // Only what that run wrote itself is overwritten: anything else is
      // somebody's edit.
      if (placed.existsSync() &&
          _sameBytes(placed.readAsBytesSync(), current)) {
        state.put(File(file.resolveSymbolicLinksSync()), original);
        entity.deleteSync();
        _delete(placed);
        io.err(
          '$executable run: put back $path, which an interrupted run left with '
          'a mutant in it',
        );
        continue;
      }
      problems.add(
        '$path: an interrupted run left a mutant in this file, and the file '
        'was changed since. It was left as it is. $kept',
      );
    } on FileSystemException catch (error) {
      problems.add(
        '$path: cannot put back the file of before an interrupted run '
        '(${_reason(error)}). $kept',
      );
    }
  }
  return problems;
}

/// Takes the mutant out of [active]. Returns a message when the file is not
/// as this run left it; the backup is then kept.
String? _restore(_Active active, _State state) {
  final written = active.written;
  if (written == null) {
    return null;
  }
  final kept =
      'The content of before the run is in $stateDir/backup/${active.path}';
  try {
    final current = active.file.readAsBytesSync();
    if (_sameBytes(current, written)) {
      state.put(active.file, active.original);
      active.written = null;
      return null;
    }
    if (_sameBytes(current, active.original)) {
      active.written = null;
      return null;
    }
    return '${active.path} changed during the run. It was left as it is, '
        'possibly with a mutant in it. $kept';
  } on FileSystemException catch (error) {
    return '${active.path}: CANNOT TAKE THE MUTANT OUT (${_reason(error)}). '
        '$kept';
  }
}

JsonObject _readIncremental(_State state) {
  try {
    final decoded = jsonDecode(state.incremental.readAsStringSync());
    return asObject(asObject(decoded)?['files']) ?? {};
  } on FileSystemException {
    return {};
  } on FormatException {
    return {};
  }
}

void _writeIncremental(_State state, JsonObject files) {
  state.incremental.parent.createSync(recursive: true);
  state.incremental.writeAsStringSync(jsonEncode({'files': files}));
}

/// Writes the report of [runs] and [others] to [path], and as a page to
/// [htmlPath] when `--html` asks for one, see [writeReportFiles]. With
/// [shard] it is a part of a run, which says so in the title of the page.
String? _writeReport(
  String path,
  String? htmlPath,
  Map<String, FileRun> runs,
  JsonObject others, {
  Shard? shard,
  List<String> notTested = const [],
  Map<String, int> whole = const {},
}) => writeReportFiles(
  path,
  htmlPath,
  buildReport(
    runs,
    others: others,
    shard: shard,
    notTested: notTested,
    whole: whole,
  ),
  title: shard == null
      ? 'Mutation report'
      : 'Mutation report, shard ${shard.label}',
);

/// The files to mutate and their tests, from the plan or from the arguments.
/// The tests are looked for in [testRoot]. Throws [UsageError] when the
/// arguments name nothing that can be run, and [PlanError] when the plan
/// cannot be read or is none.
List<Target> _targetsOf(RunArgs args, String root, String testRoot) {
  final planPath = args.plan;
  if (planPath != null) {
    final String text;
    try {
      text = readText(planPath);
    } on FileSystemException catch (error) {
      throw PlanError('cannot read the plan $planPath (${_reason(error)})');
    }
    try {
      return parsePlan(text);
    } on PlanError catch (error) {
      throw PlanError('$planPath: ${error.message}');
    }
  }
  final files = <String>[];
  for (final argument in args.targets) {
    final path = normalizePath(argument);
    // `lib/[id]/page.dart` can be a file as well.
    if (isGlob(path) &&
        !(isPlainRelativePath(path) && existsExact(root, path))) {
      final List<String> matched;
      try {
        matched = dartFilesMatching(root, path);
      } on FormatException catch (error) {
        throw UsageError('"$argument" is not a glob (${error.message})');
      }
      if (matched.isEmpty) {
        throw UsageError(
          '"$argument" matches no .dart file below $root (test files are '
          'not mutated)',
        );
      }
      files.addAll(matched);
    } else if (!isPlainRelativePath(path) || !path.endsWith('.dart')) {
      throw UsageError(
        '"$argument" must be a .dart file inside the package, relative to '
        '$root',
      );
    } else {
      files.add(path);
    }
  }
  return [
    for (final file in files.toSet())
      Target(file, [
        for (final candidate in defaultTestCandidates(file))
          if (existsExact(testRoot, candidate)) candidate,
      ]),
  ];
}

/// The working copies of a run with more than one job: copies of the package
/// below [dir], made when the first file needs them and removed with the
/// run.
/// The `.dart_tool` directory of the pub workspace that the package in
/// [root] is a member of: the nearest one above it that has a package
/// configuration, as pub and the analyzer find it. `null` when there is none.
String? _workspaceConfigDirectory(String root) {
  var directory = p.dirname(p.absolute(root));
  while (true) {
    final dartTool = p.join(directory, '.dart_tool');
    if (File(p.join(dartTool, 'package_config.json')).existsSync()) {
      return dartTool;
    }
    final parent = p.dirname(directory);
    if (parent == directory) {
      return null;
    }
    directory = parent;
  }
}

class _Copies {
  _Copies(
    this.root,
    this.dir,
    this.jobs, {
    this.givenRoot,
    this.workspaceConfig,
    this.testRoot,
    this.testWorkspaceConfig,
  });

  /// The package, without symbolic links: a link in it is told from one
  /// out of it by this path.
  final String root;

  /// [root] as it was given, when that has symbolic links: the package
  /// configuration of [testRoot] can name the package by either.
  final String? givenRoot;
  final String dir;

  /// True when a copy could not be made. No file after that is tried.
  var failed = false;

  /// How many test runs are started at a time.
  final int jobs;

  /// The directory of the package configuration of the pub workspace that
  /// the package is a member of, if it is one.
  final String? workspaceConfig;

  /// The package that holds the tests, when it is another one (without
  /// symbolic links). Each copy of the package gets a copy of it next to
  /// it ([testsOf]), whose package configuration finds the package in that
  /// copy: its tests then import the mutants.
  final String? testRoot;

  /// [workspaceConfig] for [testRoot].
  final String? testWorkspaceConfig;

  /// Where the tests are run for the copy [copy]: [copy] itself, or the
  /// copy of [testRoot] next to it, in a directory of the same name (tests
  /// may look for it in their paths).
  String testsOf(String copy) {
    final testRoot = this.testRoot;
    return testRoot == null
        ? copy
        : p.join('$copy-tests', p.basename(testRoot));
  }

  final _made = <String>[];

  /// The first [count] copies, made now when they are not there yet.
  List<String> first(int count) {
    while (_made.length < count) {
      final copy = p.join(dir, '${_made.length + 1}');
      try {
        // Not into what a failed attempt left.
        removeDirectory(copy);
        _make(copy);
      } on FileSystemException {
        failed = true;
        rethrow;
      }
      _made.add(copy);
    }
    return _made.sublist(0, count);
  }

  /// Makes [copy] again, from the package as it is now.
  void refresh(String copy) {
    removeDirectory(copy);
    _make(copy);
  }

  void _make(String copy) {
    copyPackage(root, copy);
    final workspaceConfig = this.workspaceConfig;
    if (workspaceConfig != null) {
      detachFromWorkspace(root, copy, configDirectory: workspaceConfig);
    }
    final testRoot = this.testRoot;
    if (testRoot != null) {
      final tests = testsOf(copy);
      removeDirectory(p.dirname(tests));
      copyPackage(testRoot, tests);
      final movedTo = {root: copy, ?givenRoot: copy};
      final testWorkspaceConfig = this.testWorkspaceConfig;
      if (testWorkspaceConfig != null) {
        detachFromWorkspace(
          testRoot,
          tests,
          configDirectory: testWorkspaceConfig,
          movedTo: movedTo,
        );
      } else {
        reresolveCopy(testRoot, tests, movedTo: movedTo);
      }
    }
  }

  void remove() => removeDirectory(dir);
}

/// Runs the tests of [path] on its mutants [pending] (indexes into
/// [mutants]) in [workers] working copies at a time, and writes what it
/// finds into [statuses] and [milliseconds]. The package itself is not
/// written.
///
/// The run without a mutant is done in every copy that is used, at the same
/// time: it shows that the tests pass in the copy, it pays what a first run
/// in a new copy costs, and it is measured under the load the mutants will
/// run under. The slowest of them gives the time limit.
///
/// A mutant that runs into the limit is run once more when the others are
/// done, alone: only one that does not end then either is a `Timeout`.
///
/// The same goes for memory: the run without a mutant that held the most
/// gives the limit ([memoryLimitOf]), a test run that holds more is ended
/// at once, and its mutant is run once more, alone. One that is ended then
/// as well is a `Timeout`, and its entry of [reasons] says why.
///
/// Returns `aborted` when the whole run has to stop, and `inPlace` (why)
/// when the tests do not pass in a copy: the file is then for the run in
/// place, which says whether they pass in the package.
Future<({String? aborted, String? inPlace})> _runInCopies({
  required _Copies copies,
  required int workers,
  required String root,
  required String testRoot,
  required String path,
  required Uint8List original,
  required String source,
  required List<String> tests,
  required List<String> run,
  required String shown,
  required List<Mutant> mutants,
  required List<int> pending,
  required List<String?> statuses,
  required List<String?> reasons,
  required List<int> milliseconds,
  required Duration Function(Duration baseline) limitOf,
  required int Function(int baseline) memoryLimitOf,
  required SignalWatch signals,
  required Io io,
}) async {
  const done = (aborted: null, inPlace: null);
  final List<String> used;
  try {
    used = copies.first(workers);
    // The copies are as old as the run: the file and its tests are taken
    // from the package as they are now.
    for (final copy in used) {
      for (final (index, name) in [path, ...tests].indexed) {
        final bytes = index == 0
            ? original
            : File(_inPackage(testRoot, name)).readAsBytesSync();
        final target = File(
          _inPackage(index == 0 ? copy : copies.testsOf(copy), name),
        );
        if (!target.existsSync() ||
            !_sameBytes(target.readAsBytesSync(), bytes)) {
          target.parent.createSync(recursive: true);
          target.writeAsBytesSync(bytes, flush: true);
        }
      }
    }
  } on FileSystemException catch (error) {
    return (
      aborted: null,
      inPlace: copies.failed
          ? 'and the files after it are not run from working copies: the '
                'package cannot be copied (${_reason(error)}: ${error.path})'
          : 'cannot be put into a working copy (${_reason(error)}: '
                '${error.path})',
    );
  }

  final baselines = await Future.wait([
    for (final copy in used)
      () async {
        final watch = Stopwatch()..start();
        final memory = MemoryWatch();
        final result = await runCommand(
          run,
          workingDirectory: copies.testsOf(copy),
          capture: true,
          signals: signals,
          timeout: baselineLimit,
          memory: memory,
        );
        return (result: result, elapsed: watch.elapsed, held: memory.peak);
      }(),
  ]);
  if (signals.signal != null) {
    return done;
  }
  var slowest = Duration.zero;
  var most = 0;
  for (final (:result, :elapsed, :held) in baselines) {
    if (result.exitCode == null && !result.timedOut) {
      return (
        aborted: 'cannot start "$shown" (${result.startError})',
        inPlace: null,
      );
    }
    if (result.exitCode != 0) {
      return (
        aborted: null,
        inPlace: result.timedOut
            ? 'has tests that did not end in a working copy'
            : 'has tests that fail in a working copy '
                  '(exit ${result.exitCode})',
      );
    }
    if (elapsed > slowest) {
      slowest = elapsed;
    }
    if (held > most) {
      most = held;
    }
  }
  final limit = limitOf(slowest);
  final memoryLimit = memoryLimitOf(most);

  String? aborted;
  final limited = <int>[];
  // Those of them that were ended for the memory they held.
  final heavy = <int>{};

  /// The test run on the mutant [index] in [copy]. `null` when the run was
  /// interrupted or the whole run has to stop.
  Future<CommandResult?> onMutant(int index, String copy) async {
    final target = File(_inPackage(copy, path));
    final watch = Stopwatch()..start();
    final CommandResult result;
    try {
      try {
        target.writeAsBytesSync(
          utf8.encode(mutants[index].applyTo(source)),
          flush: true,
        );
        result = await runCommand(
          run,
          workingDirectory: copies.testsOf(copy),
          capture: true,
          signals: signals,
          timeout: limit,
          memory: MemoryWatch(limit: () => memoryLimit),
        );
      } finally {
        // The next file of the run may import this one.
        target.writeAsBytesSync(original, flush: true);
      }
    } on FileSystemException catch (error) {
      aborted ??=
          '$path: cannot write the mutant into a working copy '
          '(${_reason(error)})';
      return null;
    }
    if (result.signal != null || signals.signal != null) {
      return null;
    }
    if (result.exitCode == null && !result.limited) {
      aborted ??= 'cannot start "$shown" (${result.startError})';
      return null;
    }
    milliseconds[index] = watch.elapsedMilliseconds;
    return result;
  }

  var next = 0;
  Future<void> worker(String copy) async {
    while (next < pending.length && aborted == null && signals.signal == null) {
      final index = pending[next++];
      final result = await onMutant(index, copy);
      if (result == null) {
        return;
      }
      if (result.limited) {
        limited.add(index);
        if (result.overMemory) {
          heavy.add(index);
        }
      } else {
        statuses[index] = classifyRun(
          exitCode: result.exitCode,
          output: result.output,
          timedOut: false,
        );
      }
    }
  }

  await Future.wait([for (final copy in used) worker(copy)]);
  if (signals.signal != null || aborted != null) {
    return (aborted: aborted, inPlace: null);
  }

  // The limit was measured with the other runs going, but the load of the
  // machine is not ours alone. A mutant only is a Timeout when it does not
  // end with the copies to itself either. One that held too much memory is
  // treated the same way: a second measurement, not a verdict at the first.
  var confirmed = 0;
  var confirmedHeavy = 0;
  for (final index in limited..sort()) {
    final result = await onMutant(index, used.first);
    if (result == null) {
      return (aborted: aborted, inPlace: null);
    }
    statuses[index] = classifyRun(
      exitCode: result.exitCode,
      output: result.output,
      timedOut: result.limited,
    );
    if (result.overMemory) {
      reasons[index] = overMemoryReason(memoryLimit);
    }
    if (result.limited) {
      heavy.contains(index) ? confirmedHeavy++ : confirmed++;
    }
  }
  if (limited.length > heavy.length) {
    io.out(
      '  $path: ${limited.length - heavy.length} mutant(s) did not end '
      'within ${limit.inSeconds}s and were run again alone: $confirmed did '
      'not end then either (Timeout)',
    );
  }
  if (heavy.isNotEmpty) {
    io.out(
      '  $path: ${heavy.length} mutant(s) used more than '
      '${megabytes(memoryLimit)} MB of memory, were ended and run again '
      'alone: $confirmedHeavy reached a limit then as well (Timeout)',
    );
  }
  return done;
}

/// Mutation test of the files of a plan, or of the files given as
/// arguments. For each file: the mutants are made from its syntax tree and
/// from its resolved types, the analyzer is asked which of them compile,
/// each of those is put in the file, and the tests of the file are run on
/// it.
///
/// With more than one job (`--jobs`) the mutants are put into copies of the
/// package below [stateDir], several at a time, and the package is not
/// written. With one job, and for what cannot be run from a copy, the files
/// are changed in place, one mutant at a time, and put back after every
/// mutant, on an error and on SIGINT / SIGTERM / SIGHUP. What a killed run
/// leaves behind is put back, or removed, by the next run.
///
/// One run at a time has a package: a second one returns 1 before it
/// changes anything.
///
/// A file whose source, tests, test command and tool version are those of
/// an earlier run is not run again unless `--force` is given.
///
/// [limitOf] gives the time the test run of one mutant may take, from the
/// time of the run without a mutant, and [memoryLimitOf] the memory it may
/// hold, from what the run without a mutant held. They are parameters for
/// the tests of this package only; the command line always uses
/// [processLimit] and [memoryLimit]. So is [buildInFrom], the number of
/// mutants from which those of a file are built into it: the command line
/// always uses [mutantsToBuildIn].
///
/// Returns the exit code: 0 when no mutant survived, 1 when one did or a
/// file could not be mutation tested, 130 / 143 / 129 when interrupted.
/// Throws [UsageError] for wrong usage and [PlanError] for a plan that
/// cannot be used, before anything is changed.
Future<int> runMutation(
  RunArgs args,
  Io io, {
  Duration Function(Duration baseline) limitOf = processLimit,
  int Function(int baseline) memoryLimitOf = memoryLimit,
  int buildInFrom = mutantsToBuildIn,
}) async {
  if (!Directory(args.dir).existsSync()) {
    throw UsageError('--dir ${args.dir} is not a directory');
  }
  final root = p.normalize(p.absolute(args.dir));
  final testsIn = args.testsIn;
  if (testsIn != null && !Directory(testsIn).existsSync()) {
    throw UsageError('--tests-in $testsIn is not a directory');
  }
  // Where the tests are, and where the test command is started: the
  // package itself when --tests-in names it, by any path.
  final testRoot = testsIn == null || _samePackage(root, testsIn)
      ? root
      : p.normalize(p.absolute(testsIn));
  final targets = _targetsOf(args, root, testRoot);
  final selection = selectTargets([
    for (final target in targets) target.file,
  ], args.only);
  if (selection.unknown.isNotEmpty) {
    throw UsageError(
      '--only ${selection.unknown.join(', ')}: not a file of this run',
    );
  }
  final selected = selection.selected;

  final reportPath = args.report ?? _inPackage(root, defaultReport);
  final htmlPath = args.html;
  final oldReport = checkReportTargets(reportPath, htmlPath);
  final state = _State(root);
  // Before anything is written: a second run in the package would take the
  // mutant of the first for what a killed run left behind.
  final RunLock lock;
  try {
    lock = RunLock.acquire(state.lock);
  } on LockHeld catch (held) {
    io.err(
      '$executable run: another $executable run is at work in this package'
      '${held.pid == null ? '' : ' (pid ${held.pid}'
                '${held.started == null ? '' : ', started ${held.started}'})'}'
      '. Nothing was run or changed; run again when it has ended '
      '(the lock is $stateDir/lock)',
    );
    return 1;
  }
  try {
    return await _locked(
      args,
      io,
      root: root,
      testRoot: testRoot,
      state: state,
      targets: targets,
      selected: selected,
      reportPath: reportPath,
      htmlPath: htmlPath,
      oldReport: oldReport,
      limitOf: limitOf,
      memoryLimitOf: memoryLimitOf,
      buildInFrom: buildInFrom,
    );
  } finally {
    lock.release();
  }
}

/// [runMutation] from the point where the run has the package to itself.
Future<int> _locked(
  RunArgs args,
  Io io, {
  required String root,
  required String testRoot,
  required _State state,
  required List<Target> targets,
  required List<String> selected,
  required String reportPath,
  required String? htmlPath,
  required String? oldReport,
  required Duration Function(Duration baseline) limitOf,
  required int Function(int baseline) memoryLimitOf,
  required int buildInFrom,
}) async {
  // A report of an earlier run must not be read as the result of this one
  // if this one writes none. With --only that holds for the files of this
  // run; what the report says about the others is kept.
  // A part of a run (--shard) keeps nothing: it is put together with the
  // other parts of the same run, not with an earlier one.
  // For what the run says about dividing it, at the end.
  final whole = Stopwatch()..start();
  var tested = 0;
  final shard = args.shard;
  final others = args.only.isEmpty || shard != null
      ? const <String, Object?>{}
      : otherReportFiles(oldReport, selected);
  // The page of `--html` goes the way of the report.
  if (others.isNotEmpty) {
    _writeReport(reportPath, htmlPath, const {}, others);
  } else {
    if (oldReport != null) {
      File(reportPath).deleteSync();
    }
    if (htmlPath != null) {
      _delete(File(htmlPath));
    }
  }

  // Before anything is run: what a killed run left behind.
  removeDirectory(state.work);
  final leftovers = _recover(root, state, io);
  if (leftovers.isNotEmpty) {
    for (final problem in leftovers) {
      io.err('$executable run: $problem');
    }
    io.err('$executable run: FAILED (nothing was run)');
    return 1;
  }

  var flutter = false;
  var pubspec = '';
  try {
    pubspec = readText(_inPackage(root, 'pubspec.yaml'));
    // The test command is the one of the package that holds the tests.
    flutter = usesFlutter(
      testRoot == root
          ? pubspec
          : readText(_inPackage(testRoot, 'pubspec.yaml')),
    );
  } on FileSystemException {
    // No pubspec: `dart test` says what is wrong.
  }
  var jobs = args.jobs ?? defaultJobs(Platform.numberOfProcessors);
  // A member of a pub workspace has the configuration of the workspace,
  // above it.
  final configDirectory = isWorkspaceMember(pubspec)
      ? _workspaceConfigDirectory(root)
      : _inPackage(root, '.dart_tool');
  String? packageConfig;
  try {
    if (configDirectory != null) {
      packageConfig = readText(p.join(configDirectory, 'package_config.json'));
    }
  } on FileSystemException {
    // The obstacle below.
  }
  final command = testCommandFor(flutter: flutter, override: args.command);
  final shown = command.join(' ');
  // What it takes to run the tests of a file as a program of their own,
  // once per built-in mutant: `package:test`, `package:test_api` and
  // `package:test_core` in the package, and a test command of the form
  // `dart test`. A package that lacks one of them (a Flutter package: its
  // tests need `flutter test`) is run one by one, as with --one-by-one.
  final testLibrary = testLibraryOf(packageConfig);
  // `flutter test` ends in `test` as well, and starts no Dart program.
  final dart = isFlutterTest(command) ? null : dartOf(command);
  // With the mutants built in, every test run is in a working copy, also
  // when they are run one at a time.
  var schemata =
      (args.schemata ?? schemataByDefault) &&
      testLibrary != null &&
      dart != null;
  if (schemata) {
    String? config;
    try {
      config = readText(_inPackage(root, 'dart_test.yaml'));
    } on FileSystemException {
      // None: nothing that only the test runner would read.
    }
    final obstacle = configObstacle(config);
    if (obstacle != null) {
      io.err(
        '$executable run: the package $obstacle; each mutant gets a start '
        'of the test runner of its own',
      );
      schemata = false;
    }
  }
  // The mutants of a Flutter package are built in as well, and run by one
  // start of `flutter test` for many of them: a test file per mutant, each
  // in the process the test runner gives every test file.
  final flutterTestLibrary = flutterTestLibraryOf(packageConfig);
  final flutterCommand = flutterOf(command);
  var batch =
      (args.schemata ?? schemataByDefault) &&
      !schemata &&
      flutterTestLibrary != null &&
      flutterCommand != null;
  // The tests of another package import the package through the package
  // configuration of that one: with several jobs, each copy of the package
  // gets a copy of that package too, which imports it.
  final testPubspec = testRoot == root ? pubspec : _readOrEmpty(testRoot);
  final testConfigDirectory = testRoot == root
      ? configDirectory
      : isWorkspaceMember(testPubspec)
      ? _workspaceConfigDirectory(testRoot)
      : _inPackage(testRoot, '.dart_tool');
  if (testRoot != root) {
    io.err(
      '$executable run: the tests are in another package (--tests-in), so '
      'each mutant gets a start of the test runner of its own'
      '${jobs > 1 ? '' : ', in place'}',
    );
    schemata = false;
    batch = false;
  }
  final resolvedRoot = Directory(root).resolveSymbolicLinksSync();
  if (jobs > 1 || schemata || batch) {
    final obstacle =
        copyObstacle(
          root: root,
          resolvedRoot: resolvedRoot,
          pubspec: pubspec,
          packageConfig: packageConfig,
        ) ??
        (testRoot == root
            ? null
            : _testsCopyObstacle(testRoot, testPubspec, testConfigDirectory) ??
                  _targetWithTests(root, testRoot, targets) ??
                  _linkIntoPackage(root, testRoot));
    if (obstacle != null) {
      io.err(
        '$executable run: $obstacle, so it cannot be run from working copies. '
        'The mutants are run one at a time, in place (--jobs 1)'
        '${schemata || batch ? ', each with a start of the test runner of its own' : ''}',
      );
      jobs = 1;
      schemata = false;
      batch = false;
    }
  }
  final copies = jobs > 1 || schemata || batch
      ? _Copies(
          resolvedRoot,
          state.work,
          jobs,
          givenRoot: resolvedRoot == root ? null : root,
          workspaceConfig: isWorkspaceMember(pubspec)
              ? Directory(configDirectory!).resolveSymbolicLinksSync()
              : null,
          testRoot: testRoot == root
              ? null
              : Directory(testRoot).resolveSymbolicLinksSync(),
          testWorkspaceConfig:
              testRoot != root && isWorkspaceMember(testPubspec)
              ? Directory(testConfigDirectory!).resolveSymbolicLinksSync()
              : null,
        )
      : null;
  // True once a file of the package was written by this run.
  var inPlace = false;
  // With --force nothing of the last run is reused for the files of this
  // run; what it found for the others stays in the file.
  final carried = carriedResults(
    _readIncremental(state),
    force: args.force,
    targets: selected,
  );
  if (args.force) {
    // Now, not after the first file: a run that is stopped before it has a
    // result must not leave the old one to be reused.
    _writeIncremental(state, carried);
  }
  final kept = <String, Object?>{};
  // From how many mutants those of a file are built in.
  final from = batch && buildInFrom > mutantsToBatch
      ? mutantsToBatch
      : buildInFrom;

  // Which part runs the mutants of each file.
  final plan = shard == null
      ? null
      : ShardPlan(shard, {
          for (final target in targets)
            if (selected.contains(target.file))
              target.file: _syntaxMutantsIn(root, target.file),
        });

  final runs = <String, FileRun>{};
  final failures = <String, String>{};
  String? aborted;
  PackageAnalysis? analysis;

  // From here on a signal no longer ends the process: it ends the test run,
  // and the code below puts the file back.
  final signals = SignalWatch();
  try {
    for (final target in targets) {
      final path = target.file;
      if (!selected.contains(path)) {
        continue;
      }
      if (signals.signal != null || aborted != null) {
        break;
      }
      if (!existsExact(root, path)) {
        failures[path] = 'file not found (the check is case-sensitive)';
        continue;
      }
      if (target.tests.isEmpty) {
        failures[path] = args.plan != null
            ? 'the plan lists no test for this file'
            : 'no test found (looked for '
                  '${defaultTestCandidates(path).join(', ')}). Name the '
                  'tests in a plan (--plan) when they are somewhere else';
        continue;
      }
      final missing = [
        for (final test in target.tests)
          if (!existsExact(testRoot, test)) test,
      ];
      if (missing.isNotEmpty) {
        failures[path] =
            'test file not found: ${missing.join(', ')} (the check is '
            'case-sensitive)';
        continue;
      }

      final File file;
      final Uint8List original;
      final String source;
      final Map<String, String> testTexts;
      try {
        file = File(File(_inPackage(root, path)).resolveSymbolicLinksSync());
        original = file.readAsBytesSync();
        testTexts = {
          for (final test in target.tests)
            test: readText(_inPackage(testRoot, test)),
        };
      } on FileSystemException catch (error) {
        failures[path] = 'cannot read the file or its test (${_reason(error)})';
        continue;
      }
      try {
        // The decoder drops a byte order mark; the file keeps it.
        final text = utf8.decode(original);
        source = hasByteOrderMark(original) && !text.startsWith('﻿')
            ? '﻿$text'
            : text;
      } on FormatException {
        failures[path] = 'is not valid UTF-8, so it cannot be written back';
        continue;
      }

      // With a name in the plan, only the tests of that name.
      final name = target.name;
      final ownCommand = name == null ? command : [...command, '--name=$name'];
      final input = FileInput(
        source: source,
        tests: testTexts,
        command: ownCommand,
        sharedStart: schemata || batch,
      );
      final watch = Stopwatch()..start();
      final List<Mutant> mutants;
      final List<String?> statuses;
      final List<String?> reasons;
      // The mutants of the file built into it, when that is asked for and
      // can be done, or else why it is not done.
      BuiltIn? built;
      String? notBuilt;
      // How many mutants there are to run, when that is too few to build
      // them in.
      int? few;
      bool isOwn(int index) => plan == null || plan.has(path, index);
      final reusable = reusableResults(carried[path], input);
      // How many mutants of the last run this one found not to compile.
      var refusedNow = 0;
      if (reusable != null) {
        mutants = [for (final result in reusable) result.mutant];
        statuses = [for (final result in reusable) result.status];
        reasons = [for (final result in reusable) result.reason];
        // A mutant that the last run left to another part was not compiled
        // by it: those of this run are, before their tests run.
        final unchecked = [
          for (final (index, status) in statuses.indexed)
            if (status == notRun && isOwn(index)) index,
        ];
        if (unchecked.isNotEmpty) {
          try {
            analysis ??= PackageAnalysis.open(root);
          } on AnalysisUnavailable catch (error) {
            aborted = error.message;
            break;
          }
          try {
            await analysis.typedMutantsOf(path, source);
            for (final index in unchecked) {
              if (signals.signal != null) {
                break;
              }
              final reason = await analysis.compileErrorOf(
                path,
                mutants[index].applyTo(source),
              );
              statuses[index] = reason == null ? null : compileError;
              reasons[index] = reason;
              if (reason != null) {
                refusedNow++;
              }
            }
            await analysis.release(path);
          } catch (error) {
            failures[path] =
                'cannot be analyzed (${'$error'.split('\n').first})';
            continue;
          }
        }
      } else {
        final syntax = findSyntaxMutants(source);
        if (syntax.syntaxErrors) {
          failures[path] = 'cannot be read as Dart (syntax error)';
          continue;
        }
        try {
          analysis ??= PackageAnalysis.open(root);
        } on AnalysisUnavailable catch (error) {
          aborted = error.message;
          break;
        }
        try {
          mutants = numbered(
            source,
            syntax.mutants,
            await analysis.typedMutantsOf(path, source),
          );
          // Before a test is run: a mutant that does not compile costs a
          // few milliseconds here and a second or more in a test run.
          // With --shard only the mutants of this part: the other parts
          // check theirs.
          reasons = List.filled(mutants.length, null);
          var checked = true;
          for (final (index, mutant) in mutants.indexed) {
            if (signals.signal != null) {
              checked = false;
              break;
            }
            if (isOwn(index)) {
              reasons[index] = await analysis.compileErrorOf(
                path,
                mutant.applyTo(source),
              );
            }
          }
          // With --shard only the mutants of this part are built in.
          final compiling = [
            for (final (index, reason) in reasons.indexed)
              if (reason == null && isOwn(index)) index,
          ];
          if ((schemata || batch) && compiling.isNotEmpty && checked) {
            if (!paysToBuildIn(compiling.length, from: from)) {
              // Before they are built in: that is part of what is saved.
              few = compiling.length;
            } else {
              notBuilt =
                  (name == null
                      ? null
                      : 'has a "name" in the plan, which only the test '
                            'runner reads') ??
                  fileObstacle(source) ??
                  targetObstacle(source) ??
                  (batch
                      ? wrapperObstacle(
                          testTexts,
                          exists: (path) => existsExact(root, path),
                        )
                      : testsObstacle(testTexts));
              if (notBuilt == null) {
                try {
                  built = await buildIn(
                    analysis,
                    path,
                    source,
                    mutants,
                    compiling,
                    stopped: () => signals.signal != null,
                  );
                } on AnalysisUnavailable catch (error) {
                  notBuilt = 'cannot be analyzed that way (${error.message})';
                }
              }
            }
          }
          await analysis.release(path);
          // Nothing is in the file yet: an analyzer that gives up on this
          // file (it is excluded from every context, say) fails the file,
          // not the run.
        } catch (error) {
          failures[path] = 'cannot be analyzed (${'$error'.split('\n').first})';
          continue;
        }
        if (signals.signal != null) {
          break;
        }
        statuses = [
          for (final reason in reasons) reason == null ? null : compileError,
        ];
      }
      if (signals.signal != null) {
        break;
      }

      final milliseconds = List<int>.filled(mutants.length, 0);
      // With --shard the other mutants are left to the other parts.
      final own = [
        for (var index = 0; index < mutants.length; index++)
          if (isOwn(index)) index,
      ];
      var pending = [
        for (final index in own)
          if (statuses[index] == null) index,
      ];
      final reused = reusable == null
          ? 0
          : own.length - pending.length - refusedNow;
      tested += pending.length;

      var remaining = pending;
      var announced = false;
      if (pending.isNotEmpty && copies != null && !copies.failed) {
        // A file behind a symbolic link is written where the link points
        // to: in a copy that could be the package's own file.
        final plain = p.join(copies.root, p.joinAll(path.split('/')));
        String? instead = file.path == plain
            ? null
            : 'is behind a symbolic link';
        if (instead == null && notBuilt != null) {
          io.err(
            '$executable run: $path $notBuilt; each of its mutants gets a '
            'start of the test runner of its own',
          );
        }
        if (instead == null && few != null) {
          io.out(
            '  $path: $few mutant(s) to run, fewer than $from: not '
            'built in, a start of the test runner for each',
          );
        }
        final refused = own
            .where((index) => statuses[index] == compileError)
            .length;
        var said = reusable != null || refused == 0;
        // The mutants a driver reported as killed, while that is believed.
        var fromDriver = const <int>[];
        if (instead == null && built != null && built.ids.isEmpty) {
          io.out(
            '  $path: none of its ${built.left.length} mutant(s) that '
            'compile can be built in (${built.reasons})',
          );
        }
        if (instead == null && built != null && built.ids.isNotEmpty) {
          // In every working copy the tests are compiled and run without
          // a mutant before the first mutant and after the last: more
          // copies only pay when each has enough to do.
          final drivers = batch
              ? startsFor(mutants: built.ids.length, jobs: copies.jobs)
              : driversFor(mutants: built.ids.length, jobs: copies.jobs);
          List<String>? used;
          try {
            used = copies.first(drivers);
          } on FileSystemException {
            // The run from working copies below says so.
          }
          if (used != null) {
            io.out(
              '  $path: ${built.ids.length} of ${mutants.length} mutant(s) '
              'built in, each run by '
              '${batch ? 'a test file of its own, in one start of '
                        '"${flutterCommand!.join(' ')} --concurrency=1 '
                        '<a test file per mutant>"' : 'a process of its own, with '
                        '"${dart!.join(' ')} <the tests, compiled once> '
                        '<mutant>"'}'
              '${drivers == 1 ? '' : ', $drivers at a time'}'
              '${said ? '' : ' ($refused do not compile)'}',
            );
            said = true;
            announced = true;
            // Whichever is shorter: a mutant that is ended there gets a
            // start of the test runner of its own anyway.
            Duration shorter(Duration baseline) {
              final usual = limitOf(baseline);
              final short = driverLimit(baseline);
              return short < usual ? short : usual;
            }

            final outcome = batch
                ? await runFlutterBatch(
                    copies: used,
                    root: root,
                    path: path,
                    original: original,
                    content: built.content,
                    guardAt: built.guardAt,
                    ids: built.ids,
                    test: target.tests.single,
                    command: flutterCommand!,
                    testLibrary: flutterTestLibrary!,
                    package: packageNameOf(pubspec),
                    config: testConfigOf(
                      target.tests.single,
                      exists: (path) => existsExact(root, path),
                    ).config,
                    limitOf: shorter,
                    memoryLimitOf: memoryLimitOf,
                    signals: signals,
                    refresh: copies.refresh,
                  )
                : await runBuiltIn(
                    copies: used,
                    root: root,
                    path: path,
                    original: original,
                    content: built.content,
                    guardAt: built.guardAt,
                    ids: built.ids,
                    tests: target.tests,
                    dart: dart!,
                    testLibrary: testLibrary!,
                    package: packageNameOf(pubspec),
                    limitOf: shorter,
                    memoryLimitOf: memoryLimitOf,
                    signals: signals,
                  );
            if (outcome.aborted != null) {
              aborted = outcome.aborted;
            }
            if (signals.signal != null || aborted != null) {
              break;
            }
            if (outcome.failure != null) {
              io.err(
                '$executable run: $path: ${outcome.failure}; each of its '
                'mutants gets a start of the test runner of its own',
              );
            } else {
              fromDriver = outcome.killed.keys.toList();
              for (final MapEntry(key: id, value: took)
                  in outcome.killed.entries) {
                statuses[id] = killed;
                milliseconds[id] = took;
              }
              final left = built.left.length;
              final unsettled = built.ids.length - outcome.killed.length;
              io.out(
                '  $path: ${outcome.killed.length} killed with the mutants '
                'built in'
                '${left == 0 ? '' : '; $left cannot be built in '
                          '(${built.reasons})'}'
                '${unsettled == 0 ? '' : '; $unsettled not killed that way '
                          'get a start of their own'}'
                '${outcome.unended == 0 ? '' : '; ${outcome.unended} of '
                          'them did not end, and were ended'}'
                '${outcome.heavy == 0 ? '' : '; ${outcome.heavy} of them '
                          'used too much memory, and were ended'}'
                '${outcome.dirty == 0 ? '' : '; ${outcome.dirty} of them '
                          'were not run for a file the tests before them '
                          'left or changed in the working copy'}',
              );
            }
            var left = [
              for (final index in pending)
                if (statuses[index] == null) index,
            ];
            if (left.isEmpty) {
              // No mutant is left for a run of its own, so the tests have
              // not been run the usual way at all: once, without a mutant.
              // Test files that only pass in one process together pass in
              // the driver, and are no tests to judge a mutant by.
              final usual = await runCommand(
                mutantCommand(ownCommand, target.tests),
                workingDirectory: used.first,
                capture: true,
                signals: signals,
                timeout: baselineLimit,
              );
              if (signals.signal != null) {
                break;
              }
              if (usual.exitCode != 0) {
                for (final id in fromDriver) {
                  statuses[id] = null;
                  milliseconds[id] = 0;
                }
                fromDriver = const [];
                left = pending;
                io.err(
                  '$executable run: $path: the tests do not pass with a start '
                  'of the test runner of their own in a working copy; nothing '
                  'of the mutants that were built in is used',
                );
              }
            }
            pending = left;
            remaining = pending;
          }
        }
        if (instead == null && pending.isNotEmpty) {
          final workers = pending.length < copies.jobs
              ? pending.length
              : copies.jobs;
          final run = mutantCommand(ownCommand, target.tests);
          io.out(
            '  $path: ${pending.length} of ${mutants.length} mutant(s) with '
            '"${run.join(' ')}", $workers at a time'
            '${said ? '' : ' ($refused do not compile)'}',
          );
          announced = true;
          final outcome = await _runInCopies(
            copies: copies,
            workers: workers,
            root: root,
            testRoot: testRoot,
            path: path,
            original: original,
            source: source,
            tests: target.tests,
            run: run,
            shown: shown,
            mutants: mutants,
            pending: pending,
            statuses: statuses,
            reasons: reasons,
            milliseconds: milliseconds,
            limitOf: limitOf,
            memoryLimitOf: memoryLimitOf,
            signals: signals,
            io: io,
          );
          if (outcome.aborted != null) {
            aborted = outcome.aborted;
          }
          if (signals.signal != null || aborted != null) {
            break;
          }
          instead = outcome.inPlace;
          if (instead != null && fromDriver.isNotEmpty) {
            // The tests do not pass the usual way in a copy, where the
            // driver ran: what it reported is measured again as well.
            for (final id in fromDriver) {
              statuses[id] = null;
              milliseconds[id] = 0;
            }
            pending = [
              for (final index in own)
                if (statuses[index] == null) index,
            ];
            remaining = pending;
          }
        }
        if (instead == null) {
          remaining = const [];
        } else {
          io.err(
            '$executable run: $path $instead; its mutants are run one at a '
            'time, in place',
          );
        }
      }

      if (remaining.isNotEmpty) {
        inPlace = true;
        final run = mutantCommand(ownCommand, target.tests);
        final refused = own
            .where((index) => statuses[index] == compileError)
            .length;
        if (!announced) {
          io.out(
            '  $path: ${pending.length} of ${mutants.length} mutant(s) with '
            '"${run.join(' ')}"'
            '${reusable != null || refused == 0 ? '' : ' ($refused do not compile)'}',
          );
        }
        final baselineWatch = Stopwatch()..start();
        final baselineMemory = MemoryWatch();
        final baseline = await runCommand(
          run,
          workingDirectory: testRoot,
          capture: true,
          signals: signals,
          timeout: baselineLimit,
          memory: baselineMemory,
        );
        if (baseline.signal != null) {
          break;
        }
        if (baseline.exitCode == null && !baseline.timedOut) {
          aborted = 'cannot start "$shown" (${baseline.startError})';
          break;
        }
        if (baseline.exitCode != 0) {
          failures[path] = baseline.timedOut
              ? 'the tests did not end within '
                    '${baselineLimit.inMinutes} minutes without a mutant. '
                    'Nothing was measured'
              : 'the tests fail without a mutant (exit ${baseline.exitCode}; '
                    'a test gets ${perTestTimeoutSeconds}s). '
                    'Nothing was measured';
          final tail = tailOf(baseline.output);
          if (tail.trim().isNotEmpty) {
            io.err(tail);
          }
          continue;
        }
        final limit = limitOf(baselineWatch.elapsed);
        final memoryLimit = memoryLimitOf(baselineMemory.peak);
        var heavy = 0;

        final active = _Active(
          path,
          file,
          original,
          state.backupOf(path),
          state.placedOf(path),
        );
        try {
          try {
            // The run without a mutant took a while: the file may have been
            // saved since it was read.
            if (!_sameBytes(file.readAsBytesSync(), original)) {
              aborted =
                  '$path changed while its tests ran. Nothing was written '
                  'to it; run again';
            }
            // In one step, like the mutants: a backup that is half-written
            // would be taken for the file of before the run.
            active.backup.parent.createSync(recursive: true);
            state.put(active.backup, original);
            active.placed.parent.createSync(recursive: true);
            for (final index in aborted == null ? pending : const <int>[]) {
              final mutantWatch = Stopwatch()..start();
              final bytes = utf8.encode(mutants[index].applyTo(source));
              // First the note of what is about to be in the file, then
              // the file: a run that is killed in between leaves the file
              // as it was.
              active.placed.writeAsBytesSync(bytes, flush: true);
              active.written = bytes;
              state.put(file, bytes);
              final result = await runCommand(
                run,
                workingDirectory: testRoot,
                capture: true,
                signals: signals,
                timeout: limit,
                memory: MemoryWatch(limit: () => memoryLimit),
              );
              final problem = _restore(active, state);
              if (problem != null) {
                aborted = problem;
                break;
              }
              if (result.signal != null || signals.signal != null) {
                break;
              }
              if (result.exitCode == null && !result.limited) {
                aborted = 'cannot start "$shown" (${result.startError})';
                break;
              }
              statuses[index] = classifyRun(
                exitCode: result.exitCode,
                output: result.output,
                timedOut: result.limited,
              );
              if (result.overMemory) {
                reasons[index] = overMemoryReason(memoryLimit);
                heavy++;
              }
              milliseconds[index] = mutantWatch.elapsedMilliseconds;
            }
          } finally {
            // Also when the loop ended in an exception.
            final problem = _restore(active, state);
            if (problem != null) {
              aborted ??= problem;
            } else {
              _delete(active.backup);
              _delete(active.placed);
            }
          }
        } on FileSystemException catch (error) {
          aborted ??= '$path: cannot write the mutant (${_reason(error)})';
        }
        if (signals.signal != null || aborted != null) {
          break;
        }
        if (heavy > 0) {
          io.out(
            '  $path: $heavy mutant(s) used more than '
            '${megabytes(memoryLimit)} MB of memory and were ended (Timeout)',
          );
        }
      }

      // What is known of every mutant, also of those of another part: a
      // later run in this package starts from it. Every mutant of this
      // run has a status by now; only one of another part may have none.
      final known = [
        for (final (index, mutant) in mutants.indexed)
          MutantResult(
            mutant,
            isOwn(index) ? statuses[index]! : statuses[index] ?? notRun,
            milliseconds: milliseconds[index],
            reason: reasons[index],
          ),
      ];
      final run = FileRun(
        source: source,
        results: [
          for (final (index, result) in known.indexed)
            isOwn(index) ? result : MutantResult(result.mutant, notRun),
        ],
      );
      runs[path] = run;
      kept[path] = incrementalEntry(input, known);
      _writeIncremental(state, {...carried, ...kept});
      io.out(
        fileLine(
          path,
          run,
          reused: reused,
          milliseconds: watch.elapsedMilliseconds,
        ),
      );
    }
  } finally {
    // While the signals are still caught: a second Ctrl-C must not leave
    // half of the copies behind.
    try {
      copies?.remove();
    } on FileSystemException catch (error) {
      io.err(
        '$executable run: cannot remove the working copies in $stateDir/work '
        '(${_reason(error)}). The next run removes them',
      );
    }
    await signals.cancel();
    await analysis?.dispose();
  }

  if (signals.signal != null) {
    io.err(
      '$executable run: interrupted. '
      '${aborted ?? (inPlace ? 'The files were put back' : 'No file of the package was changed')}',
    );
    return signalExitCode(signals.signal!);
  }
  if (aborted != null) {
    io.err('$executable run: $aborted');
    io.err('$executable run: FAILED (the run was stopped)');
    return 1;
  }

  final pageProblem = _writeReport(
    reportPath,
    htmlPath,
    runs,
    others,
    shard: shard,
    notTested: failures.keys.toList(),
    whole: plan?.whole ?? const {},
  );
  final survivors = survivorLines(runs);
  if (survivors.isNotEmpty) {
    io.err('$executable run: ${survivors.length} surviving mutant(s)');
    survivors.forEach(io.err);
  }
  if (failures.isNotEmpty) {
    io.err(
      '$executable run: ${failures.length} file(s) could not be mutation '
      'tested',
    );
    for (final MapEntry(key: path, value: reason) in failures.entries) {
      io.err('  - $path: $reason');
    }
  }
  // The last line of a part says that it is one.
  final summary =
      '(${shard == null ? '' : 'shard ${shard.label}: '}'
      '${totalCounts(runs.values)}'
      '${failures.isEmpty ? '' : ' / ${failures.length} file(s) not tested'})';
  if (pageProblem != null) {
    io.err('$executable run: $pageProblem');
  }
  // Before the last line, which is the one other tools read.
  final advice = shardAdvice(
    took: whole.elapsed,
    mutants: tested,
    shard: shard,
  );
  if (advice != null) {
    io.out('$executable run: $advice');
  }
  if (survivors.isEmpty && failures.isEmpty && pageProblem == null) {
    io.out('$executable run: OK $summary');
    return 0;
  }
  io.err('$executable run: FAILED $summary');
  return 1;
}
