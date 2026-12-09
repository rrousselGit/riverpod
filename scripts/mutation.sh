#!/usr/bin/env bash
# Mutation testing of the packages below, with the fork of dart_mutant in
# tools/dart_mutant: each lib/ file is changed in one small place at a time
# (a mutant), and its own test, the test/**/x_test.dart of lib/**/x.dart,
# must then fail. Each file must have as many surviving mutants as
# baselines/mutation.yaml lists for it (none if unlisted), and survivors are
# reported with whether that test even runs their line.
#
# The packages (see mutated_packages), and what differs for some:
# - packages/riverpod, riverpod_devtool_core, riverpod_generator and
#   riverpod_mcp: `dart test`.
# - packages/flutter_riverpod, hooks_riverpod and riverpod_sqflite:
#   `flutter test`.
# - packages/riverpod_devtool: `flutter test --platform chrome`, as its
#   tests only run on the web. A browser is started for every mutant, which
#   is slow, and no coverage is collected there, so its survivors are
#   reported without whether their line runs.
# - packages/riverpod_lint: its lints are tested through fixtures, as for
#   scripts/tested.sh: the test of lib/src/lints/x.dart is
#   test/plugin_test.dart of packages/riverpod_lint_flutter_test, when that
#   package has fixtures for it (test/lints/x.dart or test/lints/x/). Only
#   its tests of those fixtures are run, which it names after their files.
#
# By default, only the mutants on the lines changed since REF are run, so
# that a change pays for the code it touches rather than for the size of its
# files, and none of them may survive: the baseline counts the survivors of
# whole files, which such a run does not see. Blank and `//` comment lines do
# not count as changed. dart_mutant has no option for this, so it is first
# run without running a test, to list the mutants of the changed files, and
# the others are then marked as done in its state (see
# tools/repo_checks/bin/scope_mutation.dart).
#
# With --whole-files, every mutant of the files changed since REF, or whose
# test changed, is run instead, and each file must have as many surviving
# mutants as baselines/mutation.yaml lists for it (none if unlisted). The
# daily run of --all checks every file that way. Generated and
# directives-only files, and files without a test, are skipped.
#
# dart_mutant runs the mutants in copies of the package, several at a time,
# below the .dart_tool of the package. A file whose tests do not pass in a
# copy is mutated IN PLACE instead, one mutant at a time. So do not edit,
# commit or switch branches while it runs, nor run other checks. An
# interrupted run puts the files back; one that was killed is put back by the
# next run.
#
# A run can be divided over several machines: each runs its part with
# --shard, and one more puts the parts together with --merge and checks them.
#
# Usage: scripts/mutation.sh [-p PACKAGE]... [--base REF | --all]
#                            [--whole-files] [--shard I/N | --merge DIR]
#                            [--update-baseline]
#   -p, --package PATH   Only this package (repeatable; default: all of
#                        them, one after the other).
#   --base REF           Ref to compare against (default: origin/master;
#                        fetched if missing).
#   --all                Every mutant of every file.
#   --whole-files        Every mutant of the changed files, checked against
#                        the baseline.
#   --shard I/N          Only run part I of N of the mutants of each file,
#                        and write it to
#                        .dart_tool/mutation/parts/<package name>-part-I.json
#                        at the root of the repository, without checking it.
#   --merge DIR          Mutate nothing: put the parts
#                        DIR/<package name>-part-*.json of a run with --shard
#                        together, and check them. Give it the same files as
#                        the parts (--base or --all, and --whole-files).
#   --update-baseline    Set the entries of the mutated files in
#                        baselines/mutation.yaml to their number of
#                        survivors, instead of checking them. Implies
#                        --whole-files.
#
# The report of each package is left in its .dart_tool/mutation/, as JSON
# and as a page for a browser.

set -uo pipefail
# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"

mutated_packages="packages/riverpod packages/flutter_riverpod
  packages/hooks_riverpod packages/riverpod_generator packages/riverpod_lint
  packages/riverpod_sqflite packages/riverpod_devtool
  packages/riverpod_devtool_core packages/riverpod_mcp"
# The fork of this repository, which has mutators of its own. A change to
# its mutators may make other mutants of the same code, which would change
# what the baseline counts.
dart_mutant() { dart "$ROOT/tools/dart_mutant/bin/dart_mutant.dart" "$@"; }

packages=""
# The arguments but the packages, for the run of each package.
options=()
base="origin/master"
all=0
whole=0
update=""
shard=""
merge=""
while [ $# -gt 0 ]; do
  case "$1" in
    -p|--package)
      [ $# -ge 2 ] || die "$1 needs a path"
      packages="$packages $(normalize "$2")"; shift 2 ;;
    --base) [ $# -ge 2 ] || die "$1 needs a ref"; base="$2"; options+=("$1" "$2"); shift 2 ;;
    --all) all=1; options+=("$1"); shift ;;
    --whole-files) whole=1; options+=("$1"); shift ;;
    --shard) [ $# -ge 2 ] || die "$1 needs I/N"; shard="$2"; options+=("$1" "$2"); shift 2 ;;
    --merge) [ $# -ge 2 ] || die "$1 needs a folder"; merge="$2"; shift 2 ;;
    --update-baseline) update="--update-baseline"; whole=1; options+=("$1"); shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown argument '$1' (see --help)" ;;
  esac
done
if [ -n "$shard" ]; then
  if ! [[ "$shard" =~ ^([1-9][0-9]*)/([1-9][0-9]*)$ ]] ||
     [ "${BASH_REMATCH[1]}" -gt "${BASH_REMATCH[2]}" ]; then
    die "--shard must look like 2/3"
  fi
  [ -z "$merge" ] || die "--shard and --merge exclude each other"
  [ -z "$update" ] || die "--update-baseline needs the whole run: give it to --merge"
fi
if [ -n "$merge" ]; then
  # Absolute, as the paths below are relative to the package. It may not
  # exist when there is nothing to mutate, so no part was written.
  case "$merge" in /*) ;; *) merge="$PWD/$merge" ;; esac
  options+=(--merge "$merge")
fi

[ -n "$packages" ] || packages="$mutated_packages"
# shellcheck disable=SC2086 # word splitting of the package lists is intended
known=" $(echo $mutated_packages) "
# shellcheck disable=SC2086
set -- $packages
for package in "$@"; do
  case "$known" in
    *" $package "*) ;;
    *) die "'$package' is not mutation tested. The packages that are:$known" ;;
  esac
done
if [ $# -gt 1 ]; then
  # One after the other: each changes files that the tests of the next may
  # read.
  failed=""
  for package in "$@"; do
    echo "==> $package"
    "$0" -p "$package" ${options[@]+"${options[@]}"} || failed="$failed $package"
    echo
  done
  [ -z "$failed" ] && exit 0
  echo "Mutation testing failed for:$failed" >&2
  exit 1
fi
package="$1"
# What the parts of a run with --shard are named after.
name="$(basename "$package")"

# How the tests of the package are run (see test_runner): dart, flutter or
# chrome.
runner="$(test_runner "$package")" || exit
# The package that holds the tests, relative to the repository, when it is
# another one, and the one test in it that tests every file.
tests_in=""
shared_test=""
case "$package" in
  packages/riverpod_lint)
    tests_in="packages/riverpod_lint_flutter_test"
    shared_test="test/plugin_test.dart"
    runner=flutter ;;
esac
# The test command, when it is not the one dart_mutant picks.
command=()
[ "$runner" != chrome ] || command=(-- flutter test --no-pub --platform chrome)
# The test of the lints needs nothing of Flutter. With `dart test`, it is
# compiled once for the mutants of a file, with the analyzer already warm,
# which is most of what a start of it takes.
[ -z "$tests_in" ] || command=(-- dart test)

cd "$ROOT/$package" || exit 1

# The test of a lib/ file, relative to the package that holds the tests: its
# test/**/x_test.dart, or for a lint the test of them all.
test_of() {
  [ -z "$shared_test" ] || { printf '%s' "$shared_test"; return; }
  local t="test/${1#lib/}"
  printf '%s' "${t%.dart}_test.dart"
}
# Whether a lib/ file has a test: a lint has when it has fixtures.
has_test() {
  if [ -n "$shared_test" ]; then
    local fixtures
    case "$1" in lib/src/lints/*.dart) ;; *) return 1 ;; esac
    fixtures="$ROOT/$tests_in/test/lints/$(basename "$1" .dart)"
    [ -f "$fixtures.dart" ] || [ -d "$fixtures" ]
  else
    [ -f "$(test_of "$1")" ]
  fi
}
# The tests of $shared_test that check the lint $1, as a regular expression
# on their names: that test names a group after the file of each fixture.
fixtures_of() {
  local fixtures names
  fixtures="$ROOT/$tests_in/test/lints/$(basename "$1" .dart)"
  names=$({
    [ ! -f "$fixtures.dart" ] || echo "$fixtures.dart"
    [ ! -d "$fixtures" ] || find "$fixtures" -name '*.dart'
  } | grep -vE '\.(g|freezed)\.dart$|\.(assist|fix|rule)' \
    | sed -e 's|.*/||' -e 's|\.dart$||' | sort -u | paste -sd '|' -)
  printf '^(%s)\\.dart ' "$names"
}
# The lib/ file that test/**/x_test.dart tests.
lib_of() { local l="lib/${1#test/}"; printf '%s' "${l%_test.dart}.dart"; }

# The lib/ files changed since $1, or whose test changed, untracked ones
# included.
changed_files() {
  local path
  {
    git diff --name-only --relative --no-renames "$1" -- lib test
    git ls-files --others --exclude-standard -- lib test
    if [ -n "$tests_in" ]; then
      # The fixtures of a lint: test/lints/x.dart, its goldens (x.*) and the
      # files of test/lints/x/.
      (cd "$ROOT/$tests_in" && {
        git diff --name-only --relative --no-renames "$1" -- test/lints
        git ls-files --others --exclude-standard -- test/lints
      }) | sed -n 's|^test/lints/\([^/.]*\)[/.].*|lib/src/lints/\1.dart|p'
    fi
  } | while IFS= read -r path; do
    case "$path" in
      test/*_test.dart) lib_of "$path"; echo ;;
      lib/*.dart) echo "$path" ;;
    esac
  done | sort -u
}

# The diff of lib/ since $1, with no context, untracked files included.
changed_lines() {
  local path status
  git diff -U0 --no-color --no-ext-diff --no-renames --relative \
    --src-prefix=a/ --dst-prefix=b/ "$1" -- lib || return
  git ls-files --others --exclude-standard -- lib | while IFS= read -r path; do
    git diff --no-index -U0 --no-color --no-ext-diff \
      --src-prefix=a/ --dst-prefix=b/ /dev/null "$path"
    # 1 tells that they differ.
    status=$?
    [ "$status" -le 1 ] || exit "$status"
  done
}

# scope_mutation, with paths relative to the package.
scope() { (cd "$ROOT" && dart run repo_checks:scope_mutation "$@"); }

out=".dart_tool/mutation"
mkdir -p "$out"
# The changes whose lines are mutated, unless whole files are.
diff=""
if [ "$all" = 1 ]; then
  candidates="$(find lib -name '*.dart' | sort)"
else
  from="$(fork_point "$base")" || exit
  if [ "$whole" = 1 ]; then
    candidates="$(changed_files "$from")" || die "could not list the changes since $base"
  else
    diff="$PWD/$out/changed.diff"
    changed_lines "$from" >"$diff" || die "could not list the changes since $base"
    ensure_deps
    candidates="$(scope files "$diff")" || die "could not read the changes since $base"
  fi
fi

files=()
while IFS= read -r path; do
  [ -n "$path" ] && [ -f "$path" ] && has_test "$path" || continue
  is_generated "$path" && continue
  is_directives_only "$path" && continue
  files+=("$path")
done <<<"$candidates"

if [ ${#files[@]} -eq 0 ]; then
  if [ "$all" = 1 ]; then echo "$package has no file to mutate."
  elif [ -n "$diff" ]; then echo "No line of $package to mutate changed since $base."
  else echo "No file of $package to mutate changed since $base."; fi
  exit 0
fi

ensure_deps

# What dart_mutant is told to mutate: the files, whose tests it finds, or
# for tests in another package, a plan that names the test of each.
targets=("${files[@]}")
if [ -n "$tests_in" ]; then
  {
    printf '{"version": 1, "targets": ['
    separator=""
    for path in "${files[@]}"; do
      # (The \ of the expression is written twice in JSON.)
      printf '%s\n  {"file": "%s", "tests": ["%s"], "name": "%s"}' \
        "$separator" "$path" "$(test_of "$path")" \
        "$(fixtures_of "$path" | sed 's|\\|\\\\|g')"
      separator=","
    done
    printf '\n]}\n'
  } >"$out/plan.json"
  targets=(--tests-in "$ROOT/$tests_in" --plan "$out/plan.json")
fi
targets+=(${command[@]+"${command[@]}"})

# Runs dart_mutant on the files, with the options $@: on every mutant, or
# with $diff, on those on its lines.
mutate() {
  if [ -z "$diff" ]; then
    dart_mutant run --force "$@" "${targets[@]}"
    return
  fi
  echo "Finding the mutants of ${#files[@]} file(s) on the lines changed since $base..."
  # The part of a mutant number that no file reaches: every mutant is
  # found and left Pending in the state, and no test is run.
  dart_mutant run --force --shard 1000000/1000000 \
    --report "$out/scope.json" "${targets[@]}" >/dev/null
  case $? in 0|1) ;; *) die "dart_mutant failed" ;; esac
  scope mark "$diff" "$PWD/.dart_tool/dart_mutant/incremental.json" ||
    die "could not limit the mutants to the changed lines"
  # Without --force: the mutants marked as done are not run.
  dart_mutant run "$@" "${targets[@]}"
}

if [ -n "$shard" ]; then
  # At the root, so that the parts of every package are in one folder.
  part="$ROOT/.dart_tool/mutation/parts/$name-part-${shard%/*}.json"
  mkdir -p "$(dirname "$part")"
  echo "Mutating part $shard of ${#files[@]} file(s) of $package; leave them alone until the run ends."
  mutate --shard "$shard" --report "$part"
  # 1 is a survivor, or a file that could not be tested: --merge judges.
  case $? in 0|1) ;; *) die "dart_mutant failed" ;; esac
  [ -f "$part" ] || die "dart_mutant wrote no report at $part"
  echo "Part: $part"
  exit 0
fi

# Which lines each test runs of its file, to tell a survivor that its test
# never runs from one it does not check. No coverage is collected in a
# browser.
coverage="$package/$out/coverage"
# Runs the command $2..., which leaves the lcov report of the file $1, and
# dies with its output when it fails.
collect() {
  local path="$1" log
  shift
  if ! log="$("$@" 2>&1)"; then
    printf '%s\n' "$log" >&2
    die "the tests of $path fail without a mutant"
  fi
}
# Leaves the coverage of the dart test $1 of the file $2.
dart_coverage() {
  local raw status=0
  raw="$(mktemp -d "${TMPDIR:-/tmp}/riverpod-mutation.XXXXXX")" || return
  dart test --coverage="$raw" "$1" &&
    dart pub global run coverage:format_coverage --lcov --in="$raw" \
      --out="$out/coverage/$2.info" --report-on=lib >/dev/null || status=$?
  rm -rf "${raw:?}"
  return "$status"
}
# One test for every file: its coverage is collected once.
all_info=""
case "$runner" in
  chrome) coverage="-" ;;
  *)
    echo "Collecting the coverage of the tests of ${#files[@]} file(s)..."
    [ "$runner" != dart ] || ensure_pub_global coverage coverage
    for path in "${files[@]}"; do
      mkdir -p "$out/coverage/$(dirname "$path")"
      info="$PWD/$out/coverage/$path.info"
      if [ -n "$tests_in" ]; then
        if [ -z "$all_info" ]; then
          all_info="$PWD/$out/coverage/all.info"
          (cd "$ROOT/$tests_in" && collect "$path" flutter test --no-pub \
            --coverage "--coverage-package=^$name\$" \
            --coverage-path "$all_info" "$(test_of "$path")") || exit
        fi
        # Its paths are relative to the package of the tests.
        sed "s|^SF:\.\./$name/|SF:|" "$all_info" >"$info"
      elif [ "$runner" = flutter ]; then
        collect "$path" flutter test --no-pub --coverage \
          --coverage-path "$info" "$(test_of "$path")"
      else
        collect "$path" dart_coverage "$(test_of "$path")" "$path"
      fi
    done ;;
esac

# So that a failed run never leaves the report of an older one to check.
rm -f "$out/mutation.json" "$out/mutation.html"
if [ -n "$merge" ]; then
  parts=("$merge/$name"-part-*.json)
  [ -f "${parts[0]}" ] || die "no $name-part-*.json in $merge"
  echo "Merging ${#parts[@]} part(s) from $merge..."
  dart_mutant merge "${parts[@]}" \
    --report "$out/mutation.json" --html "$out/mutation.html"
  # It fails without a report when the parts are not those of one run.
  case $? in 0|1) ;; *) die "dart_mutant merge failed" ;; esac
else
  echo "Mutating ${#files[@]} file(s) of $package; leave them alone until the run ends."
  mutate --report "$out/mutation.json" --html "$out/mutation.html"
  # 1 is a survivor, or a file that could not be tested: check_mutation judges.
  case $? in 0|1) ;; *) die "dart_mutant failed" ;; esac
fi
echo "Report: $package/$out/mutation.html"

scoped=()
[ -z "$diff" ] || scoped=(--changed-lines "$diff")
cd "$ROOT" || exit 1
# shellcheck disable=SC2086 # $update is empty or a flag
exec dart run repo_checks:check_mutation "$ROOT" "$package" \
  "$package/$out/mutation.json" "$coverage" $update \
  ${scoped[@]+"${scoped[@]}"} "${files[@]}"
