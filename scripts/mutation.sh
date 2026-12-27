#!/usr/bin/env bash
# Mutation testing of the packages that mutated_packages lists (see
# scripts/lib/common.sh), with the copy of dart_mutant in tools/dart_mutant:
# each lib/ file is changed in one small place at a time (a mutant), and its
# own test, the test/**/x_test.dart of lib/**/x.dart, must then fail. The surviving
# mutants of each file must be those that baselines/mutation.yaml lists for
# it, as patches (none if unlisted), and survivors are reported with whether
# that test even runs their line.
#
# By default, only the mutants on the lines changed since REF are run, so
# that a change pays for the code it touches rather than for the size of its
# files, and none of them may survive: the baseline lists the survivors of
# whole files, which such a run does not see. Blank and `//` comment lines do
# not count as changed. dart_mutant has no option for this, so it is first
# run without running a test, to list the mutants of the changed files, and
# the others are then marked as done in its state (see
# tools/repo_checks/bin/scope_mutation.dart).
#
# With --whole-files, every mutant of the files changed since REF, or whose
# test changed, is run instead, and the surviving mutants of each file must
# be those that baselines/mutation.yaml lists for it (none if unlisted). The
# daily run of --all checks every file that way. Generated and
# directives-only files, and files without a test, are skipped.
#
# dart_mutant runs the mutants in working copies of the package, inside its
# .dart_tool; those of a package whose tests are in another one
# (riverpod_lint) with a copy of that one next to each. On a machine with a
# single processor, those are run IN PLACE, one mutant at a time: do not
# edit, commit or switch branches while it runs, nor run other checks. An
# interrupted run puts the files back; one that was killed is put back by
# the next run.
#
# A run can be divided over several machines: each runs its part with
# --shard, and one more puts the parts together with --merge and checks them.
# Each machine runs its part of the mutants of every package.
#
# Usage: scripts/mutation.sh [-p PACKAGE]... [--base REF | --all]
#                            [--whole-files] [--shard I/N | --merge DIR]
#                            [--update-baseline]
#   -p, --package PATH   Only this package (repeatable; default: every
#                        package of mutated_packages, one after the other).
#   --base REF           Ref to compare against (default: origin/master;
#                        fetched if missing).
#   --all                Every mutant of every file.
#   --whole-files        Every mutant of the changed files, checked against
#                        the baseline.
#   --shard I/N          Only run part I of N of the mutants of each file,
#                        and write it to
#                        .dart_tool/mutation/parts/<package>-part-I.json at
#                        the root of the repository, without checking it.
#   --merge DIR          Mutate nothing: put the parts
#                        DIR/<package>-part-*.json of a run with --shard
#                        together, and check them. Give it the same files as
#                        the parts (--base or --all, and --whole-files).
#   --update-baseline    Set the entries of the mutated files in
#                        baselines/mutation.yaml to the patches of their
#                        survivors, instead of checking them. Implies
#                        --whole-files.
#
# The report of each package is left in its .dart_tool/mutation/, as JSON
# and as a page for a browser.

set -uo pipefail
# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"

# The copy of this repository (tools/dart_mutant). A change to its mutators
# may make other mutants of the same code, which would change what the
# baseline lists.
dart_mutant() { dart "$ROOT/tools/dart_mutant/bin/dart_mutant.dart" "$@"; }

packages=()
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
    -p|--package) [ $# -ge 2 ] || die "$1 needs a path"
                  packages+=("$(normalize "$2")"); shift 2 ;;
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

known="$(mutated_packages)"
if [ ${#packages[@]} -eq 0 ]; then
  while read -r package; do packages+=("$package"); done <<<"$known"
fi
for package in "${packages[@]}"; do
  # shellcheck disable=SC2001 # sed reads better than ${//} for a prefix
  grep -Fqx "$package" <<<"$known" || die "'$package' is not mutation tested. The packages that are:
$(sed "s/^/  /" <<<"$known")"
done
if [ ${#packages[@]} -gt 1 ]; then
  # One after the other: a run uses every processor it is given, and one in
  # place changes its files, which the tests of the next may read.
  failed=""
  for package in "${packages[@]}"; do
    echo "==> $package"
    "$0" -p "$package" ${options[@]+"${options[@]}"} || failed="$failed $package"
    echo
  done
  [ -z "$failed" ] && exit 0
  echo "Mutation testing failed for:$failed" >&2
  exit 1
fi
listed="${packages[0]}"
# What the parts of a run with --shard are named after.
name="$(basename "$listed")"
# The package mutated, and where the tests are run. A package that only
# holds the tests of another (see tests_of), such as the fixtures of the
# lints of riverpod_lint, mutates the lib/ files of that other package that
# it has fixtures of (see fixtures_of), with its runner of them (see
# fixtures_runner), and only the tests of their fixtures. The files of that
# other package with a test of their own are mutated when it is listed
# itself.
package="$listed"
tests_in=""
if [ -n "$(tests_of "$listed")" ]; then
  package="packages/$(tests_of "$listed")"
  tests_in="$listed"
fi
# Absolute, as the paths below are relative to the package.
out="$ROOT/$listed/.dart_tool/mutation"

cd "$ROOT/$package" || exit 1

# The fixtures of a lib/ file, relative to $tests_in, that exist: files,
# and folders ending with /.
fixtures() {
  local fixture
  fixtures_of "$package" "${1#lib/}" | while IFS= read -r fixture; do
    [ -e "$ROOT/$fixture" ] && printf '%s\n' "${fixture#"$tests_in/"}"
  done
}
# The test of a lib/ file, relative to the package that runs it: its
# test/**/x_test.dart (see tests_for), or the runner of its fixtures.
test_of() {
  local t
  if [ -n "$tests_in" ]; then
    t="$(fixtures_runner "$package")"
    printf '%s' "${t#"$tests_in/"}"
    return
  fi
  t="$(tests_for "$package" "${1#lib/}" | head -n 1)"
  printf '%s' "${t#"$package/"}"
}
# Whether a lib/ file has a test: with $tests_in, fixtures.
has_test() {
  if [ -n "$tests_in" ]; then
    [ -n "$(fixtures "$1")" ]
  else
    [ -f "$(test_of "$1")" ]
  fi
}
# The tests of the runner that test a lib/ file, as a regular expression on
# their names: the runner names them after the path of their fixture.
fixture_tests() {
  local fixture names=()
  while IFS= read -r fixture; do
    # A folder: the fixtures in it. A file: itself, not its goldens.
    case "$fixture" in */) ;; *) fixture="$fixture " ;; esac
    # Their paths have no other character a regular expression reads.
    names+=("${fixture//./\\.}")
  done < <(fixtures "$1")
  local IFS='|'
  printf '^(%s)' "${names[*]}"
}
lib_of() { local l="lib/${1#test/}"; printf '%s' "${l%_test.dart}.dart"; }

# The lib/ files changed since $1, or whose test changed, untracked ones
# included.
changed_files() {
  local path changed fixture
  if [ -n "$tests_in" ]; then
    # A changed fixture, or runner, changes the test of the files it tests.
    changed="$(cd "$ROOT/$tests_in" && {
      git diff --name-only --relative --no-renames "$1" -- test
      git ls-files --others --exclude-standard -- test
    })" || return
    {
      git diff --name-only --relative --no-renames "$1" -- lib
      git ls-files --others --exclude-standard -- lib
      [ -z "$changed" ] || find lib -name '*.dart' | while IFS= read -r path; do
        while IFS= read -r fixture; do
          # A file stands for its goldens (<name>.*) too.
          case "$fixture" in */) ;; *) fixture="${fixture%.dart}." ;; esac
          if grep -Fq -e "$fixture" -e "$(test_of "$path")" <<<"$changed"; then
            echo "$path"
            break
          fi
        done < <(fixtures "$path")
      done
    } | sort -u
    return
  fi
  {
    git diff --name-only --relative --no-renames "$1" -- lib test
    git ls-files --others --exclude-standard -- lib test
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
    diff="$out/changed.diff"
    changed_lines "$from" >"$diff" || die "could not list the changes since $base"
    ensure_deps
    candidates="$(scope files "$diff")" || die "could not read the changes since $base"
  fi
fi

files=()
while IFS= read -r path; do
  [ -n "$path" ] && [ -f "$path" ] || continue
  has_test "$path" || continue
  is_generated "$path" && continue
  is_directives_only "$path" && continue
  # Its tests only run in a browser, which mutants are not run in (see the
  # runner below).
  tested_in_browser_only "$package" "${path#lib/}" && continue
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
# for tests in another package, a plan that names the tests of each.
targets=("${files[@]}")
if [ -n "$tests_in" ]; then
  {
    printf '{"version": 1, "targets": ['
    separator=""
    for path in "${files[@]}"; do
      # (The \ of the expression is written twice in JSON.)
      printf '%s\n  {"file": "%s", "tests": ["%s"], "name": "%s"}' \
        "$separator" "$path" "$(test_of "$path")" \
        "$(fixture_tests "$path" | sed 's/\\/\\\\/g')"
      separator=","
    done
    printf '\n]}\n'
  } >"$out/plan.json"
  # The runner of the fixtures of the lints needs nothing of Flutter, and
  # `dart test` starts faster.
  targets=(--tests-in "$ROOT/$tests_in" --plan "$out/plan.json" -- dart test)
fi

# A test run per processor. dart_mutant starts a quarter as many by
# default, to leave room for other work; a run here has the machine to
# itself, and the tests of a mutant mostly wait on one processor (a part of
# provider_container.dart on 4 processors: 76 s with 1 job, 50 s with 4).
jobs=(--jobs "$(cpu_count)")

# Runs dart_mutant on the files, with the options $@: on every mutant, or
# with $diff, on those on its lines.
mutate() {
  if [ -z "$diff" ]; then
    dart_mutant run --force "${jobs[@]}" "$@" "${targets[@]}"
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
  dart_mutant run "${jobs[@]}" "$@" "${targets[@]}"
}

# With one job, tests in another package import this one, not a copy of it.
where="in working copies"
[ -n "$tests_in" ] && [ "$(cpu_count)" -eq 1 ] &&
  where="in place; leave them alone until the run ends"
if [ -n "$shard" ]; then
  # At the root, so that the parts of every package are in one folder.
  part="$ROOT/.dart_tool/mutation/parts/$name-part-${shard%/*}.json"
  mkdir -p "$(dirname "$part")"
  echo "Mutating part $shard of ${#files[@]} file(s) of $package $where."
  mutate --shard "$shard" --report "$part"
  # 1 is a survivor, or a file that could not be tested: --merge judges.
  case $? in 0|1) ;; *) die "dart_mutant failed" ;; esac
  [ -f "$part" ] || die "dart_mutant wrote no report at $part"
  echo "Part: $part"
  exit 0
fi

# How the tests of the package are run (see test_runner): dart or flutter.
# A package tested in a browser is tested on the VM here, as dart_mutant
# does, but for its tests that only run in a browser (see the files above):
# a browser would be started for every mutant.
runner="$(test_runner "$package")" || exit
[ "$runner" != chrome ] || runner=flutter
# The runner of the fixtures of the lints is run with `dart test` (see the
# plan above).
[ -z "$tests_in" ] || runner=dart
[ "$runner" = flutter ] || ensure_pub_global coverage coverage

# Writes to $2 the lcov report of the lines of lib/ that the test $1 runs,
# with the options $3... of the test runner.
test_coverage() {
  local test="$1" info="$2"
  shift 2
  if [ "$runner" = flutter ]; then
    flutter test --no-pub --coverage --coverage-path "$info" "$@" "$test"
    return
  fi
  local raw status=0
  raw="$(mktemp -d "${TMPDIR:-/tmp}/riverpod-mutation.XXXXXX")" || return
  (cd "$ROOT/${tests_in:-$package}" && dart test --coverage="$raw" "$@" "$test") &&
    dart pub global run coverage:format_coverage --lcov --in="$raw" \
      --out="$info" --report-on="$ROOT/$package/lib" >/dev/null || status=$?
  rm -rf "${raw:?}"
  return "$status"
}

# Which lines each test runs of its file, to tell a survivor that its test
# never runs from one it does not check.
echo "Collecting the coverage of the tests of ${#files[@]} file(s)..."
for path in "${files[@]}"; do
  mkdir -p "$out/coverage/$(dirname "$path")"
  options=()
  [ -z "$tests_in" ] || options=(--name "$(fixture_tests "$path")")
  if ! log="$(test_coverage "$(test_of "$path")" "$out/coverage/$path.info" ${options[@]+"${options[@]}"} 2>&1)"; then
    printf '%s\n' "$log" >&2
    die "the tests of $path fail without a mutant"
  fi
done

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
  echo "Mutating ${#files[@]} file(s) of $package $where."
  mutate --report "$out/mutation.json" --html "$out/mutation.html"
  # 1 is a survivor, or a file that could not be tested: check_mutation judges.
  case $? in 0|1) ;; *) die "dart_mutant failed" ;; esac
fi
echo "Report: ${out#"$ROOT/"}/mutation.html"

scoped=()
[ -z "$diff" ] || scoped=(--changed-lines "$diff")
cd "$ROOT" || exit 1
# shellcheck disable=SC2086 # $update is empty or a flag
exec dart run repo_checks:check_mutation "$ROOT" "$package" \
  "$out/mutation.json" "$out/coverage" $update \
  ${scoped[@]+"${scoped[@]}"} "${files[@]}"
