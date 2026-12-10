#!/usr/bin/env bash
# Runs the tests of a package with coverage, and writes to its
# coverage/lcov.info which lines of each lib/ file its own tests run. The
# tests of lib/**/x.dart are test/**/x_test.dart, and the runner of its
# fixtures if it has any (see test_files_for in lib/common.sh): the files that
# scripts/tested.sh requires, and that scripts/mutation.sh runs.
#
# A line that only other tests run is reported as not covered: a test that
# goes through code to test something else does not test that code. Every
# line some test runs is still listed, so that the files that only other
# tests load are reported too, as not covered.
#
# This needs the coverage of each test file on its own: `dart test` writes it
# in one run, while `flutter test`, which adds them up, runs once per test
# file.
#
# A package that only holds the tests of another (see tests_of) reports on
# the lib/ files of that other package.
#
# Usage: scripts/coverage.sh PACKAGE [-- TEST_ARGS...]
#   PACKAGE    Package path, tested with `dart test` or `flutter test`.
#   TEST_ARGS  Options passed to every `dart test` or `flutter test` run,
#              such as `-P check`. Not tests to run: every test file runs.

set -uo pipefail
# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"

[ $# -ge 1 ] || die "no package given (see --help)"
case "$1" in -h|--help) usage; exit 0 ;; esac
package="$(normalize "$1")"
shift
if [ $# -gt 0 ]; then
  [ "$1" = "--" ] || die "unknown argument '$1' (see --help)"
  shift
fi
validate_packages "$package"
for arg in "$@"; do
  # A test to run would be added to the run of every test file, whose
  # coverage would then not be its own. Only paths with a / or a .dart
  # extension are taken for tests, as a bare word may be the value of an
  # option, such as `--name test`.
  case "$arg" in
    -*) ;;
    */*|*.dart)
      [ ! -e "$ROOT/$package/$arg" ] ||
        die "'$arg' is a path: TEST_ARGS only takes options, as every test file runs" ;;
  esac
done
runner="$(test_runner "$package")"
case "$runner" in dart|flutter) ;; *) die "$package is not tested with dart test or flutter test" ;; esac

# The package reported on.
of="$(tests_of "$package")"
if [ -n "$of" ]; then
  target="$(graph_packages | awk -v n="$of" '$1 == n { print $2 }')"
  [ -n "$target" ] || die "no package named $of"
else
  of="$(graph_packages | awk -v p="$package" '$2 == p { print $1 }')"
  target="$package"
fi

cd "$ROOT/$package" || exit 1
[ -d test ] || { echo "$package has no tests."; exit 0; }
suites_dir="coverage/suites"
rm -rf "$suites_dir" coverage/lcov.info
mkdir -p "$suites_dir"
suites="coverage/suites.tsv"
owners="coverage/owners.tsv"

# Resolved up front, as the tests run with --no-pub.
ensure_deps
status=0
if [ "$runner" = dart ]; then
  # One <test>.vm.json per test file.
  dart test --coverage="$suites_dir" "--coverage-package=^$of\$" "$@" || status=$?
  find "$suites_dir" -name '*_test.dart.vm.json' | sort | while IFS= read -r json; do
    test_file="${json#"$suites_dir/"}"
    printf '%s\t%s\n' "$ROOT/$package/${test_file%.vm.json}" "$PWD/$json"
  done >"$suites"
else
  : >"$suites"
  while IFS= read -r test_file; do
    info="$suites_dir/$test_file.info"
    flutter test --no-pub --coverage --coverage-path="$info" "--coverage-package=^$of\$" "$@" "$test_file" ||
      status=$?
    # A file whose tests all skip writes nothing.
    [ -f "$info" ] && printf '%s\t%s\n' "$ROOT/$package/$test_file" "$PWD/$info" >>"$suites"
  done < <(find test -name '*_test.dart' | sort)
fi

# "<test>\t<lib file>" for every lib/ file of the target and test of it.
(
  cd "$ROOT" || exit 1
  find "$target/lib" -name '*.dart' | sort | while IFS= read -r path; do
    test_files_for "$target" "${path#"$target/lib/"}" | while IFS= read -r test_file; do
      printf '%s\t%s\n' "$ROOT/$test_file" "$ROOT/$path"
    done
  done
) >"$owners" || die "could not list the tests of $target"

(cd "$ROOT" && dart run repo_checks:own_coverage "$of" "$ROOT/$target/lib" "$ROOT/$package" \
  "$ROOT/$package/$suites" "$ROOT/$package/$owners" "$ROOT/$package/coverage/lcov.info") ||
  die "could not write the coverage of $package"
exit "$status"
