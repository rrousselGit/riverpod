import 'dart:convert';

import 'package:dart_mutant/src/shard.dart';
import 'package:test/test.dart';

void main() {
  group('Shard', () {
    test('the numbers are dealt out in turn, from the first part', () {
      List<int> of(Shard shard) => [
        for (var mutant = 0; mutant < 10; mutant++)
          if (shard.has(mutant)) mutant,
      ];
      expect(of(const Shard(1, 3)), [0, 3, 6, 9]);
      expect(of(const Shard(2, 3)), [1, 4, 7]);
      expect(of(const Shard(3, 3)), [2, 5, 8]);
      expect(of(const Shard(1, 1)), hasLength(10));
    });

    test('every number belongs to exactly one part', () {
      for (final count in [1, 2, 4, 7]) {
        for (var mutant = 0; mutant < 30; mutant++) {
          expect(
            [
              for (var index = 1; index <= count; index++)
                if (Shard(index, count).has(mutant)) index,
            ],
            hasLength(1),
            reason: '$mutant of $count',
          );
        }
      }
    });

    test('label', () {
      expect(const Shard(2, 4).label, '2/4');
    });
  });

  group('ShardPlan', () {
    /// The part of each file of [weights], or `dealt` when its mutants are
    /// dealt out, for [count] parts.
    Map<String, Object> partsOf(int count, Map<String, int> weights) {
      final plan = ShardPlan(Shard(1, count), weights);
      return {
        for (final path in weights.keys) path: plan.whole[path] ?? 'dealt',
      };
    }

    test('a file with more mutants than a part has is dealt out, the '
        'others are given whole, the largest first to the part that has '
        'the fewest', () {
      // 40 in all, 10 a part: a is dealt out (2.75 to each part), then b
      // goes to the first part, c to the second, e to the third, d to the
      // fourth, and f to the fourth again, which has the fewest then.
      final weights = {
        'lib/a.dart': 11,
        'lib/b.dart': 7,
        'lib/c.dart': 7,
        'lib/d.dart': 5,
        'lib/e.dart': 6,
        'lib/f.dart': 4,
      };
      expect(partsOf(4, weights), {
        'lib/a.dart': 'dealt',
        'lib/b.dart': 1,
        'lib/c.dart': 2,
        'lib/d.dart': 4,
        'lib/e.dart': 3,
        'lib/f.dart': 4,
      });
      // The same in every part.
      expect({
        for (var index = 1; index <= 4; index++)
          jsonEncode(ShardPlan(Shard(index, 4), weights).whole),
      }, hasLength(1));
    });

    test('a file that a part has whole is all in that part, a file that '
        'is dealt out in turn, and every mutant is in exactly one', () {
      final weights = {'lib/a.dart': 9, 'lib/b.dart': 1, 'lib/c.dart': 2};
      for (final count in [1, 2, 3, 5]) {
        for (final path in weights.keys) {
          for (var mutant = 0; mutant < 12; mutant++) {
            final owners = [
              for (var index = 1; index <= count; index++)
                if (ShardPlan(Shard(index, count), weights).has(path, mutant))
                  index,
            ];
            expect(owners, hasLength(1), reason: '$path#$mutant of $count');
          }
        }
      }
      final plan = ShardPlan(const Shard(2, 3), weights);
      expect(plan.whole, {'lib/c.dart': 1, 'lib/b.dart': 2});
      expect(
        [for (var m = 0; m < 6; m++) plan.has('lib/a.dart', m)],
        [false, true, false, false, true, false],
      );
      expect(plan.has('lib/b.dart', 0), isTrue);
      expect(plan.has('lib/c.dart', 1), isFalse);
      // A file the plan does not know is dealt out.
      expect(plan.has('lib/x.dart', 1), isTrue);
    });

    test('one part has every file whole', () {
      expect(
        ShardPlan(const Shard(1, 1), {'lib/a.dart': 3, 'lib/b.dart': 0}).whole,
        {'lib/a.dart': 1, 'lib/b.dart': 1},
      );
    });

    test('ties: the file that comes first in the run first', () {
      expect(
        ShardPlan(const Shard(1, 2), {
          'lib/b.dart': 1,
          'lib/a.dart': 1,
          'lib/c.dart': 1,
        }).whole,
        {'lib/b.dart': 1, 'lib/a.dart': 2, 'lib/c.dart': 1},
      );
    });
  });

  group('parseShard', () {
    test('an index from 1 to the count', () {
      for (final (value, index, count) in [
        ('1/1', 1, 1),
        ('1/4', 1, 4),
        ('4/4', 4, 4),
        ('12/30', 12, 30),
      ]) {
        final shard = parseShard(value)!;
        expect((shard.index, shard.count), (index, count), reason: value);
      }
    });

    test('anything else is none', () {
      for (final value in [
        '0/4',
        '5/4',
        '0/0',
        '2',
        '/4',
        '2/',
        '2/4/8',
        '-1/4',
        '1/-4',
        ' 1/4',
        '1/4 ',
        'x1/4',
        '1/4x',
        '1 / 4',
        'a/b',
        '1.0/4',
        '99999999999999999999/99999999999999999999',
        '1/99999999999999999999',
        '',
      ]) {
        expect(parseShard(value), isNull, reason: '"$value"');
      }
    });
  });

  group('reportConfig', () {
    test('a whole run: the version of the mutators and nothing else', () {
      expect(reportConfig(), {'mutatorsVersion': 3});
      expect(reportConfig(notTested: ['lib/a.dart']), {'mutatorsVersion': 3});
    });

    test('a part: which one, and the files that could not be tested', () {
      expect(reportConfig(shard: const Shard(2, 4)), {
        'mutatorsVersion': 3,
        'shard': {
          'index': 2,
          'count': 4,
          'notTested': <String>[],
          'whole': <String, int>{},
        },
      });
      expect(
        reportConfig(
          shard: const Shard(1, 2),
          notTested: ['lib/a.dart'],
        )['shard'],
        {
          'index': 1,
          'count': 2,
          'notTested': ['lib/a.dart'],
          'whole': <String, int>{},
        },
      );
    });
  });

  group('partOf', () {
    Object? reportWith(Object? shard) => jsonDecode(
      jsonEncode({
        'files': <String, Object?>{},
        'config': {'shard': shard},
      }),
    );

    test('what reportConfig wrote', () {
      final part = partOf(
        jsonDecode(
          jsonEncode({
            'config': reportConfig(
              shard: const Shard(3, 4),
              notTested: ['lib/a.dart'],
            ),
          }),
        ),
      )!;
      expect((part.plan.shard.index, part.plan.shard.count), (3, 4));
      expect(part.notTested, ['lib/a.dart']);
      final last = partOf(
        reportWith({'index': 1, 'count': 1, 'notTested': <String>[]}),
      )!;
      expect((last.plan.shard.index, last.plan.shard.count), (1, 1));
      expect(last.notTested, isEmpty);
      // Without the files given whole, as before there were any: the
      // mutants of every file are dealt out.
      expect(last.plan.whole, isEmpty);
    });

    test('the files given whole to one part', () {
      final part = partOf(
        jsonDecode(
          jsonEncode({
            'config': reportConfig(
              shard: const Shard(2, 3),
              whole: {'lib/b.dart': 3, 'lib/a.dart': 1},
            ),
          }),
        ),
      )!;
      expect(part.plan.whole, {'lib/b.dart': 3, 'lib/a.dart': 1});
      expect(part.plan.has('lib/a.dart', 1), isFalse);
      expect(part.plan.has('lib/c.dart', 1), isTrue);
    });

    test('a report of a whole run is no part', () {
      expect(
        partOf(jsonDecode(jsonEncode({'config': reportConfig()}))),
        isNull,
      );
      expect(partOf(<String, Object?>{'files': <String, Object?>{}}), isNull);
    });

    test('anything else is no part', () {
      for (final shard in [
        null,
        '2/4',
        [2, 4],
        {'index': 2, 'count': 4},
        {'index': 2, 'count': 4, 'notTested': 'lib/a.dart'},
        {
          'index': 2,
          'count': 4,
          'notTested': [1],
        },
        {'index': '2', 'count': 4, 'notTested': <String>[]},
        {'index': 2, 'count': '4', 'notTested': <String>[]},
        {'index': 2.5, 'count': 4, 'notTested': <String>[]},
        {'index': 0, 'count': 4, 'notTested': <String>[]},
        {'index': 5, 'count': 4, 'notTested': <String>[]},
        {'count': 4, 'notTested': <String>[]},
        {'index': 2, 'notTested': <String>[]},
        {'index': 2, 'count': 4, 'notTested': <String>[], 'whole': 1},
        {
          'index': 2,
          'count': 4,
          'notTested': <String>[],
          'whole': {'lib/a.dart': '1'},
        },
        {
          'index': 2,
          'count': 4,
          'notTested': <String>[],
          'whole': {'lib/a.dart': 5},
        },
        {
          'index': 2,
          'count': 4,
          'notTested': <String>[],
          'whole': {'lib/a.dart': 0},
        },
      ]) {
        expect(partOf(reportWith(shard)), isNull, reason: '$shard');
      }
      for (final report in [
        null,
        'report',
        <Object?>[],
        <String, Object?>{'config': 1},
        <String, Object?>{'config': <Object?>[]},
        <String, Object?>{
          'shard': {'index': 1, 'count': 1, 'notTested': <String>[]},
        },
      ]) {
        expect(partOf(report), isNull, reason: '$report');
      }
    });
  });

  group('shardAdvice', () {
    test('a run within the goal, and a run that tested no mutant, say '
        'nothing', () {
      expect(waitGoal, const Duration(minutes: 5));
      expect(
        shardAdvice(took: const Duration(minutes: 5), mutants: 10),
        isNull,
      );
      expect(
        shardAdvice(took: const Duration(seconds: 1), mutants: 10),
        isNull,
      );
      expect(shardAdvice(took: const Duration(hours: 1), mutants: 0), isNull);
    });

    test(
      'a longer run: as many parts as it took times the goal, rounded up',
      () {
        expect(
          shardAdvice(
            took: const Duration(minutes: 5, milliseconds: 1),
            mutants: 400,
          ),
          '5 min 0 s for the test runs of 400 mutant(s) (0.75 s each). To wait '
          'about 5 minutes, divide the run into 2 parts that run at the same '
          'time (--shard 1/2 to 2/2, then "merge")',
        );
        expect(
          shardAdvice(took: const Duration(minutes: 10), mutants: 1),
          startsWith(
            '10 min 0 s for the test runs of 1 mutant(s) (600.00 s each)',
          ),
        );
        expect(
          shardAdvice(took: const Duration(minutes: 10), mutants: 1),
          contains(
            'into 2 parts that run at the same time (--shard 1/2 to 2/2,',
          ),
        );
        expect(
          shardAdvice(
            took: const Duration(minutes: 14, seconds: 5),
            mutants: 845,
          ),
          '14 min 5 s for the test runs of 845 mutant(s) (1.00 s each). To '
          'wait about 5 minutes, divide the run into 3 parts that run at the '
          'same time (--shard 1/3 to 3/3, then "merge")',
        );
      },
    );

    test('a part that took longer: that many times its own parts', () {
      expect(
        shardAdvice(
          took: const Duration(minutes: 12),
          mutants: 100,
          shard: const Shard(2, 4),
        ),
        '12 min 0 s for the test runs of 100 mutant(s) of part 2/4 (7.20 s '
        'each). To wait about 5 minutes, divide the run into 12 parts that '
        'run at the same time (--shard 1/12 to 12/12, then "merge")',
      );
    });
  });
}
