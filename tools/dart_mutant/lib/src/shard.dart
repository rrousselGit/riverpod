import 'json.dart';
import 'typed_mutators.dart';

/// One part of a run that `--shard` divides: part [index] of [count],
/// counted from 1.
class Shard {
  const Shard(this.index, this.count);

  final int index;
  final int count;

  /// True when the mutant with the number [mutant] of its file (0, 1, …)
  /// belongs to this part.
  ///
  /// The numbers are dealt out in turn: 0 to the first part, 1 to the
  /// second, and so on. A number is the same in every run of the same
  /// source, whatever the jobs, the order of the files and the results of
  /// the last run are, so every mutant belongs to exactly one part. The
  /// syntax mutants come first and the typed ones after them, both in the
  /// order of the source, so each part gets its share of every region of
  /// the file and of both kinds.
  bool has(int mutant) => mutant % count == index - 1;

  /// `2/4`, as it is given to `--shard` and printed.
  String get label => '$index/$count';
}

/// Which part of a run that `--shard` divides runs the mutants of each
/// file: a file is given whole to one part, unless it has more mutants than
/// a part is to have, whose mutants are dealt out to every part in turn
/// ([Shard.has]).
///
/// A file whole in one part is analyzed, and its tests are run without a
/// mutant, by that part alone; dealt out, every part pays for that. The
/// files are given out the largest first, each to the part that has the
/// fewest mutants so far (the first of those), by [weights]: the syntax
/// mutants of each file (made from the source alone, before the analyzer
/// is asked), in the order of the run. The same files and sources give the
/// same parts in every run.
class ShardPlan {
  factory ShardPlan(Shard shard, Map<String, int> weights) {
    final total = weights.values.fold(0, (sum, weight) => sum + weight);
    // What every part gets of the mutants of the files that are dealt out.
    final loads = List<double>.filled(shard.count, 0);
    final dealt = <String>{};
    for (final MapEntry(key: path, value: weight) in weights.entries) {
      if (weight * shard.count > total) {
        dealt.add(path);
        for (var part = 0; part < shard.count; part++) {
          loads[part] += weight / shard.count;
        }
      }
    }
    final whole =
        [
          for (final (order, path) in weights.keys.indexed)
            if (!dealt.contains(path)) (order, path),
        ]..sort((a, b) {
          final byWeight = weights[b.$2]! - weights[a.$2]!;
          return byWeight != 0 ? byWeight : a.$1 - b.$1;
        });
    final owners = <String, int>{};
    for (final (_, path) in whole) {
      var least = 0;
      for (var part = 1; part < shard.count; part++) {
        if (loads[part] < loads[least]) {
          least = part;
        }
      }
      owners[path] = least + 1;
      loads[least] += weights[path]!;
    }
    return ShardPlan.of(shard, owners);
  }

  /// The plan of [shard] in which the files of [whole] are given whole to
  /// the part they name, as a part says in its report ([reportConfig]).
  ShardPlan.of(this.shard, this.whole);

  final Shard shard;

  /// The part (from 1) of each file that is given whole to one part.
  final Map<String, int> whole;

  /// True when the mutant with the number [mutant] of the file [path]
  /// belongs to this part. A file that the plan does not know is dealt out.
  bool has(String path, int mutant) {
    final owner = whole[path];
    return owner == null ? shard.has(mutant) : owner == shard.index;
  }
}

/// How long a run is meant to take at most before [shardAdvice] says how
/// to divide it.
const waitGoal = Duration(minutes: 5);

/// What a run that took [took] says about dividing it, or `null` when it
/// has nothing to say: it took no longer than [waitGoal], or it ran no
/// test on a mutant ([mutants] is how many mutants had a test run in it;
/// a run that only read the results of the last one is not made faster by
/// parts).
///
/// The number of parts is what the time of this run asks for: as many
/// times [waitGoal] as it took, rounded up. For a run that is a part itself
/// ([shard]) that many times its own number of parts. It is an estimate:
/// every part also pays for what a run does once (the analysis, the tests
/// without a mutant).
String? shardAdvice({
  required Duration took,
  required int mutants,
  Shard? shard,
}) {
  if (mutants == 0 || took <= waitGoal) {
    return null;
  }
  final parts =
      (took.inMilliseconds / waitGoal.inMilliseconds).ceil() *
      (shard == null ? 1 : shard.count);
  final each = (took.inMilliseconds / mutants / 1000).toStringAsFixed(2);
  return '${took.inMinutes} min ${took.inSeconds % 60} s for the test runs of '
      '$mutants mutant(s)${shard == null ? '' : ' of part ${shard.label}'} '
      '($each s each). To wait about ${waitGoal.inMinutes} minutes, divide '
      'the run into $parts parts that run at the same time (--shard 1/$parts '
      'to $parts/$parts, then "merge")';
}

final _shard = RegExp(r'^(\d+)/(\d+)$');

/// The value of `--shard`: `<index>/<count>` with an index from 1 to the
/// count. `null` for anything else.
Shard? parseShard(String value) {
  final match = _shard.firstMatch(value);
  if (match == null) {
    return null;
  }
  // Digits only, but they can be more than a number holds.
  final index = int.tryParse(match[1]!);
  final count = int.tryParse(match[2]!);
  if (index == null || count == null || index < 1 || index > count) {
    return null;
  }
  return Shard(index, count);
}

/// The `config` of a report: the version of the mutators, and for a run
/// with `--shard` which part the report is.
///
/// `config` is the place the report schema leaves to the tool. A report
/// with `shard` in it is a part: its other mutants are `Pending`, and only
/// all parts together (`dart_mutant merge`) are the report of the run.
///
/// [notTested] are the files of the run that could not be mutation tested
/// (no test, tests that fail without a mutant, …). They are not in the
/// report, so a part has to name them: otherwise the parts of a run in
/// which a file failed everywhere would fit together.
///
/// [whole] are the files that are given whole to one part, with that part
/// ([ShardPlan.whole]): the mutants of the others are dealt out in turn.
JsonObject reportConfig({
  Shard? shard,
  List<String> notTested = const [],
  Map<String, int> whole = const {},
}) => {
  'mutatorsVersion': mutatorsVersion,
  if (shard != null)
    'shard': {
      'index': shard.index,
      'count': shard.count,
      'notTested': notTested,
      'whole': whole,
    },
};

/// Which part of a run the decoded [report] is, with the files that could
/// not be tested in it, as [reportConfig] wrote them. `null` when it is no
/// part: a report of a whole run, or anything else.
({ShardPlan plan, List<String> notTested})? partOf(Object? report) {
  final part = asObject(asObject(asObject(report)?['config'])?['shard']);
  final index = part?['index'];
  final count = part?['count'];
  final notTested = asStrings(part?['notTested']);
  // A part without it deals out the mutants of every file.
  final whole = part?['whole'] == null
      ? const <String, Object?>{}
      : asObject(part?['whole']);
  if (index is! int ||
      count is! int ||
      notTested == null ||
      whole == null ||
      whole.values.any(
        (owner) => owner is! int || owner < 1 || owner > count,
      ) ||
      index < 1 ||
      index > count) {
    return null;
  }
  return (
    plan: ShardPlan.of(Shard(index, count), {
      for (final MapEntry(:key, :value) in whole.entries) key: value! as int,
    }),
    notTested: notTested,
  );
}
