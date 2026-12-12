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
# A package tested in a browser (`test: chrome` in package_graph.yaml) is
# tested here on the VM with `flutter test`, which only collects coverage
# there. Its tests that only run in a browser (`@TestOn('browser')`) are
# left out, so the lib/ files that only they test are not reported.
#
# Usage: scripts/coverage.sh [-P PRESET] PACKAGE
#   -P PRESET  A preset of the package's dart_test.yaml, passed to every
#              `dart test` or `flutter test` run. Other test options are not
#              taken, as one naming tests would add them to the run of each
#              test file, whose coverage would then not be its own.
#   PACKAGE    Package path, tested with `dart test`, `flutter test`, or in a
#              browser.

set -uo pipefail
# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"

preset=()
package=""
while [ $# -gt 0 ]; do
  case "$1" in
    -P) [ $# -ge 2 ] || die "$1 needs a preset"; preset=(-P "$2"); shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) die "unknown option '$1' (see --help)" ;;
    *) [ -z "$package" ] || die "only one package can be given"; package="$(normalize "$1")"; shift ;;
  esac
done
[ -n "$package" ] || die "no package given (see --help)"
validate_packages "$package"
runner="$(test_runner "$package")"
case "$runner" in dart|flutter|chrome) ;; *) die "$package has no tests" ;; esac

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
  dart test --coverage="$suites_dir" "--coverage-package=^$of\$" ${preset[@]+"${preset[@]}"} || status=$?
  find "$suites_dir" -name '*_test.dart.vm.json' | sort | while IFS= read -r json; do
    test_file="${json#"$suites_dir/"}"
    printf '%s\t%s\n' "$ROOT/$package/${test_file%.vm.json}" "$PWD/$json"
  done >"$suites"
else
  : >"$suites"
  while IFS= read -r test_file; do
    browser_only "$test_file" && continue
    info="$suites_dir/$test_file.info"
    flutter test --no-pub --coverage --coverage-path="$info" "--coverage-package=^$of\$" ${preset[@]+"${preset[@]}"} "$test_file" ||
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
