#!/usr/bin/env bash
# Runs every check CI runs, by calling the smaller scripts in this folder.
# CI only calls this, so a local pass means a CI pass. Locally, it also checks
# that the tests cover every changed lib/ line, which CI leaves to Codecov.
#
# Usage: scripts/check.sh [options] [step...]
#
# Steps (default: all). Whatever order they are given in, they run as:
#   graph       scripts/graph.sh --check       package_graph.yaml is current
#   generate    scripts/generate.sh --check    generated code is current
#   snippets    scripts/snippets.sh --check    the Dart snippets of the docs
#                                              are extracted into
#                                              tools/doc_snippets/snippets,
#                                              where analyze checks them
#   format      scripts/format.sh
#   analyze     scripts/analyze.sh, per package
#   test        scripts/test.sh --coverage, per package, followed by
#               scripts/covered.sh: every changed lib/ line is covered
#               by the test of its file
#   changelog   scripts/changelog.sh
#   tested      scripts/tested.sh              every lib/**/x.dart has a
#                                              test/**/x_test.dart, changed
#                                              along with it, and every
#                                              test/src/**/x_test.dart has
#                                              its lib/src/**/x.dart
#   legacy      scripts/legacy.sh              legacy APIs are only used where
#                                              baselines/legacy_api.yaml allows
#   issues      scripts/issues.sh              every `// ignore` and TODO
#                                              links an open GitHub issue,
#                                              but those baselines/issues.yaml
#                                              exempts
#   links       scripts/links.sh               the links of the Markdown
#                                              files and of the comments
#                                              of the Dart files are valid
#   mutation    scripts/mutation.sh            the test of each
#                                              lib/ file of the packages of
#                                              mutated_packages kills the
#                                              mutants on its
#                                              changed lines (with
#                                              --mutate-all: all of them, but
#                                              those baselines/mutation.yaml
#                                              exempts). Slow, so not run by
#                                              default nor by `all`
# graph, generate and snippets run first, one after the other, since the rest
# reads their output. format, analyze, test, changelog, tested, legacy, issues
# and links then share one parallel pool. mutation runs last, alone, as it changes the
# files in place. Each failure is listed with the exact command that re-runs
# it.
#
# Options:
#   -p, --package PATH  Only this package (repeatable). Applies to generate,
#                       format, analyze, test and tested.
#   -j, --jobs N        Max parallel tasks (default: CPU count; or CHECK_JOBS).
#   --fix               graph, generate, snippets, format: fix instead of
#                       failing.
#   --no-coverage       Skip collecting test coverage, and so the check
#                       that the tests cover every changed lib/ line.
#   --no-coverage-check Collect test coverage, but skip that check (CI uses
#                       this, as Codecov checks coverage there).
#   --shard I/N         Only the I-th of N slices of the analyze/test tasks,
#                       and only part I of N of the mutants, written but not
#                       checked (used to split CI across machines).
#   --base REF          Base ref of changelog, tested, coverage and
#                       mutation (default: origin/master).
#   --mutate-all        mutation: every file, not only the changed ones.
#   --mutation-parts DIR
#                       mutation: mutate nothing, but check the parts that
#                       --shard wrote, gathered in DIR.
#   -h, --help          Show this help.
#
# Examples:
#   scripts/check.sh                                 # everything CI runs, and more
#   scripts/check.sh analyze test -p packages/riverpod
#   scripts/check.sh graph generate snippets format --fix  # fix what can be fixed

set -uo pipefail
# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"
# shellcheck source=lib/pool.sh
. "$SCRIPTS/lib/pool.sh"

steps=""
selected=""
fix=0
coverage=1
shard=""
base="origin/master"
mutate_all=0
mutation_parts=""
while [ $# -gt 0 ]; do
  case "$1" in
    -p|--package) [ $# -ge 2 ] || die "$1 needs a path"
                  selected="$selected $(normalize "$2")"; shift 2 ;;
    -j|--jobs)    [ $# -ge 2 ] || die "$1 needs a number"; POOL_JOBS="$2"; shift 2 ;;
    --fix)        fix=1; shift ;;
    --no-coverage) coverage=0; shift ;;
    --no-coverage-check) [ "$coverage" = 0 ] || coverage=collect; shift ;;
    --shard)      [ $# -ge 2 ] || die "$1 needs I/N"; shard="$2"; shift 2 ;;
    --base)       [ $# -ge 2 ] || die "$1 needs a ref"; base="$2"; shift 2 ;;
    --mutate-all) mutate_all=1; shift ;;
    --mutation-parts) [ $# -ge 2 ] || die "$1 needs a folder"; mutation_parts="$2"; shift 2 ;;
    -h|--help)    usage; exit 0 ;;
    all)          steps="$steps graph generate snippets format analyze test changelog tested legacy issues links"; shift ;;
    graph|generate|snippets|format|analyze|test|changelog|tested|legacy|issues|links|mutation) steps="$steps $1"; shift ;;
    *)            die "unknown argument '$1' (see --help)" ;;
  esac
done
[ -z "$steps" ] && steps="graph generate snippets format analyze test changelog tested legacy issues links"
has_step() { [[ " $steps " == *" $1 "* ]]; }

[[ "$POOL_JOBS" =~ ^[1-9][0-9]*$ ]] || die "--jobs must be a positive number"
if [ -n "$shard" ]; then
  if ! [[ "$shard" =~ ^([1-9][0-9]*)/([1-9][0-9]*)$ ]] ||
     [ "${BASH_REMATCH[1]}" -gt "${BASH_REMATCH[2]}" ]; then
    die "--shard must look like 2/3"
  fi
fi
# shellcheck disable=SC2086 # word splitting of the package list is intended
validate_packages $selected
command -v flutter >/dev/null || die "flutter is not on PATH (this repo pins its SDK in .fvmrc)"

# Keeps the lines of stdin that match -p (all of them without -p).
only_selected() {
  local p
  while read -r p; do
    [ -z "$selected" ] || [[ " $selected " == *" $p "* ]] && echo "$p"
  done
}
# Keeps the I-th of every N lines of stdin for --shard I/N.
only_shard() {
  if [ -z "$shard" ]; then cat; return; fi
  awk -v i="${shard%/*}" -v n="${shard#*/}" '(NR - 1) % n == i - 1'
}
flag() { [ "$fix" = 1 ] && echo "$1" || echo "$2"; }

echo "check.sh:${steps}${selected:+ | packages:$selected}${shard:+ | shard $shard} | $POOL_JOBS jobs"
pool_init

# One `pub get` up front (and global tools activated once), so the parallel
# scripts below never race on them.
if has_step graph || has_step generate || has_step snippets || has_step format || has_step analyze || has_step test ||
   has_step tested || has_step legacy || has_step issues || has_step links; then
  ensure_deps
fi
if has_step test && [ "$coverage" = 1 ]; then
  # Fetches the base once here, rather than racing from parallel covered.sh.
  fork_point "$base" >/dev/null || exit
fi

if has_step graph; then
  echo "==> graph"
  pool_inline "graph" "scripts/graph.sh $(flag "" --check)"
fi
if has_step generate; then
  echo "==> generate"
  pool_inline "generate" "scripts/generate.sh $(flag "" --check) -j $POOL_JOBS$selected"
fi
if has_step snippets; then
  echo "==> snippets"
  pool_inline "snippets" "scripts/snippets.sh$(flag "" " --check")"
fi

pool_steps=""
for s in format analyze test changelog tested legacy issues links; do has_step "$s" && pool_steps="$pool_steps $s"; done
if [ -n "$pool_steps" ]; then
  echo "==>$pool_steps"
  # Queued slowest-first: tests, then analysis, then the quick checks.
  if has_step test; then
    for p in $(ci_tested_packages | only_selected | only_shard); do
      case "$coverage" in
        1)       pool_add "test $p" "scripts/test.sh --coverage $p && scripts/covered.sh --base $base $p" ;;
        collect) pool_add "test $p" "scripts/test.sh --coverage $p" ;;
        *)       pool_add "test $p" "scripts/test.sh $p" ;;
      esac
    done
  fi
  if has_step analyze; then
    for p in $(ci_packages | only_selected | only_shard); do
      pool_add "analyze $p" "scripts/analyze.sh $p"
    done
  fi
  has_step format && pool_add "format" "scripts/format.sh$(flag " --fix" "")$selected"
  has_step changelog && pool_add "changelog" "scripts/changelog.sh $base"
  has_step tested && pool_add "tested" "scripts/tested.sh --base $base$selected"
  has_step legacy && pool_add "legacy" "scripts/legacy.sh"
  has_step issues && pool_add "issues" "scripts/issues.sh"
  has_step links && pool_add "links" "scripts/links.sh"
  pool_run
fi

if has_step mutation; then
  echo "==> mutation"
  mutation="scripts/mutation.sh"
  if [ "$mutate_all" = 1 ]; then mutation="$mutation --all"; else mutation="$mutation --base $base"; fi
  [ -z "$shard" ] || mutation="$mutation --shard $shard"
  # Quoted, as pool_inline runs the command through bash -c.
  [ -z "$mutation_parts" ] || mutation="$mutation --merge $(printf '%q' "$mutation_parts")"
  pool_inline "mutation" "$mutation"
fi

pool_report
