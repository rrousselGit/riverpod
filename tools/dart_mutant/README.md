# dart_mutant

[![CI](https://github.com/t09tanaka/dart_mutant/actions/workflows/ci.yml/badge.svg)](https://github.com/t09tanaka/dart_mutant/actions/workflows/ci.yml)

Mutation testing for Dart and Flutter.

> **This fork.** This is [dart_mutant](https://github.com/t09tanaka/dart_mutant) 0.2.1 (MIT, see [LICENSE](LICENSE)), kept in the Riverpod repository to add mutators of our own. `scripts/mutation.sh` runs it from here, not from pub.dev. What differs from 0.2.1: the [`RemoveWidget`](#from-resolved-types) mutator, `mutatorsVersion` 3, the [`--tests-in`](#options) option, for a package whose tests are in another package, a `"name"` for the targets of a plan, and working copies for a member of a [pub workspace](#several-mutants-at-a-time---jobs). The rest of this file is the README of 0.2.1, and describes the package as it is published.

`dart_mutant` changes a source file in one small place at a time (a **mutant**: `+` → `-`, a condition → `true`, `round()` → `floor()`), runs the tests of that file on each, and lists the mutants no test noticed. Those are the places where the code decides something that nothing checks.

- **Mutants from the syntax tree and from resolved types.** Operators, conditions, blocks and literals are found in the syntax tree. Members of `num`, `String`, `Iterable`, `Map`, `DateTime` and `Duration` and the values a function returns are mutated by the types the analyzer resolves, so `first` of your own class is not taken for `Iterable.first`. Numbers and guards on `null` get mutants of their own.
- **Mutants that cannot compile are found before a test is run.** Dart is null-safe and statically typed, so many textbook mutants are not programs. Every mutant is checked by the analyzer in memory, in a few milliseconds; only the ones that compile cost a test run.
- **Nothing to add to your project.** It runs as a program of its own and reads the package the way `dart` and `flutter` do. It does not have to resolve next to your code generators.
- **The tests of a file are compiled once for all its mutants.** The mutants of a file are built into it behind a variable, its tests are compiled once with them, and that program is started once per mutant, each time as a process of its own: a mutant costs a tenth of a second or two instead of a start of the test runner. Only `Killed` is taken from that, and a test of this package holds the statuses to those of a start of the test runner per mutant on tests that are easy to get wrong; see [below](#the-tests-of-a-file-compiled-once-and-a-process-per-mutant). (For a pure Dart package, and a file with 25 mutants or more to run: with fewer, each mutant gets a start of the test runner. In a Flutter package each mutant gets a test file of its own instead, and one start of `flutter test` runs them all; see [below](#a-flutter-package-a-test-file-per-mutant-in-one-start-of-flutter-test).)
- **In copies of the package, several at a time.** The mutants are put into working copies below `.dart_tool`, one test run in each, so your own files are not written while it runs. A second `dart_mutant` in the same package is turned away instead of getting in the way of the first.
- **A report other tools can read, and a page to look at.** The result is written in the [mutation-testing-elements](https://github.com/stryker-mutator/mutation-testing-elements) JSON schema, and with `--html` as a page that shows every mutant at its place in the source.

```
$ dart_mutant run lib/discount.dart
  lib/discount.dart: 18 mutant(s) to run, fewer than 25: not built in, a start of the test runner for each
  lib/discount.dart: 18 of 22 mutant(s) with "dart test --fail-fast --timeout 10s test/discount_test.dart", 3 at a time (4 do not compile)
  lib/discount.dart: 22 mutants / killed 16 / survived 2 / timeout 0 / compile error 4 (4 found before the run) (8.2s)
dart_mutant run: 2 surviving mutant(s)
  - lib/discount.dart:7:30 / NumberLiteral / 0 → 1 (Survived)
  - lib/discount.dart:8:39 / MethodExpression / round → ceil (Survived)
dart_mutant run: FAILED (22 mutants / killed 16 / survived 2 / timeout 0 / compile error 4 (4 found before the run))
```

(That is [`example/`](example/): no test has a percentage below zero, and none has a price that rounds down.)

## Install

```bash
dart pub global activate dart_mutant
```

That is all: the tool is **not** a dependency of the package it mutates. It needs Dart 3.11 or later to run, and the package has to be resolved (`dart pub get` / `flutter pub get`), because the tool reads `.dart_tool/package_config.json` (of the package, or of the pub workspace above it) to find the package's dependencies and, for a Flutter package, the Dart SDK inside the Flutter SDK.

It can be a `dev_dependency` as well (`dart run dart_mutant run …`), but then its `analyzer` constraint has to resolve next to everything else in the package, which is what running it on its own avoids.

## Usage

```
dart_mutant run [options] <file or glob>... [-- <test command>]
dart_mutant run [options] --plan <plan.json> [-- <test command>]
dart_mutant merge <part.json>... --report <path> [--html <path>]
dart_mutant --version | --help
```

Run it in the package (or name the package with `--dir`). `merge` is for a run that was divided with `--shard`, see [A run in several parts](#a-run-in-several-parts---shard-and-merge).

### Which files, and which tests

**Files or globs as arguments.** Paths are relative to the package and written with `/`. Quote a glob so that the tool expands it, not the shell: a glob leaves out test files (`*_test.dart`) and whatever is below a directory that is called `build` or whose name starts with `.`, and does not follow symbolic links to directories.

```bash
dart_mutant run lib/pricing/discount.dart lib/pricing/basket.dart
dart_mutant run 'lib/pricing/**.dart'
```

The tests of `lib/a/b.dart` are `lib/a/b_test.dart` (next to the file) and `test/a/b_test.dart` (the mirror under `test/`). Every one that exists is run. (Outside `lib/` there is no mirror: the test of `bin/tool.dart` is `bin/tool_test.dart`.) A file without a test fails the run: nothing could judge its mutants.

**A plan file.** A JSON file that names the files and, for each, the tests to run on its mutants. Use it when the tests live somewhere else, when a file has several, or when another tool decides the mapping.

```json
{
  "version": 1,
  "targets": [
    { "file": "lib/pricing/discount.dart", "tests": ["test/unit/pricing/discount_test.dart"] },
    { "file": "lib/pricing/basket.dart", "tests": ["test/unit/pricing/basket_test.dart", "test/unit/pricing/basket_totals_test.dart"] }
  ]
}
```

```bash
dart_mutant run --plan mutation-plan.json
```

In this fork a target may also have a `"name"`, a regular expression: only the tests whose name matches it are run on the mutants of that file (`--name` of the test runner). It is for a test file that many files share, where each file is checked by a few of its tests. With `dart test` the mutants of such a target are built in as those of any other, and the program that runs them only runs the tests of that name; with `flutter test` they are not built in: each gets a start of the test runner.

`file` and `tests` are relative to the package, with `/`, without `.` or `..`. The order of `targets` is the order of the run and of the report (with `--only`, what the report keeps about the other files comes first). With a plan nothing is guessed: only the tests it lists are run, and a file whose `tests` is empty, or names a file that is not there, fails the run.

**A key the plan does not have is refused** (exit code 2), with the place and the key (`unknown top-level key "tragets"`, or for `"test"` where `"tests"` was meant):

```
$ dart_mutant run --plan plan.json
dart_mutant: plan.json: targets[0]: unknown key "test"
```

The keys are `version` and `targets`, and in a target `file` and `tests`. It is the reason `test-gates.json` refuses unknown keys: a misspelt key that is silently ignored is a plan that says less than was meant, and the run that follows looks like the full one.

### Options

| Option            | Meaning                                                                                              |
| ----------------- | ---------------------------------------------------------------------------------------------------- |
| `--dir <package>` | The package to mutate. Default: `.`, the current directory                                           |
| `--tests-in <package>` | The package that holds the tests, when it is another than the one that is mutated (a path as your shell sees it). The test files, also those of a plan, are relative to it, and the test command is started in it and is the one of that package (`flutter test --no-pub` when it depends on Flutter). When both are members of the same pub workspace, the mutants are run from copies of both packages, several at a time, and with `dart test` they are built in, as for tests of the same package (the file has to be below `lib/`). Otherwise each mutant gets a start of the test runner of its own, one at a time, in place |
| `--plan <file>`   | The plan file (a path as your shell sees it). Not together with files as arguments                   |
| `--only <file>`   | Limit the run to this file of the plan or of the arguments. May be given more than once. A path that is not a file of the run is wrong usage. The report keeps what it says about the other files, when this version of the tool wrote it. It is what `--gate` is in `test_gates`; this tool knows no list of gates and is given files, hence `--only` |
| `--report <path>` | Where the report is written (a path as your shell sees it). Default: `reports/mutation/mutation.json` in the package. A file that is already there is only replaced when it is a report |
| `--html <path>`   | Also write the report as a page for a browser (a path as your shell sees it, ending in `.html`), see [The report as a page](#the-report-as-a-page---html). A file that is already there is only replaced when it is such a page |
| `--force`         | Run every mutant again, see [Results of the last run](#results-of-the-last-run-and---force)          |
| `--jobs <n>`      | How many test runs are started at a time, see [Several mutants at a time](#several-mutants-at-a-time---jobs). Default: a quarter of the processors, at least 1 and at most 4 |
| `--one-by-one`    | One start of the test runner per mutant. Without it the tests of a file are compiled once with its mutants built in, and each mutant is run by a process of its own, see [The tests of a file compiled once, and a process per mutant](#the-tests-of-a-file-compiled-once-and-a-process-per-mutant) |
| `--no-schemata`   | The same as `--one-by-one`: its name in 0.1                                                          |
| `--schemata`      | Withdrawn in 0.1.1, and refused (exit code 2), see [`--schemata` was withdrawn](#--schemata-was-withdrawn) |
| `--shard <i>/<n>` | Run part `i` of `n` of the mutants of each file, see [A run in several parts](#a-run-in-several-parts---shard-and-merge). The report is then a part, not a result |
| `-h`, `--help`    | Show the help                                                                                        |
| `-v`, `--version` | Show the version                                                                                     |
| `-- <command>`    | The command that runs test files                                                                     |

**The test command** is `flutter test --no-pub` when the pubspec has a dependency from the Flutter SDK, and `dart test` otherwise. A command after `--` replaces it (`-- fvm flutter test --no-pub`). `--fail-fast --timeout 10s` and the test files are appended to it (for the mutants that get a start of it; see [below](#the-tests-of-a-file-compiled-once-and-a-process-per-mutant) for the others, which need the command to be `dart test`, or to end in `dart test`, and [further below](#a-flutter-package-a-test-file-per-mutant-in-one-start-of-flutter-test) for a Flutter package), so it has to be a `dart test` / `flutter test` of some kind. It is started in the package, without a shell.

### What it prints, and the exit code

For each file a line when its mutants are built in and their processes start (or a line that says they are too few to build in), a line that says how many were killed that way, a line when the tests start on the mutants that get a start of their own (with `, 3 at a time` when they are run in working copies), and a line with the counts. Then, under a line that counts them (`dart_mutant run: 2 surviving mutant(s)`), the survivors, one line each: `file:line:column / Mutator / original → replacement (Survived)`, the line `test_gates` writes for a mutant (text that spans lines is shown on one). The last line is `dart_mutant run: OK (…)` or `dart_mutant run: FAILED (…)` with the totals, and `dart_mutant merge: …` for `merge`.

The lines of the files and the `OK` line go to stdout. What is wrong goes to stderr: the survivors, a file that could not be mutation tested, the `FAILED` line. Wrong usage is answered with `dart_mutant: <what is wrong>`, an empty line and the help (`--help`); a plan file that cannot be used with the first of these alone, since the help would not say what is wrong with it.

| Exit code       | Meaning                                                                                       |
| --------------- | --------------------------------------------------------------------------------------------- |
| 0               | No mutant survived                                                                            |
| 1               | A mutant survived, or something could not be mutation tested: a file without a test, tests that fail without a mutant, a file that is not there or cannot be parsed, a package that is not resolved, a test command that cannot be started, a page of `--html` that cannot be written (the report is written), another `dart_mutant` at work in the package (nothing is changed then). For `merge`: a mutant survived, or the parts are not all the parts of one run (no report is written then) |
| 2               | Wrong usage, or a plan file that cannot be used: an unknown option, a plan that cannot be read or has a key it does not know, a glob that matches nothing, a file that is not a `.dart` file inside the package, a `--report` or `--html` that would replace a file of another kind, `--schemata`. Nothing is run or changed |
| 130 / 143 / 129 | Interrupted (SIGINT / SIGTERM / SIGHUP); the working copies were removed, or the files were put back, and no report was written |

A run starts by removing the report of the last run (with `--only`: what it says about the files of this run), and the page of `--html` with it, so that a run that writes none cannot be read as a result. A run that is interrupted, or that has to stop (the package is not resolved, the test command cannot be started, a file changed during the run), writes no report and does not list the survivors it had found.

**There is no score threshold.** A percentage says nothing about which decision is unchecked, and a threshold below 100 lets new survivors in unnoticed. The exit code depends on the survivors alone; a tool that wants to allow some of them (an equivalent mutant, with a reason) reads the report and decides for itself, see [With `test_gates`](#with-test_gates). `Timeout` and `CompileError` do not fail the run; the counts show them.

| Status of a mutant | When                                                                                         |
| ------------------ | -------------------------------------------------------------------------------------------- |
| `Killed`           | The test run failed                                                                          |
| `Survived`         | The test run passed                                                                          |
| `Timeout`          | The test run did not end within its limit, see [Time limits](#time-limits), or it held more memory than its limit and was ended, see [Memory limit](#memory-limit) (the report then says so as `statusReason`) |
| `Pending`          | Only in the report of a part (`--shard`): the mutant belongs to another part, and was not evaluated in this one |
| `CompileError`     | The mutant is not a program. Nothing was evaluated. Found by the analyzer before the run (the report has the message as `statusReason`), or, rarely, by the compiler in the test run (the output has `file.dart:12:3: Error:` or `Compilation failed`), see [Limitations](#limitations) |

## Mutators

The name of the mutator is `mutatorName` in the report.

### From the syntax tree

| Mutator                 | Change                                                                                  |
| ----------------------- | --------------------------------------------------------------------------------------- |
| `ArithmeticOperator`    | `+` ↔ `-`, `*` ↔ `/`, `%` → `*`, `~/` → `*`                                              |
| `EqualityOperator`      | `<` → `<=`, `>=`; `<=` → `<`, `>`; `>` → `>=`, `<=`; `>=` → `>`, `<`; `==` ↔ `!=`        |
| `LogicalOperator`       | `&&` ↔ `\|\|`; `a ?? b` → `b`                                                            |
| `ConditionalExpression` | The condition of `if`, `? :` and a collection `if` → `true` and `false` (`(c) \|\| true` and `(c) && false` when it tests for `null` or with `is`); of `while`, `do` and `for` → `false` only |
| `BooleanLiteral`        | `true` ↔ `false`; `!a` → `a`                                                             |
| `UnaryOperator`         | `-a` → `a`                                                                               |
| `UpdateOperator`        | `++` ↔ `--`                                                                              |
| `AssignmentOperator`    | `+=` ↔ `-=`, `*=` ↔ `/=`, `%=` → `*=`, `~/=` → `*=`, `??=` → `=`                         |
| `BlockStatement`        | `{ … }` → `{}`                                                                           |
| `RemoveCall`            | A call whose result is not used (`save(x);`, `await sync();`) → `;`                      |
| `StringLiteral`         | `'text'` → `''`, `''` → `'mutated'`, a string with `${…}` → `''`; adjacent strings (`'a' 'b'`) are one string |
| `ArrayDeclaration`      | `[a, b]` → `[]`                                                                          |

Not made, because the syntax already says they are no use: the emptied body of a function that has to return a value, an arithmetic operator next to a string literal (`'a' + b`, `s += 'x'`), a condition that is a literal (left to `BooleanLiteral`), a call that is the only statement of its block (left to `BlockStatement`), and an emptied block that only says `return;` or `return null;` at the end of a function.

These are the mutators of [`test_gates`](https://pub.dev/packages/test_gates) 0.1.0, and they are a contract: for the same source they give the same mutants, with the same names, places, replacements and order (`test/compat_test.dart` compares the two implementations). In the report they come first, so their ids (`lib/a.dart#0`, `#1`, …) are the ones `test_gates` 0.1.0 gave them.

### From resolved types

| Mutator                 | Change                                                                                  |
| ----------------------- | --------------------------------------------------------------------------------------- |
| `MethodExpression`      | A member is exchanged for its counterpart, or the call is taken away and the receiver stays. See the table below |
| `NumberLiteral`         | `n` → `n + 1`, and `n` → `n - 1` when `n` is above zero                                  |
| `ConstantNumberLiteral` | The same, for a number in the value of a top-level `const` or a `static const` (`const retries = 3;`, `static const wait = Duration(seconds: 5);`). A name of its own, so that a tool that allows mutants can treat named constants apart from numbers in the logic |
| `GuardAlwaysTaken`      | `if (x == null) S` → `if (x == null) S else if (1 == 1) S`: the guard is taken whatever the test says. For an `if` without `else` whose condition tests for `null` or with `is` and whose body leaves (`return`, `throw`, `break`, `continue`) |
| `GuardThrows`           | The body of such a guard → `{ throw StateError('mutant'); }`; and an `a == null` that is an operand of `\|\|` (`a == null \|\| b == null`) → `(a == null && (throw StateError('mutant')))`. The value the guard used to answer for is refused instead |
| `GuardResultSwapped`    | Such a guard directly followed by another `if` without `else` whose body leaves: each gets the body of the other (when the two differ) |
| `BranchCopied`          | `if (x is T) A else B` → `if (x is T) B else B` and `… A else A`; the same for `c ? a : b`. Only where the condition tests for `null` or with `is`, the two branches differ, and the `else` is not an `else if` |
| `RemoveWidget`          | A widget of Flutter is taken away and what it held takes its place, wherever the "Remove widget" assist of the analysis server offers to. `Foo(child: x)` and `Foo(sliver: x)` → `x`; `Foo(children: [a, b])` and `Foo(slivers: [a, b])` → `a, b` (several only inside another list); `Foo(builder: (context) => x)` → `x` when the builder does nothing else and does not use `context`; and a widget with none of these that is an element of a list is taken out of the list. Of `children`, `child`, `builder`, `slivers` and `sliver`, the first the widget has decides |
| `ReturnValue`           | In a function, method, getter or closure that may return `null`: `return value` or `=> value` → `null`, and `return null` → `false`, `0`, `0.0` or `'mutated'` where the return type is `bool?`, `int?` / `num?`, `double?` or `String?` |

`MethodExpression`, by the type of the receiver:

| Receiver                | Change                                                                                  |
| ----------------------- | --------------------------------------------------------------------------------------- |
| `num`, `int`, `double`  | `ceil` ↔ `floor`; `round` → `floor`, `ceil`; `toInt` → `round`; `truncate` → `round`; `ceilToDouble` ↔ `floorToDouble`; `roundToDouble` → `floorToDouble`; `isEven` ↔ `isOdd`; `x.abs()` → `x`; `x.clamp(a, b)` → `x` |
| `dart:math`             | `min` ↔ `max`                                                                            |
| `String`                | `startsWith` ↔ `endsWith`; `toUpperCase` ↔ `toLowerCase`; `trimLeft` ↔ `trimRight`; `padLeft` ↔ `padRight`; `indexOf` ↔ `lastIndexOf`; `isEmpty` ↔ `isNotEmpty`; `s.trim()` → `s` |
| `Iterable` (`List`, `Set`, …) | `first` ↔ `last`; `firstOrNull` ↔ `lastOrNull`; `firstWhere` ↔ `lastWhere`; `any` ↔ `every`; `take` ↔ `skip`; `takeWhile` ↔ `skipWhile`; `isEmpty` ↔ `isNotEmpty`; `i.where(f)` → `i`; `i.reversed` → `i` |
| `Map`                   | `containsKey` ↔ `containsValue`; `isEmpty` ↔ `isNotEmpty`                                |
| `DateTime`              | `isBefore` ↔ `isAfter`; `add` ↔ `subtract`; `toUtc` ↔ `toLocal`                          |
| `Duration`              | `inDays` → `inHours` → `inMinutes` → `inSeconds` → `inMilliseconds` → `inMicroseconds` (one step finer) |

The static type of the receiver decides (a type variable counts as its bound), so a member of the same name on a class of yours is left alone, and so is a receiver that is `dynamic`. A member in a cascade (`list..add(1)`) is left alone.

A typed mutant that would make exactly the program another mutant of the file makes is left out (the result of one guard given to the next can be the same text as `return null` → `return 0`).

The guard mutators exist because the syntax mutants of a null check mostly do not compile. After `if (name == null) return …;` the code uses `name` as non-null; with the condition replaced, flipped, or the block emptied, it no longer may. In a file that is mostly null checks, most syntax mutants are compile errors and say nothing about the tests. `GuardAlwaysTaken`, `GuardThrows` and the others ask the same questions in a form that keeps the type promotion.

### Left alone

Annotations, `import` / `export` / `part` / `library` directives, `assert`, and a block that holds assertions only. `if (x case …)` is not given a condition mutant.

There is no way to switch a mutator off, and no comment that hides a mutant. A mutant that cannot be observed (an equivalent mutant) is a survivor; deciding which survivors are acceptable, one by one and with a reason, is for the tool or the person that reads the report.

## Mutants that do not compile

Before a test is run, every mutant of a file is given to `package:analyzer`:

1. The package is opened once, the way the Dart tools open it: `.dart_tool/package_config.json` for the dependencies, and the Dart SDK that file names (`flutterRoot`) for a Flutter package.
2. The file is analyzed as it is. What the compiler refuses in it already is remembered: a file can have such errors without being broken, for example a generated part that is not there yet.
3. For each mutant, the changed content is laid over the file **in memory** and the file is analyzed again. A mutant with more errors of a kind than the file had before is a `CompileError`, with the message as `statusReason`. It stays in the report under its number, and no test is run on it.

Only what the compiler refuses counts (compile-time errors and syntax errors), whatever the package's `analysis_options.yaml` says: it, and the ones in the directories below, are replaced by an empty file for this analysis. `exclude` would hide files, the strict modes (`strict-casts`, …) would refuse what the compiler accepts, and `errors:` can turn a compile error into a hint.

Measured against several hundred syntax mutants of three packages whose test runs had been done one by one (more than a tenth of them compile errors): the analyzer found every one of the compile errors and refused no mutant that compiled, in a few milliseconds each. A compile error found in a test run costs about a second.

## Time limits

Two limits, both fixed:

- **A test gets 10 seconds** (`--timeout 10s`, where the test runner's default is 30). A mutant that makes a test wait for something that never comes fails that test: `Killed`. With `--fail-fast` the run ends at the first failing test.
- **The test run of one mutant gets three times the duration of the run without a mutant, plus 20 seconds.** Only a mutant that keeps the process from ending gets this far: a loop that never yields, so that no timer can fire. It is ended together with the processes it started, and is a `Timeout`.

The run without a mutant gets 10 minutes, and has to pass: otherwise nothing is measured for that file and the run fails.

With more than one job, the run without a mutant is done in every working copy that is used, all at the same time, and the slowest of them is the one that is multiplied by three. The limit is then measured under the load the mutants run under, and the first, slower run in a new copy is not a mutant's. A mutant that still reaches the limit is **run again alone**, when the other runs of the file have ended, with the same limit: it is a `Timeout` only when it does not end then either, and otherwise it gets the status of that second run. A line says how many were run again (`2 mutant(s) did not end within 31s and were run again alone: 1 did not end then either (Timeout)`).

They are not settings. A limit that depends on the machine is what makes a timeout appear on one run and not on the next. A `Timeout` is never taken from the last run: it is measured again every time.

## Memory limit

A mutant can make a loop that never ends add to a list on every round (`i++` → `i--` in `[for (var i = 0; i < n; i++) x]`). Such a test run does not wait for its time limit: it takes gigabytes within seconds, and on a machine with less memory than that (a CI runner) the machine is gone before the limit is. So the memory of a test run is limited as well:

- While a test run is at work, the tool asks `ps` ten times a second for the memory of the test command and of every process that descends from it (their resident sets, added up), also during the run without a mutant.
- **The test run of one mutant may hold twice the most the run without a mutant held, plus 1 GB.** With more than one job the run without a mutant is done in every working copy, and the one that held the most counts.
- A test run that holds more is killed at once, with the processes it started. Its mutant is not called `Killed`: like one that reaches the time limit it is **run again alone** when there is more than one job, and it is a `Timeout` when a limit ends that second run as well; otherwise it gets the status of that second run. With one job, and for a file that is run in place, it is a `Timeout` the first time. The report has `the test run used more than … MB of memory and was ended` as its `statusReason`, and a line says how many there were (`1 mutant(s) used more than 2448 MB of memory, were ended and run again alone: 1 reached a limit then as well (Timeout)`).
- For a mutant that is built into its file and run by a process of its own, the limit is made the same way, from what the processes of the tests without a mutant held the first time. A process that holds more is killed at once, and the mutant gets a start of the test runner of its own (which measures it by itself and decides).

Like the time limits it is not a setting, and such a `Timeout` is measured again by every run. What it does not do:

- **It is a measurement ten times a second, not a wall.** A test run that takes memory faster than the machine has left within a tenth of a second is not caught. A test run that the system ends for its memory before the tool does, or that fails by itself for lack of memory, is a failed test run like any other: `Killed`. The loop above is caught: on the machine this was measured on it took about 2 GB a second, and was ended at its limit of 2.4 GB.
- It counts what `ps` reports for the processes that descend from the test command. A process that has left that tree (its parent has ended) is not counted, and neither is memory that belongs to no process (a file in a memory-backed temporary directory). The measurement ends when a test run is told to end for its time limit or on a signal.
- Nothing is limited where there is no `ps`, where it does not answer `ps -A -o pid=,ppid=,rss=` with numbers, and on Windows.
- The limit is per test run. With `--jobs 4`, four runs that go wrong at the same moment hold four times that before they are ended.
- A mutant that makes its tests hold that much more and still pass is a `Timeout`, not the `Survived` it would have been. With less than twice the memory of a whole run of the tests plus a gigabyte no mutant gets there.

## Results of the last run, and `--force`

The first run tests every mutant. After that a file is run again only when something that decides its result changed:

- the file,
- its test files (which ones, and their content),
- the test command,
- the version of this tool, or of its mutators.

The results are kept in `.dart_tool/dart_mutant/incremental.json` (`.dart_tool` is ignored by git in every Dart project; `flutter clean` removes it, and the next run is a full one). An unchanged file is not even analyzed again, and is in the report as before, with a `duration` of 0.

**A file that the mutated file imports is not part of this.** When `lib/basket.dart` is unchanged and `lib/discount.dart`, which it calls, changed, the results of `basket.dart` are reused as they are. The same goes for a helper that the test imports, for `pubspec.lock`, and for the SDK. `--force` tests everything; use it in CI and before a release.

## Several mutants at a time (`--jobs`)

The mutants are not put into your files. The package is copied, and each copy gets one test run at a time: with `--jobs 2` or more, and with any number of jobs where the mutants of a file are built into it (which is the default for a pure Dart package). This section is about the copies and about the mutants that get a start of the test runner of their own; [the next one](#the-tests-of-a-file-compiled-once-and-a-process-per-mutant) is about the ones that are built in.

1. Every mutant is made and checked by the analyzer in the package itself, as with one job. Only the ones that compile are given out.
2. When the first file has mutants to run, the package is copied to `.dart_tool/dart_mutant/work/1`, `…/2`, …: as many copies as there are jobs, or mutants if those are fewer. Nothing is copied when every result is taken from the last run.
3. For each file, the file and its tests are taken from the package as they are now, the tests are run without a mutant in every copy at the same time, and then each copy takes the next mutant of the file, runs the tests on it, and puts the file back.
4. The copies are removed at the end of the run, on an error and on SIGINT / SIGTERM / SIGHUP (the test runs are ended first, with the processes they started). What a run that was killed outright leaves is removed by the next run, before anything else.

**Your working tree is not written.** There is nothing to put back, whatever happens to the run, and an edit during the run cannot collide with a mutant. What the run tests is then a mix, though: each file and its tests as they are when its turn comes, everything else as it was when the copies were made. For a result you want to keep, leave the package alone until the run has ended.

The result does not depend on the number of jobs. The mutants, their numbers and their order in the report are those of a run with one job, and so are the statuses (measured, see [How long it takes](#how-long-it-takes)). The results of the last run are reused across any number of jobs, and `--only`, `--force` and a plan mean what they mean with one job.

**The default** is a quarter of the logical processors, at least 1 and at most 4 (`--jobs 1` on a machine with fewer than 8, 3 on one with 12). A test run is not one thread: the compiler, the test runner and the process that runs the tests are busy at the same time, so one job per processor makes every run slower than it is alone and gains nothing. See the measurements below; give `--jobs` when your machine is different, and in a container whose processors are limited (the number is the one the Dart VM reports, which can be the host's).

**What is not copied.** A directory with one of these names, wherever it is: `.git`, `node_modules`, `Pods`, `.gradle`, `.idea`, `.symlinks`. At the top of the package: `build`, `coverage` and `reports`. A `build` below one of the platform directories (`android`, `ios`, `linux`, `macos`, `web`, `windows`); a `build` elsewhere (`lib/src/build`) is source and is copied. Directly below a `.dart_tool`: `dart_mutant` (the copies are in there), `build`, `flutter_build` and `test_gates` (the private install of this tool that `test_gates` keeps). Everything else is copied, with the times of the files: `.dart_tool/package_config.json` (so that no `pub get` is needed in a copy: the package is named in it by a path relative to itself, and the packages of the pub cache and of the SDK by absolute ones), the snapshot of the test runner, generated files (`*.g.dart`), assets, fixtures. A symbolic link is copied as a link; one that points into the package points into the copy. A file of the run that is below a directory that is not copied is put into the copies by itself.

The copies are inside `.dart_tool`, so the analyzer of your editor, `dart analyze`, `dart format` and the test runners do not see them as part of the package, `git` ignores them, and `flutter clean` removes them.

**A member of a pub workspace** (`resolution: workspace`) has no package configuration of its own: the one of the workspace, above it, names every package relative to the workspace. Its copy is therefore made at the place the package has in a directory that stands for the workspace: `pubspec.yaml`, `pubspec.lock` and the files of `.dart_tool` of the workspace are copied, and everything else in the workspace is a symbolic link to the real thing. The other packages of the workspace are read from where they are; only the mutated package is read from the copy. What is said below of a `path:` dependency outside the package then holds for one outside the workspace.

**What cannot be run from a copy is run in place**, one mutant at a time, each with a start of the test runner of its own, as with `--one-by-one --jobs 1`, and a line on stderr says why:

- the **root of a pub workspace** (`workspace:`): its packages are inside it. A member that is not resolved (no `.dart_tool/package_config.json` above it) is run in place as well;
- a **`path:` dependency outside the package** (`path: ../shared`): it is written relative to the package, and a copy is somewhere else. A `path:` dependency inside the package (`path: packages/api`) is copied with it and is fine;
- a package inside the package that the package configuration names by an absolute path: a copy would still read it from the package, where no mutant is;
- a **file behind a symbolic link** (only that file): it would be written where the link points to;
- a file whose **tests do not pass in a copy** (only that file): they read a path that is not copied, or an absolute one. The run in place then says whether they pass at all;
- a package that **cannot be copied** (a file that cannot be read, a full disk): that file and the ones after it.

**It costs** one copy of the package per job (without `build/`: a few megabytes to a few tens, well under a second each), and one run of the tests without a mutant per copy and file instead of one per file.

## The tests of a file compiled once, and a process per mutant

A start of the test runner per mutant is where the time goes: the runner starts, the tests are compiled, and only then do they run. So the mutants of a file are **built into the file** once, each behind the same variable, the tests of the file are **compiled once** with them, and that program is **started once per mutant, each time as a process of its own**. (Building the mutants in is known as mutant schemata.)

A file with fewer than 25 mutants to run is left out of this, which the run at the top of this page shows: the 18 mutants of `example/lib/discount.dart` that compile each get a start of the test runner. For a file with more, the run says how many mutants were built in (`55 of 59 mutant(s) built in, …`), how many of them were killed by their process, and how many got a start of the test runner of their own after that, which is what lets a mutant survive.

The mutants, their numbers, the report and the exit code are those of a run with `--one-by-one`. **Only `Killed` is taken from these processes**; every other mutant gets a start of the test runner of its own before it is reported. That the statuses are those of a start of the test runner per mutant is required by a test of this package, on tests that are easy to get wrong ([`test/commands/hazards_test.dart`](test/commands/hazards_test.dart)), and it was measured on more (see [How long it takes](#how-long-it-takes)). It is not proven for every test there can be: what is not guaranteed is under [What can still go wrong](#what-can-still-go-wrong).

**For a pure Dart package.** The tests are run as a program, which `package:test` can do and `flutter_test` cannot: the mutants of a Flutter package are built in as well, and run another way, by the test runner itself ([below](#a-flutter-package-a-test-file-per-mutant-in-one-start-of-flutter-test)). Each mutant gets a start of the test runner, as with `--one-by-one`, in a package whose test command is not `dart test` (or ends otherwise: `-- dart test -p chrome`), or whose `dart_test.yaml` says more than the names of tags (see below).

### How a mutant is built in

The smallest expression or statement around a mutant becomes a choice between the mutant and the code that was there. This is a line of [`example/lib/discount.dart`](example/lib/discount.dart) as the tests are run on it, with four of its mutants:

```dart
  final rate = ($dartMutantActive == 11 ? (percent) : (percent.clamp(($dartMutantActive == 12 ? (1) : (0)), ($dartMutantActive == 13 ? (101) : $dartMutantActive == 14 ? (99) : (100)))));
```

- An expression becomes `($dartMutantActive == n ? (mutant) : (original))`, a statement `{ if ($dartMutantActive == n) { mutant } else { original } }`. Several mutants of one node are asked one after the other; a mutant inside the node of another is built into the original of that one.
- The variable `$dartMutantActive` is added at the end of the file, so no place in the file moves. It is a variable of the program. Nothing is passed to the compiler, and the file is compiled once for all its mutants.
- **The variable notices who reads it.** The program that runs the tests sets it before anything reads it. An isolate or a process that runs code of the file without having been started that way (`Isolate.run`, `compute`, a program the test starts) reads a variable that nobody set: no mutant is at work there, where a mutant that is written into the file is at work everywhere. The first such read writes a file (for that, `import 'dart:io' as $dartMutantIo;` is put behind the directives of the file), and when that file is there, nothing of these processes is used: every mutant of the file gets a start of the test runner of its own.
- **A place is only taken when the program stays what it was.** The analyzer is asked three things about a place before any test runs: the file compiles with the choice there; every expression outside the place has the static type it has in the file as it is (so the code without a mutant at work is compiled to what it was compiled to: the same inferred types, the same promotions, the same calls); and the same holds for the file with the mutant in place (so the code with the mutant at work is that mutant). When the smallest place fails (the condition of a null check would lose its promotion; `var x = a * b` would declare another type with `a / b` next to it), the next larger one is tried: the statement, the block around it, up to 4,000 characters. A statement that declares a name for the statements after it is never a place of its own.

### The program that runs the tests

A small program is written for the test file of the file, **in a working copy** and in a directory of the tool there (`.dart_tool/dart_mutant_driver/`, not next to the tests: code that lists the files of the package sees the files a start of the test runner shows it). It sets the variable to the mutant it is given as its argument and calls `main()` of the test file. It is compiled once, to a snapshot of the Dart VM that has run the tests without a mutant once (`dart compile jit-snapshot --enable-asserts`: the same VM and the same assertions as under the test runner, and nothing of that run is kept but compiled code), and then started once for the tests **without a mutant**, once per mutant, once more without a mutant after every 25 mutants, and at the end.

- **Every start is a process of its own**, as a start of the test runner is. Nothing is shared between two mutants that the usual way does not share either: not the program (the mutant is at work while the tests are declared, and when a top-level variable or a `static` field is first read), and not what a process has beside it (its id, its current directory, its exit code, what native code keeps).
- The tests are run the way `package:test` runs a test file that is started as a program, **without the test runner**: they are declared by `main()` of the test file and run in the process, by the engine that the test runner has too (`Engine` of `package:test_core`). What only the test runner reads is therefore not in force: see [What cannot be built in](#what-cannot-be-built-in) for what that excludes.
- The test runner ends the isolate of a test file when its tests have run. The program does the same when no test failed: it ends its process a moment after its last test, whatever timer or port a test left behind.
- After the first test of a mutant that fails for good, nothing is run that `dart test --fail-fast` does not run either, which is what the tool gives the test runner: no other test, with its `setUp` and `tearDown`, and no `setUpAll` or `tearDownAll` of a group that comes later. The engine is told what `--fail-fast` tells it under the test runner, so the files that the tests of a killed mutant leave in the package are those that a start of the test runner leaves.

**How a test went is not read from what the process prints.** The program writes it down itself, in a file of the tool: that it was loaded, that it declared its tests, and after every run of a test, when its `tearDown`s have run, whether the test passed. (It asks `package:test` where the test runs, through `Invoker` of `package:test_api`. Neither that nor the engine of `package:test_core` is part of the API of its package: with a version in which one of them is gone or has changed the program does not compile, and every mutant gets a start of the test runner of its own.) Nothing a test or the code under test prints can be taken for such a line. No result is taken from the output of the process; it is only asked what a start of the test runner would be read as with it (see the table), and that can only send a mutant to a start of the test runner.

**The exit code of the process has to say the same.** The program ends with another exit code than 0 when its tests did not all pass, as `package:test` ends a test file that is started as a program. A failure that only one of the two sides has is none: see the table.

### What is taken from it, and what is not

| What the process of a mutant shows | What happens |
| ---------------------------------- | ------------ |
| The program wrote down that a test failed, its process ended with another exit code than 0, and the tests without a mutant passed before it and after it | `Killed` |
| No test failed | The mutant gets a start of the test runner of its own, and is reported as that run says. **`Survived` is always the verdict of a start of the test runner** |
| The process ended with another exit code than 0, and no test was written down as failed: a `setUpAll` or `tearDownAll` that fails, tests that cannot be declared (`main()` throws), an error that arrives when its test has ended, a test that ends the process | The same: the two sides do not agree |
| A test was written down as failed, and the process ended with 0 (or the test passed when it was tried again, `retry`) | The same |
| A test failed and the exit code agrees, but what the process printed has the form of a compiler error (`a.dart:3:4: Error: …`, in the message of a failing `expect`, say) | The mutant gets a start of the test runner of its own. That run is read as `CompileError` when its output has that form, as with `--one-by-one` and as 0.1 did: the status is the one of that run, right or not |
| The process did not end | The limit is three times the first run of the tests without a mutant, plus 5 seconds (shorter than that of a start of the test runner, which judges the mutant after this). The process is ended with what it started, and the mutant gets a start of the test runner of its own, which decides whether it is a `Timeout`. A test that waits for something that never comes gets there: a program gives a test 30 seconds, where the tool gives it 10 |
| The process held more memory than its limit, see [Memory limit](#memory-limit) | The same: it is killed at once, and the mutant gets a start of its own, which measures it by itself |
| Code of the file ran in another isolate or process than the tests (see above) | Nothing these processes showed is used. Every mutant of the file gets a start of the test runner of its own, and a line says so |
| The tests do not pass without a mutant, at the start (they cannot be run this way) or later (something outside the program was left behind): a test failed, the two sides do not agree, or other tests ran than the first time | The same |
| Every mutant of the file is killed | The tests are run once the usual way, without a mutant, before that is believed |

### What cannot be built in

Run with a start of the test runner of their own, and counted in the line of the file (`3 cannot be built in (…)`):

- **A constant.** The element of a `const` list, map, set or record, the default of a parameter, the argument of a `const` constructor, a `case` of a `switch`, a value of an `enum`: a choice made while the program runs is no constant. (Some of them are counted as "does not compile with a choice there": the line gives the reason as the tool found it.) Where a statement around the constant can take the choice it does (`return const [1, 2];`); in a top-level `const` nothing can.
- A place where every choice changes the program (see above) and no statement around it is small enough.
- A mutant that compiles in the program by itself but not with the mutants that are already in it (`does not compile together with the other mutants`). Two mutants that each take away one of two assignments to a variable are each a program; with both built in, the compiler sees a way on which the variable has no value, although no run ever takes it.
- A whole file: a `part of` file (the program has to import the file to set the variable), a file that starts with a byte order mark, a file that uses a name that starts with `$dartMutant`.
- The tests of a file, when they cannot be called as the test runner calls them: no `main()`, a `main` that takes arguments or is `async`, an annotation on the library (`@Timeout`, `@TestOn`, `@Retry`, `@Tags`, `@Skip`: it is for the test runner, which is not there). A line on stderr says which.
- **A file with more than one test file.** One start of the test runner runs them in one process, each in an isolate: they share what belongs to a process (its current directory, its exit code, a file with its id in the name), and a test of one can pass because of what a test of the other did. With a process each it would fail, and a mutant would be killed that survives under the test runner.
- **A file that asks which program runs it, or whose test does**: `Platform.script`, `Platform.executableArguments`, `Platform.packageConfig`, the `debugName` of an isolate. Under the test runner the tests run in an isolate that the runner started and named, from a file of the runner; here they are the program itself. Only these names are looked for, in the file and in its test.
- A whole package:
  - a package whose test command does not end in `dart test` (for a Flutter package see [below](#a-flutter-package-a-test-file-per-mutant-in-one-start-of-flutter-test));
  - one whose `dart_test.yaml` says more than the names of tags (a timeout, `retry`, a tag with settings, platforms: the test runner would apply that to a mutant, and a program does not read the file). A line on stderr says so;
  - one whose package configuration does not have `test` and `test_api`;
  - one that cannot be run from a working copy (the root of a pub workspace, a `path:` dependency outside the package).
- A file whose results are taken from the last run. Only its `Timeout`s are measured again, each with a start of the test runner of its own.

The initializer of a top-level variable or of a `static` field is no exception: it runs once in a process, and every mutant has its own.

### With `--jobs`

The processes are started in the working copies of `--jobs`: when a file has more than 4 mutants to build in, they are shared out between copies, one for every 4 mutants and up to as many as there are jobs, and in each copy the tests are compiled and the mutants are run one after the other. The mutants that are left for a start of the test runner are then run in the same copies, as many at a time as there are jobs. With `--jobs 1` there is one copy, and nothing is written to your files; a file that cannot be run from a copy (behind a symbolic link, or with tests that fail there) is run in place, one start of the test runner per mutant.

`--plan`, `--only`, `--force`, `--report`, `--html`, `--shard`, the results of the last run and the lock mean what they mean with `--one-by-one`. A part of a run (`--shard`) builds in the mutants of that part only, and the parts are put together by `merge` as always. The results of the last run say which way they were measured: a run with `--one-by-one` does not reuse what a run without it found, and the other way round, so that a result can be checked by running the other way.

### What can still go wrong

- **The tests are run without the test runner.** What the test runner does beyond calling the tests is not done: a `dart_test.yaml` in a directory above the package or in your home directory, options that you give `dart test` through the environment, and whatever a later version of the test runner adds. The files and settings the tool knows of keep a package out (see above); the tests without a mutant have to pass both ways; and only `Killed` is taken. A mutant that a test kills as a program and not under the test runner would still be reported as `Killed`.
- **What is outside the processes is shared**, as it is between two starts of the test runner in the same working copy: the files a test writes stay for the tests of the next mutant. The tests without a mutant in between find what stays until they run. Which mutant ran before which in a copy is not the same both ways, and with more than one job not from run to run: tests whose result depends on what an earlier run left in a file give a result that depends on the order, with `--one-by-one` as well.
- **The choices are checked one by one.** That the program keeps its static types is asked of every choice alone; of all choices of a file together only that they compile.
- **The program is not the test runner, and code can tell.** The file and its test are searched for the names that ask (see above); a library they import is not. The stack is another one as well (the frames below a test, and how many there are), and so is the directory `.dart_tool/dart_mutant_driver/` of the working copy, which is there while these processes run. Code that goes another way for any of that, with a mutant and not without, can be killed here and survive a start of the test runner.
- **The file under test is another text**: with every mutant built in, where a start of the test runner has the one mutant written into it. Code that reads the source of the file under test while its tests run sees the difference.
- **It does not always pay.** The tests are compiled and run without a mutant before the first mutant, which a file with few mutants does not get back: **a file with fewer than 25 mutants to run (those that compile, of this part with `--shard`) is not built in**, each of its mutants gets a start of the test runner from the beginning, and a line says so (`18 mutant(s) to run, fewer than 25: not built in, …`). A mutant that survives costs its tests in a process and then a start of the test runner. A file whose mutants mostly survive, or mostly cannot be built in, takes about as long as with `--one-by-one`; so does a file whose tests take seconds, where the time was never the start of the runner.
- **A test whose result depends on how long something takes.** The program is compiled with the code of one run of the tests already compiled in, and has no test runner to start: the same code is faster in it. A test that only passes because a first call takes a measurable time (`expect(watch.elapsedMicroseconds, greaterThan(0))`) can fail here and pass under the test runner, and nothing in the file says so.
- **A test that is slow because the machine is busy** fails as it does under the test runner; when that is a test without a mutant, the whole file falls back to a start of the test runner per mutant.

If the statuses of a file differ between a run with `--one-by-one` and one without, that is a bug to report.

### `--schemata` was withdrawn

`--schemata` of 0.1.0 built the mutants in as well, but ran the tests on all of them in **one process and one isolate**, once per mutant. 0.1.1 withdrew it, and the option is still refused (exit code 2, nothing is run). **Do not trust a `Killed` from a run of 0.1.0 with `--schemata`**: run again with a later version, or with 0.1.0 without the option and with `--force` (it reuses the results of its last run whichever way they were measured).

Tests leave things behind in their isolate, and the code under test can be what clears them:

```dart
// lib/registry.dart
final _names = <String>[];

void clearNames() {
  _names.clear();
}

void register(String name) {
  _names.add(name);
}

int get registered => _names.length;
```

```dart
// test/registry_test.dart
void main() {
  setUpAll(clearNames);

  test('registers one', () {
    register('a');
    expect(registered, 1);
  });

  test('registers another', () {
    register('b');
    expect(registered, 2);
  });
}
```

Take the mutant `{ _names.clear(); }` → `{}`. In a run of its own the program has just started, there is nothing to clear, and both tests pass: `Survived`, which is the result (no test says what `clearNames()` is for). In the one isolate of 0.1.0 the tests of this mutant started with the names the rounds before had registered, the first test found more than its one, and the mutant was reported as `Killed`: a run on this file ended with `OK` and exit code 0 where it ends with a survivor and exit code 1. The tests without a mutant could not show it, because without a mutant the code that clears is at work.

With a process per mutant there is no round before: this mutant starts with an empty list, as in a start of the test runner of its own. (An isolate per mutant in one process is not enough: what the tests leave behind can be outside the program and still belong to the process, as a file with the process id in its name does. That is `ledger` below.) The package above is one of the files of [`test/fixtures/hazards`](test/fixtures/hazards), with a counter that the first test resets, code that runs in another isolate, a table that is computed once, tests that are declared from the code under test, a test that leaves a timer running, a `tearDown` that throws, a `tearDown` and a `setUpAll` that leave a file behind when they are run after a test failed, a `setUpAll` that fails, a test that changes the current directory, one that leaves the exit code of the process behind, a file with two test files, tests that compare what the code under test says in their isolate with what it says in another isolate and in another process, failures outside the body of a test (while the tests are declared, in a `tearDownAll`, when the test has ended, a callback that is never called, a test that passes when it is tried again), a mutant that ends the process of its tests, and tests that leave a file behind that belongs to their process. [`test/commands/hazards_test.dart`](test/commands/hazards_test.dart) runs all of them both ways and requires that every mutant has the id, the mutator, the replacement, the place and the status of a start of its own; it names the mutants that a shared start would kill by mistake, and holds how many mutants of each file were built in, killed in the shared start, and left for a start of their own.

## A Flutter package: a test file per mutant, in one start of `flutter test`

The tests of a Flutter package cannot be run as a program of their own: they need `flutter test`. But `flutter test` gives **every test file a process of its own**, and compiles all the test files of one start with one compiler that stays. So the mutants of a file are built into it as [above](#how-a-mutant-is-built-in), every mutant gets **a test file of its own** that puts it to work and calls the `main` of the test file, and **one start of `flutter test`** in a working copy runs these files one after the other:

```
flutter test --no-pub --concurrency=1 --timeout 10s --reporter json --file-reporter json:<file> <a test file per mutant>
```

The run says so, file by file (these are lines of a run on the package of [`test/fixtures/flutter_hazards`](test/fixtures/flutter_hazards)):

```
  lib/measure.dart: 26 of 26 mutant(s) built in, each run by a test file of its own, in one start of "flutter test --no-pub --concurrency=1 <a test file per mutant>", 3 at a time
  lib/measure.dart: 23 killed with the mutants built in; 3 not killed that way get a start of their own
  lib/measure.dart: 3 of 26 mutant(s) with "flutter test --no-pub --fail-fast --timeout 10s test/measure_test.dart", 3 at a time
```

The mutants, their numbers, the report and the exit code are those of a run with `--one-by-one`, and the rules are those of a pure Dart package:

- **Only `Killed` is taken from that start**: a mutant of whose test file a test failed, as the report of the test runner says in the file it writes (`--file-reporter`; nothing a test prints gets into that file, and the output only says that the start is still going on). Every other mutant gets a start of `flutter test` of its own, with `--fail-fast`, as before: one whose tests passed, whose test file could not be loaded, of which a `setUpAll` or a `tearDownAll` failed, of which a test ran out of time or failed when it had ended, and one whose tests print the form of a compiler error (a start of its own is read as `CompileError` then). `Survived`, `Timeout` and `CompileError` are always the verdict of a start of its own.
- **The tests without a mutant are run in the same start**, first, after every 25 mutants and last, each time by a test file like those of the mutants. When they do not pass there, nothing of the start is used for the file; when the first of them does not pass, or leaves or changes a file in the package, that is known as soon as it has ended (the report is read while the start runs), and the starts of the file are ended at once, in all the working copies. A mutant only counts when they passed after it.
- **A start that goes on for too long without a test starting or ending is ended** (a loop that gives nothing else a turn is not ended by the time limit of a test), and so is one that holds too much memory. What the report says of the test files before the one it was at is used, the mutant it was at gets a start of its own, and the mutants after it are started again, up to 8 times in a working copy.
- **A start that ends otherwise than its report says** (another exit code, a test file that is not in it) is not used at all.
- Code of the file that runs in another isolate (`compute`) is noticed, as above, and the file is given up: as soon as it has run there (that is looked for whenever a test starts or ends), the starts of the file are ended, and each of its mutants gets a start of its own.
- One test file at a time in a working copy (`--concurrency=1`): the test files of two mutants would share the files of the package. With `--jobs` there is one such start in each of several working copies, one for every 10 mutants of the file.

**What is different from a start per mutant, and what is done about it.** A start per mutant has `--fail-fast`: after the first test that fails, nothing else of the test file runs. The one start for many mutants cannot have it (the first failing test of one mutant would end the run for all of them), so a test file of which a test has failed **is run to its end**: its other tests, their `setUp`s and `tearDown`s. That changes nothing about the mutant itself, which is `Killed` by its first failing test either way. It can change **what is left in the working copy for the mutants after it**: a later test that fails as well and leaves a file behind, where a start with `--fail-fast` would never have run it. A mutant that only fails on such a file would be killed by mistake. So:

- before its tests run, the test file of a mutant compares what is in the working copy (the names of the directories, and the names, sizes and times of the files, without `.dart_tool` and `build`) with what the first test file found. When it is not the same, **it does not run its tests**, and the mutant gets a start of its own. The run says how many (`…; 14 of them were not run for a file the tests before them left or changed in the working copy`);
- tests that leave or change a file when they pass, without a mutant, are no tests to run many mutants in a row with: the file is given up;
- a working copy in which something was left or changed **is made again** before the mutants that are left get their starts.

The file `shelf` of the fixture is there for this: a test that leaves a file when it fails after another test has failed, and three mutants that survive unless that file is there. Without the first of these measures one of them is reported as `Killed`, and without the last another mutant changes its status; the test fails in both cases.

Each mutant gets a start of `flutter test` of its own, as with `--one-by-one`, and a line says why, for:

- a file with fewer than 8 mutants to run;
- a test command that is not `flutter test` (after any prefix, `fvm flutter test`) followed by nothing but `--no-pub`, `--pub`, `--dart-define=…` and `--dart-define-from-file=…`: anything else could say which tests are run, how many at a time, or how they are reported;
- a file with more than one test file (a start of its own runs them at the same time, each in its process);
- a test file with an annotation on its library, without a `main()` or with a `main` that takes arguments (one that is `async` is fine: the test runner waits for it), or one that asks which program runs it, as above;
- a test file that has a `flutter_test_config.dart` of its own below the top of the package while there is another at the top. (With one of them, the test file of a mutant is started through the one a start of its own uses.)

A `dart_test.yaml` is no obstacle here: the tests are run by the test runner, which reads it.

**What can still go wrong.** The test file of a mutant is not the test file: it is in `.dart_tool/dart_mutant_flutter/` of the working copy, so what depends on where the test file is (a golden file next to it) is not found from there; when the tests without a mutant do not pass for that, the file is given up. What is outside the package is not compared (a file in the temporary directory of the system, a port), as it is not between two starts of the test runner. The tests of a working copy run one after the other, where a start per mutant runs alone: which mutant came before which is not the same both ways, as [above](#what-can-still-go-wrong). And the file under test is another text, with every mutant built in.

That the statuses are those of a start per mutant is required by a test of this package ([`test/commands/flutter_hazards_test.dart`](test/commands/flutter_hazards_test.dart)), for every mutant of the 11 files of that fixture, both ways. It needs `flutter` on the PATH, and has a job of its own in CI.

**How long it takes.** Measured with Flutter 3.47 on a Mac with 12 logical processors that was busy with other work (load averages between 6 and 11), with `--force`, one run each way, on three files of the fixture whose tests have nothing special about them (`measure`, `priced`, `label`: 51 mutants, of which 47 were killed in the one start):

| `--jobs` | `--one-by-one` | Default |
| -------- | -------------- | ------- |
| 1        | 79 s           | 39 s    |
| 3        | 39 s           | 30 s    |

- A test file of a mutant took about half a second in the one start, where a start of `flutter test` took one and a half to three seconds. The start itself took about five seconds until the first test file had run, in every working copy that was used: with few mutants in a file, and several jobs, that is most of the time.
- **The whole fixture was slower by default**: 124 mutants in 11 files with `--jobs 4` took 191 s by default and 155 s with `--one-by-one`, in the run of the test. Most of its files are there for what cannot be taken from the one start, and that costs twice: every mutant of `outside` that is left costs its test file in the one start and then a start of its own (44 s against 24 s for the file), a mutant that never ends is waited for both times (`steps`, 60 s against 51 s), a file that is given up has had the beginning of its start for nothing, until its first test file had run (`background`, 13.5 s against 11.8 s; 17.7 s when the start was left to run all its test files), and after the first mutant of `shelf` that leaves a file the others are not run there (17 s against 9 s). The files with ordinary tests were faster in that run as well (`measure`, 14 s against 19 s; `label`, 10 s against 13 s).
- So what is gained depends on the tests: most on files with many mutants that a test kills, little or nothing on a file with a dozen mutants and several jobs, and time is lost on a file whose mutants mostly survive or cannot be judged in the one start.

## A run in several parts (`--shard` and `merge`)

One file with many mutants, or with slow tests, takes as long as it takes: `--jobs` is limited by the processors of one machine. `--shard <i>/<n>` divides the mutants of **each file** into `n` parts and runs part `i`, so that `n` machines (the jobs of a CI workflow) can each take one, and `dart_mutant merge` puts their reports together into the report of the whole run.

```
$ dart_mutant run lib/discount.dart --shard 1/2 --report reports/parts/1.json
  lib/discount.dart: 9 mutant(s) to run, fewer than 25: not built in, a start of the test runner for each
  lib/discount.dart: 9 of 22 mutant(s) with "dart test --fail-fast --timeout 10s test/discount_test.dart", 3 at a time (2 do not compile)
  lib/discount.dart: 11 of 22 mutants / killed 8 / survived 1 / timeout 0 / compile error 2 (2 found before the run) (5.9s)
dart_mutant run: 1 surviving mutant(s)
  - lib/discount.dart:7:30 / NumberLiteral / 0 → 1 (Survived)
dart_mutant run: FAILED (shard 1/2: 11 of 22 mutants / killed 8 / survived 1 / timeout 0 / compile error 2 (2 found before the run))
$ dart_mutant run lib/discount.dart --shard 2/2 --report reports/parts/2.json
  lib/discount.dart: 9 mutant(s) to run, fewer than 25: not built in, a start of the test runner for each
  lib/discount.dart: 9 of 22 mutant(s) with "dart test --fail-fast --timeout 10s test/discount_test.dart", 3 at a time (2 do not compile)
  lib/discount.dart: 11 of 22 mutants / killed 8 / survived 1 / timeout 0 / compile error 2 (2 found before the run) (5.9s)
dart_mutant run: 1 surviving mutant(s)
  - lib/discount.dart:8:39 / MethodExpression / round → ceil (Survived)
dart_mutant run: FAILED (shard 2/2: 11 of 22 mutants / killed 8 / survived 1 / timeout 0 / compile error 2 (2 found before the run))
$ dart_mutant merge reports/parts/1.json reports/parts/2.json --report reports/mutation/mutation.json
  lib/discount.dart: 22 mutants / killed 16 / survived 2 / timeout 0 / compile error 4 (4 found before the run)
dart_mutant merge: 2 surviving mutant(s)
  - lib/discount.dart:7:30 / NumberLiteral / 0 → 1 (Survived)
  - lib/discount.dart:8:39 / MethodExpression / round → ceil (Survived)
dart_mutant merge: FAILED (2 part(s) merged: 22 mutants / killed 16 / survived 2 / timeout 0 / compile error 4 (4 found before the run))
```

(That is [`example/`](example/) again.)

**Which mutant is in which part.** The mutant with the number `k` of a file (the `k` of its id `lib/a.dart#k`, from 0) belongs to part `k mod n`, plus one: with `--shard 1/4` the mutants 0, 4, 8, …. The numbers are the same in every run of the same source, whatever `--jobs`, the order of the files and the results of the last run are, so every mutant belongs to exactly one part. The syntax mutants come first and the typed ones after them, both in the order of the source, so each part gets its share of every region of the file and of both kinds. A mutant that does not compile is reported by the part it belongs to, like any other; it costs that part no test run.

Every part makes and checks **all** mutants of a file (it has to, to number them), and a part that has a mutant to run first runs the tests without a mutant. That is what a part costs before its first mutant: the same as a whole run. What is divided is the test runs on the mutants. The first line of a file counts the part's own mutants (`9 of 22 mutant(s) … (2 do not compile)`: nine to run, two that do not compile, of 22 in the file).

**The report of a part is not a result.** It is a valid report in the same schema, and it lists every mutant of the file, but the mutants of the other parts have the status `Pending`, and `config.shard` says which part it is:

```json
"config": {"mutatorsVersion": 2, "shard": {"index": 2, "count": 2, "notTested": []}}
```

A tool that judges a report must not pass a `Pending` mutant ([`test_gates`](https://pub.dev/packages/test_gates) fails it: a mutant that was not evaluated proves nothing). The last line of a run with `--shard` says `shard 2/2:` and how many of the mutants were its own. The exit code of a part is about its own mutants only.

### `merge`

```bash
dart_mutant merge <part.json>... --report <path> [--html <path>]
```

reads the reports of the parts `1/n` to `n/n` of one run and writes the report that the run would have written without `--shard`: the same files, mutants, ids, order and statuses (and `duration` as each part measured it). It prints the counts, the survivors and the totals like a run, and its exit code is 0 when no mutant survived and 1 when one did. It needs no package, and runs nothing.

**It refuses parts that are not all the parts of one run**, with exit code 1 and without writing a report (the report and the page that were at `--report` and `--html` are removed before the parts are looked at, so nothing old can be read as the result; wrong usage, exit code 2, changes nothing):

```
$ dart_mutant merge reports/parts/1.json --report reports/mutation/mutation.json
dart_mutant merge: the parts are not the parts of one run
  - shard 2/2 is missing
dart_mutant merge: FAILED (nothing was merged)
```

- a file that is not the report of a part (the report of a whole run, or anything else);
- a part that is missing (the first twenty are named), or given twice;
- parts of different divisions (`1/2` and `2/4`);
- a part that was written by another version of this tool or of its mutators than the one that merges;
- parts with different files, another source of a file, or other mutants (a part of another state of the file, or made with other dependencies);
- a mutant that its own part did not evaluate, or that another part gave a status, or a status, a place or a duration that a report of this tool cannot have;
- a file that could not be mutation tested in a part (no test, tests that fail without a mutant, …). Such a file is not in a report, so each part names it in `config.shard.notTested`.

A part that did not run must not pass for mutants that were killed: that is what these checks are for.

**What is not checked: the tests.** A part does not say which test files and which test command it was run with, so parts of the same source that were run with different tests fit together. Run the parts from one commit and with one command; the jobs of one workflow run do.

### With the other options

- `--jobs`: as without `--shard`, within the part.
- `--plan`, files and globs: every part has to be given the same ones. `merge` notices when the files differ.
- `--only`: the part has the files of this run and nothing else. What an earlier report says about other files is not kept in a part, and a run without `--shard` keeps nothing of a part.
- `--force` and the results of the last run: a part reuses the results it finds for its own mutants, and what it leaves in `.dart_tool` says which mutants are still without one, so the parts of one run can also be run one after the other in the same checkout, and a run without `--shard` after them only runs what is left. In CI give `--force`, as for any run there.
- `--html`: the page of a part shows the part (title `Mutation report, shard 2/4`); the other mutants are shown as pending. `merge --html` writes the page of the whole run.
- `--shard 1/1` is the whole run, written as a part.

### In CI

**One part per checkout.** [One run at a time has a package](#one-run-at-a-time-in-a-package), so two parts cannot run side by side in the same directory: the second is turned away. `--shard` is for jobs that each have a checkout of their own. For example with GitHub Actions:

```yaml
jobs:
  part:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false
      matrix:
        shard: [1, 2, 3, 4]
    steps:
      - uses: actions/checkout@v4
      - uses: dart-lang/setup-dart@v1
      - run: dart pub get
      - run: dart pub global activate dart_mutant
      # Exit code 1 is a survivor of this part: that is judged below. A part
      # that wrote no report is noticed below as well, because it is missing.
      - run: dart pub global run dart_mutant run --plan mutation-plan.json --force --shard ${{ matrix.shard }}/4 --report part.json || test $? -eq 1
      - uses: actions/upload-artifact@v4
        with:
          name: mutation-part-${{ matrix.shard }}
          path: part.json

  mutation:
    needs: part
    if: always()
    runs-on: ubuntu-latest
    steps:
      - uses: dart-lang/setup-dart@v1
      - run: dart pub global activate dart_mutant
      - uses: actions/download-artifact@v4
        with:
          pattern: mutation-part-*
          path: parts
      - run: dart pub global run dart_mutant merge parts/*/part.json --report mutation.json --html mutation.html
```

The number of parts is in two places there (the matrix and `/4`); `merge` fails when they disagree, or when a job is added to one and not to the other. The last job is the one to require: it fails when a part is missing, and when a mutant survived.

How much it gains depends on what a part costs before its first mutant (the checkout, `pub get`, the analysis of all mutants, the tests without a mutant) against the time of the test runs it takes over. See [How long it takes](#how-long-it-takes) for this package.

## One run at a time in a package

A run takes a lock on `.dart_tool/dart_mutant/lock` before it changes anything: before it removes the report of the last run, and before it puts back what a killed run left. A second `dart_mutant run` in the same package, with any number of jobs, ends with exit code 1 and changes nothing:

```
dart_mutant run: another dart_mutant run is at work in this package (pid 65398, started 2026-10-11T22:29:56.240946Z). Nothing was run or changed; run again when it has ended (the lock is .dart_tool/dart_mutant/lock)
```

It is a lock of the operating system on that file (`fcntl` on macOS and Linux), which the run holds for as long as it lives. The operating system gives it up when the process ends, however it ends, so a run that was killed never has to be told from a running one by its process id, and no stale lock has to be removed by hand. The process id and the time in the file are only there for the message; the file itself stays. On a file system without such locks (some network mounts) a run does not start, and says that the file cannot be locked.

Wrong usage (exit code 2) is reported without the lock.

## Your files during a run in place

With one job and a start of the test runner per mutant (`--jobs 1` with `--one-by-one`, or with a package whose mutants are not built in, such as one whose test command is neither `dart test` nor `flutter test`), and in a package that cannot be copied, the files are changed **in place**, one mutant at a time, one file at a time. Do not edit a file that is being mutated, commit, or switch branches while it runs.

- Before the first mutant goes into a file, the file is copied to `.dart_tool/dart_mutant/backup/<path>`. Every mutant, and the original after it, is put in place by writing a file next to the backups and renaming it over the file, so the file is never half-written. The bytes are put back as they were (line ends, a byte order mark).
- The mutant is taken out after every test run, when the tool itself throws, and on **Ctrl-C (SIGINT), SIGTERM and SIGHUP**: the test run is ended first, with the processes it started, then the file is put back, then the tool exits with 130 / 143 / 129 without a report.
- A run that is killed outright (SIGKILL, power loss) leaves one mutant in one file. The next run takes the lock, puts the file back from the backup before it runs anything, and says so. Until then `git diff` shows the mutant.
- A file is only put back when it is exactly what the run left: each mutant is noted in `.dart_tool/dart_mutant/placed/<path>` before it goes into the file, and the file is compared with that note. When a file is saved by somebody else during the run, or edited after a run was killed, it is left as it is, the run stops with exit code 1, and the message names the backup.
- Putting a file in place by renaming keeps its bytes, not its mode, its extended attributes or its hard links. A file that is a symbolic link is changed where it points to (also when that is outside the package), which has to be on the same file system as the package's `.dart_tool`. A file that is not valid UTF-8 is not touched.
- The backup is in `.dart_tool`: do not run `flutter clean` between a run that was killed and the next run, or the mutant stays in the file unnoticed.

## The report

`reports/mutation/mutation.json` (or `--report`) is written in the [mutation-testing-elements JSON schema](https://github.com/stryker-mutator/mutation-testing-elements/tree/master/packages/report-schema), version 2: the schema the Stryker mutation testing tools write. `dart_mutant` is not one of those tools and is not affiliated with them; it writes the same format so that what reads that format can read this report.

At the top `schemaVersion`, `thresholds`, `framework` (`dart_mutant` and its version) and `config` (`mutatorsVersion`, a number that changes when the mutators would make other mutants of the same source; and `shard` in the report of [a part of a run](#a-run-in-several-parts---shard-and-merge)). For each file: `language` (`dart`), `source` (the file as it was mutated), and for each mutant `id` (`<path>#<number>`), `mutatorName`, `replacement`, `location` (1-based lines and columns, `end` exclusive), `status`, `duration` in milliseconds (0 when no test was run in this run: the mutant does not compile, its result is taken from the last run, or it belongs to another part), and `statusReason` for a compile error the analyzer found. `thresholds` is there because the schema requires it and only colours a viewer; see above for why this tool has none.

The numbers after `#` are stable for the syntax mutators (they come first, in the order of the source). The typed mutants follow, in the order of the source. A tool that keys on a mutant should use `mutatorName`, the replaced text and `replacement`, not the number.

### The report as a page (`--html`)

```bash
dart_mutant run lib/discount.dart --html reports/mutation/mutation.html
```

writes the same report as one HTML file: the list of the files with their counts, and for each file its source with every mutant at its place. A click on a mutant shows the change, its status, and for a mutant that does not compile the message of the analyzer.

The page is shown by the `mutation-test-report-app` element of [`mutation-testing-elements`](https://www.npmjs.com/package/mutation-testing-elements) (Apache-2.0, by the Stryker team). The report is in the page; the element is **not**: the page loads it from `cdn.jsdelivr.net`, in one fixed version and with its hash (subresource integrity), so a browser runs that file or nothing. Opening the page therefore needs a connection to that address. Without one the page says so, and the JSON report next to it is complete.

- The viewer starts with the survivors and the timeouts. `Killed` and `CompileError` are behind the checkboxes above the source.
- The percentages and their colours are the viewer's. This tool has no score and no threshold; the `thresholds` in the report are 100, so everything below is shown as not passed.
- The paths in the list are shown without the directory all files share (`discount.dart` for `lib/discount.dart` when every file is below `lib/`).
- A run with `--html` treats the page as it treats the report: the page of the last run is removed when the run starts, a run that is interrupted or has to stop writes none, and with `--only` the other files stay in it. A run **without** `--html` does not know the page of an earlier run and leaves it where it is, as old as it is; give `--html` every time, or delete the page.

## With `test_gates`

[`test_gates`](https://pub.dev/packages/test_gates) keeps the list and gives the verdict: `test-gates.json` names the files that must not be wrong, and says which surviving mutants are allowed, each with a reason. `dart_mutant` runs the mutants: it is given files and their tests, and knows no list and no allowance. **The two are used together; neither replaces the other.**

`test_gates` 0.2.0 and later starts this tool itself. `test_gates mutation` writes the gates and their tests into a [plan file](#which-files-and-which-tests), starts `dart_mutant run --dir <package> --plan <the plan> --report <the report>` (with `--force` when it is given it, `--only <path>` for every `--gate <path>`, and what follows its `--` handed on as it is, for example `-- --jobs 3` or `-- --shard 1/4`), and judges the report: which survivors the gates allow, and that no gate is missing. `test_gates all` runs its `check`, `test`, `timezones` and `mutation` in one start. This tool is installed once per machine for that (`dart pub global activate dart_mutant`), not added to the package.

Each version of `test_gates` names the versions of this tool it works with, asks for the version before every run (`dart_mutant --version`), and refuses any other with exit code 2: another version may make other mutants of the same source, and then the allowances no longer mean what they meant. `test_gates` 0.2.0 works with `dart_mutant` 0.1.1 and every later 0.1.x, and with nothing else: **it refuses `dart_mutant` 0.2.0.** To use this version through `test_gates mutation`, take a version of `test_gates` that names 0.2 (its README and changelog say which version goes with which); until there is one, stay on `dart_mutant` 0.1.1 there, or run the mutants with this version yourself and let `test_gates mutation-result` judge the report, as below. What `test_gates` relies on is the same in 0.2.0 as in 0.1.1: the arguments of `run`, the plan file, the report, the exit codes, what `--version` prints, and the last line.

What connects the two is the report, and the exit code of this tool is not the verdict (it is 1 for a survivor that a gate allows). `test_gates mutation-result --report <path>` judges any report in the schema this tool writes without running anything, so the mutants can also be run here by hand and judged there:

1. write the gates and their tests into a plan file,
2. `dart_mutant run --plan <plan.json> --report <path>`, or for a run in parts `dart_mutant merge` (exit code 1 with a report means that a mutant survived, or that a file could not be mutation tested; which survivors are allowed, and that no gate is missing from the report, is the next step),
3. `test_gates mutation-result --report <path>`.

[This package does that for its own gates](#the-gates-of-this-package), with a script. (`test_gates` 0.1.x had a mutation test of its own, the twelve syntax mutators in place and one mutant at a time, and did not start this tool.)

## Limitations

- **Only the mutated file is checked for compile errors.** A mutant that breaks another file is found when the tests are compiled, at the cost of a test run: `ReturnValue` in a function whose callers rely on an inferred type, for example. It is still a `CompileError`, without `statusReason`. In the measurements below it did not happen.
- **Types that cannot be resolved give fewer mutants.** A file whose generated part is missing, or that imports a package that is not resolved, is analyzed as far as it goes; a receiver without a type gets no `MethodExpression`.
- **`DateTime` mutants depend on the time zone.** `toUtc` ↔ `toLocal` cannot be noticed by a test that compares instants, or on a machine (a CI runner) whose zone is UTC.
- **Mutators that often give equivalent mutants.** `NumberLiteral` on a number that only has to be large enough (a buffer size, a number of retries that no test counts), `ConstantNumberLiteral` on a constant that is only passed on, `round` → `ceil` / `floor` and `toInt` → `round` on values that are whole anyway, `trim()` on text that has no blanks, `first` ↔ `last` on a list of one, `inDays` → `inHours` where only the sign is looked at, `toUpperCase` ↔ `toLowerCase` on digits. Of the syntax mutators, a limit that is written out by hand: in `n > max ? max : n` and `n < 1 ? 1 : n`, `>` → `>=` and `<` → `<=` change nothing, and neither does the number next to them in `length > 25 ? length - 25 : 0`; `min` / `max` / `take` say the same without such a mutant. A survivor of these is a question about the tests first, and sometimes the honest answer is that nothing can observe it.
- **Experiments are not enabled.** Because the analysis options are set aside, a package that needs `enable-experiment` is analyzed without it; the errors that gives are in the file before any mutant, so they are not counted against one, but the check is weaker there.
- **The analyzer has to know the SDK of the package.** This version uses `analyzer` 14.5. A package on an SDK with language features that analyzer does not know yet cannot be analyzed until this tool is updated.
- **Windows, and systems without `ps`.** The tool is developed and tested on macOS and Linux. On Windows only SIGINT is delivered, and the command is started through a shell. The processes a test run started are found with `ps`; where there is none (and on Windows) only the test runner itself is ended at a timeout or on a signal, and a test process that it started can be left behind, still running. The memory of a test run is measured with `ps` as well: there it is not limited, see [Memory limit](#memory-limit).
- **A start of the test runner for a mutant that is not killed in a process of its own.** The mutants that cannot be built into their file, and the ones no test fails on, cost a start of the test runner each. See [above](#the-tests-of-a-file-compiled-once-and-a-process-per-mutant).
- **Working copies.** Tests that depend on where the package is (an absolute path, a file in a directory that is not copied, a `path:` dependency outside the package, the root of a pub workspace) are run in place, one at a time, see [above](#several-mutants-at-a-time---jobs). The test runs of a run that was killed outright (SIGKILL) can go on until they end by themselves; the copies they run in are removed by the next run.
- **A test that is slow because the machine is busy fails like any other.** A test gets 10 seconds; with many jobs on a machine that is busy with other work, a test that needs seconds already can reach that, and its mutant is `Killed` although it would have survived. The time limit of a whole test run is guarded against this (the mutant is run again alone); the limit of one test is the test runner's. Use fewer jobs if the statuses differ between two runs.

## How long it takes

A mutant that is built into its file and killed by its own process costs the start of that process and its tests up to the first that fails: between one and two tenths of a second for a pure Dart package with quick tests. A mutant of a Flutter package that is killed by its test file in the one start for many costs about half a second ([above](#a-flutter-package-a-test-file-per-mutant-in-one-start-of-flutter-test)). A mutant that gets a start of its own (`--one-by-one`, a constant, a mutant no test fails on) costs that start: about a second for a pure Dart package and one to two seconds for a Flutter package on a quiet machine, more on a busy one. Mutants that do not compile cost milliseconds.

### With a start of the test runner per mutant (`--one-by-one`)

Measured with Dart 3.13 / Flutter 3.47 on a Mac with 12 logical processors (where the default is `--jobs 3`), with `--force`, on three files each of three packages, while the machine was busy with other work:

| Package                              | Mutants   | `--jobs 1`    | `--jobs 3`    |
| ------------------------------------ | --------- | ------------- | ------------- |
| Pure Dart, tests under `test/`       | about 130 | about 2 min   | about 1 min   |
| Flutter app, tests next to the files | about 70  | about 3 min   | about 1 min   |
| Flutter app, tests under `test/`     | about 140 | about 9 min   | about 4 min   |

- **The statuses of every mutant were the same for every number of jobs** that was tried (1, 2, 3, and 4 and 6 in two of the packages), and for the syntax mutators they were those `test_gates` 0.1.0 had found on the same files, mutant by mutant.
- No mutant reached the time limit of its test run, so none had to be run again alone.
- More jobs than a quarter of the processors gained little, and each test run got slower as the jobs went up, which is why the default stops there.

The gates of this package itself (see [Development](#the-gates-of-this-package)), on the same machine and as busy, measured with 0.1 when there were eleven of them: 11 files, about 1,700 mutants of which about 180 do not compile, about 35 minutes with `--jobs 3`. Nearly all of that is two files: their tests open an analysis session, or run two implementations side by side, and a mutant costs 5 to 8 seconds of a job there, against about a second and a half for the files with plain tests.

In the workflow of this package (hosted runners of GitHub Actions, `--jobs 2`, one job per gate), with 0.1, the gate with the slowest tests, 544 mutants of which 483 compile, took 54 minutes as one job. Divided with `--shard` into four jobs, each took 9 to 14 minutes, and the whole workflow 16 minutes from start to end. The four parts had 119 to 122 test runs each and still differed that much: one test run cost between 4 and 7 seconds from job to job. The jobs together took a little less time than the one (46 minutes against 54 in these two runs), so dividing cost nothing there; for a file whose mutants take seconds in total, the checkout, `pub get` and the tests without a mutant of every part would outweigh what is gained.

### With the tests compiled once, and a process per mutant

Measured on the same machine with `--force --jobs 3`, while it was nearly idle (load averages between 4 and 8 on 12 processors), one run each way:

| Package                                          | Mutants | `--one-by-one` | Default        |
| ------------------------------------------------ | ------- | -------------- | -------------- |
| [`example/`](example/) of this package, one file | 22      | 20 s           | 17 to 19 s     |
| The gates of this package, 16 files              | 2,799   | 26 min         | 15 min         |

- **The statuses of every mutant were the same either way**, report against report: the same mutants, places and statuses, for the 2,799 mutants of the gates and the 22 of the example, in the one pair of runs that was made. So they are for the files of [`test/fixtures/hazards`](test/fixtures/hazards), which a test of this package requires in every run of the tests.
- A file with quick tests whose mutants can nearly all be built in took a bit less than half the time (`merge.dart`: 45 s against 101 s for 264 mutants; `driver.dart`: 57 s against 136 s for 304).
- The gate that takes most of the time gained least (`typed_mutators.dart`: 5.8 min against 9.2 min): 179 of the 483 mutants of that file that compile are in `const` tables and cannot be built in, and its tests take seconds, which nothing here saves.
- A file with a handful of mutants lost a few seconds (`mutant.dart`, 7 mutants: 6 s against 4 s): the tests are compiled and run without a mutant as a program before the first mutant and, when a mutant is left for a start of the test runner, the usual way as well. Since then a file with fewer than 25 mutants to run is not built in, and takes what it takes with `--one-by-one`: this file, and the example.
- No file fell back as a whole, and no process had to be ended.

A second run without `--force` and without a change takes under a second, and makes no copy.

## Development

```bash
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

The code under `lib/src/` is not an API. What decides something is in pure functions: making the mutants (`syntax_mutators.dart`, `typed_mutators.dart`), numbering them, classifying a test run, building the report and reusing results (`mutation_run.dart`), the parts of a run and putting them together (`shard.dart`, `merge.dart`), the page (`html_report.dart`), the plan and the paths (`plan.dart`), the command line (`args.dart`), the rules of the working copies (`parallel.dart`) and of the lock (`lock_state.dart`), where a mutant can be built into its file and what the file is then (`schemata.dart`), and the program that runs the tests of a file on a mutant in a process of its own, the plan of its starts, and what its notes and its exit code mean together (`driver.dart`). The analysis session, the files, the copies, the lock and the processes are in `lib/src/io/`, and `lib/src/commands/` puts them together (`run.dart`, `merge.dart`; `built_in.dart` for the mutants that are built in).

The tests under `test/commands` start processes (the command line, with a stand-in for the test runner, and the real `dart test` on `example/`, on the package of `test/fixtures/hazards`, and on a package the test writes); they carry the tag `process`.

The one that needs the Flutter SDK carries the tag `flutter` as well ([`test/commands/flutter_hazards_test.dart`](test/commands/flutter_hazards_test.dart), on the package of `test/fixtures/flutter_hazards`): it is skipped when `flutter` is not on the PATH, takes several minutes, and has a job of its own in CI (`dart test --tags flutter`).

`tool/quick_check.sh` is the check before a push, in a few minutes: the analyzer, the formatter, the tests without the tag `process` (seconds), and the package of `test/fixtures/hazards` mutant by mutant, where every mutant has to have the status with the default that `--one-by-one` gives it (the tag `hazards`). The other tests that start processes take most of the time of `dart test`. CI runs everything on both SDKs: the tests that start no process and the gates in one job, the hazards in another, and the other tests in three parts beside them.

### The gates of this package

The pure files are listed in [`test-gates.json`](test-gates.json) as gates of [`test_gates`](https://pub.dev/packages/test_gates), with what each decides and what a mistake in it costs. What is not listed is in `candidates`, with the reason.

```bash
dart run test_gates check       # each gate has its test and imports nothing impure
dart run test_gates test        # 100% line and branch coverage of every gate
dart run test_gates selfcheck   # with unexecuted code in it, a gate fails
```

The mutation test of the gates is run by this package itself, and judged by `test_gates`:

```bash
dart run tool/self_mutation.dart                              # every gate
dart run tool/self_mutation.dart --gate lib/src/plan.dart     # one gate
dart run tool/self_mutation.dart --force                      # nothing from the last run
```

In the workflow ([`.github/workflows/mutation.yml`](.github/workflows/mutation.yml)) every gate is a job of its own, and the gates whose tests are slow are run in parts (`--shard`), which the last job puts together (`merge`) and judges. Which gates, and into how many parts, is written in one place, `_shards` in the script; the jobs are made from it and from `test-gates.json`:

```bash
dart tool/self_mutation.dart --matrix                                             # the jobs, as JSON
dart run tool/self_mutation.dart --gate lib/src/typed_mutators.dart --shard 1/7   # one part: run, not judged
dart run tool/self_mutation.dart --merge parts                                    # merge the parts of each such gate, and judge
```

The script turns the gates into a plan, runs `dart_mutant run --plan` from this checkout (report: `reports/mutation/mutation.json`, page: `reports/mutation/mutation.html`), and gives the report to `test_gates mutation-result`, which requires every mutant to be killed, not to compile, or to be listed under `equivalentMutants` / `expectedTimeouts` of its gate with a reason. Nothing had to be changed on either side for this: the report of `dart_mutant` is one `test_gates mutation-result` reads.

### The copy of the mutators of `test_gates` 0.1.0

`test/compat/test_gates_0_1_0_mutators.dart` is the file `lib/src/mutators.dart` of [`test_gates`](https://pub.dev/packages/test_gates) 0.1.0 (same author, MIT licence), unchanged below a header that says where it is from. `test/compat_test.dart` runs it and the syntax mutators of this package on the same sources and requires the same mutants. It is kept as it was published: do not edit or reformat it.

## Related tools

- [test_gates](https://github.com/t09tanaka/test-gates-dart) (pub.dev): gates for Dart and Flutter. A list of the files that must not be wrong, each one pure, covered completely, guarded by a negative control and by a verdict on a mutation report such as the one this tool writes.
- [test-gates](https://github.com/t09tanaka/test-gates) (npm `@t09tanaka/test-gates`): the same gates for JavaScript and TypeScript, with Stryker as the mutation tool.
- [contract-fixtures](https://github.com/t09tanaka/contract-fixtures) (TypeScript and Dart): shared request and response fixtures that keep an API and its clients in step.

## License

MIT
