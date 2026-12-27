# shellcheck shell=bash
# Helpers shared by scripts/*.sh. Source it; don't run it.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck disable=SC2034 # used by the scripts sourcing this
SCRIPTS="$ROOT/scripts"

die() { printf '%s: %s\n' "$(basename "$0")" "$*" >&2; exit 2; }
in_ci() { [ -n "${GITHUB_ACTIONS:-}" ]; }

# Prints the comment block at the top of the calling script.
usage() { sed -n '2,/^$/s/^# \{0,1\}//p' "$0"; }

cpu_count() { nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 4; }

# Strips "./" and trailing "/" so "./packages/riverpod/" works as a package.
normalize() {
  local p="${1#./}"
  while [ "${p%/}" != "$p" ]; do p="${p%/}"; done
  printf '%s' "$p"
}

# Runs `flutter pub get` at the root unless it already ran since the last
# pubspec.yaml change. One resolution covers the whole pub workspace, which is
# why the scripts can pass --no-pub and run in parallel without racing on it.
ensure_deps() {
  [ "${SCRIPTS_DEPS_READY:-}" = 1 ] && return 0
  local stamp="$ROOT/.dart_tool/scripts_pub_get.stamp" log
  if [ -f "$stamp" ] && [ -z "$(cd "$ROOT" && find . \
       \( -name node_modules -o -name .dart_tool -o -name build -o -name .git \) -prune \
       -o -name pubspec.yaml -newer "$stamp" -print 2>/dev/null | head -n 1)" ]; then
    export SCRIPTS_DEPS_READY=1
    return 0
  fi
  echo "Running flutter pub get..." >&2
  log="$(cd "$ROOT" && flutter pub get 2>&1)" || { printf '%s\n' "$log" >&2; die "flutter pub get failed"; }
  mkdir -p "$ROOT/.dart_tool" && touch "$stamp"
  export SCRIPTS_DEPS_READY=1
}

# ensure_pub_global NAME ACTIVATE_ARGS...: activates a global tool if missing.
ensure_pub_global() {
  local name="$1" list
  shift
  list="$(dart pub global list 2>/dev/null || true)"
  grep -q "^$name " <<<"$list" && return 0
  dart pub global activate "$@" >/dev/null || die "could not activate $name"
}

# Prints the commit the current branch forked from REF, fetching REF first if
# it is a missing origin/* ref. Comparing against the fork point means commits
# that landed on REF since are not mistaken for changes of this branch.
# Shallow CI clones may not have it, in which case REF itself is the best
# guess.
fork_point() {
  if ! git -C "$ROOT" rev-parse --verify --quiet "$1" >/dev/null; then
    case "$1" in
      origin/*) git -C "$ROOT" fetch --no-tags origin "${1#origin/}:refs/remotes/$1" >&2 || exit 1 ;;
      *) die "ref '$1' does not exist" ;;
    esac
  fi
  git -C "$ROOT" merge-base "$1" HEAD 2>/dev/null || echo "$1"
}

# snapshot DIR: prints the tree a `git add -A` of the repository would
# produce now, without touching the real index, of which DIR holds a copy.
# Comparing it before and after generating files catches modified, new and
# deleted files while ignoring changes the working copy already had.
snapshot() {
  local idx="$1/snapshot.index" real
  real="$(git -C "$ROOT" rev-parse --git-path index)"
  case "$real" in /*) ;; *) real="$ROOT/$real" ;; esac
  if [ -f "$real" ]; then cp "$real" "$idx"; else rm -f "$idx"; fi
  GIT_INDEX_FILE="$idx" git -C "$ROOT" add -A . &&
    GIT_INDEX_FILE="$idx" git -C "$ROOT" write-tree
}

# Generated Dart files: *.g.dart, *.freezed.dart, or a "GENERATED" header.
is_generated() {
  case "$1" in *.g.dart|*.freezed.dart) return 0 ;; esac
  head -n 5 "$1" 2>/dev/null | grep -q 'GENERATED'
}

# Example packages: examples/*, any package named example, and the other
# non-library projects (benchmarks, website, other_projects/*).
is_example() {
  case "$1" in
    examples/*|*/example|example|benchmarks|website|other_projects/*) return 0 ;;
  esac
  return 1
}

# Packages copied from elsewhere and kept close to their source, so that its
# later versions stay easy to merge: tools/dart_mutant, a fork of the
# package of that name. They keep the layout and the comments they came
# with, which the checks of how ours are written do not apply to.
is_vendored() {
  case "$1" in tools/dart_mutant) return 0 ;; esac
  return 1
}

# Whether the file only holds directives (export, import, library, part),
# optionally annotated, like the barrel files that re-export lib/src.
is_directives_only() {
  awk '
    { sub(/\/\/.*/, ""); code = code " " $0 }
    END {
      n = split(code, statements, ";")
      for (k = 1; k <= n; k++) {
        st = statements[k]
        gsub(/^[ \t]+|[ \t]+$/, "", st)
        # Strips leading annotations, such as @Deprecated(...).
        while (match(st, /^@[A-Za-z_.]+(\([^)]*\))?[ \t]*/)) st = substr(st, RLENGTH + 1)
        if (st == "") continue
        if (st ~ /^part[ \t]+of[ \t]/) exit 1
        if (st !~ /^(export|import|library|part)([^A-Za-z0-9_$]|$)/) exit 1
      }
    }
  ' "$1"
}

# ---------------------------------------------------------------------------
# Which tests test which lib/ file. scripts/tested.sh requires these tests,
# scripts/mutation.sh runs them against the mutants of the file, and
# scripts/coverage.sh only counts the lines they run as covered.
# ---------------------------------------------------------------------------

# Prints the fixtures that test REL, a path relative to lib/ of the package
# at PATH, for lib/ files tested through fixtures rather than x_test.dart
# files: a file (whose goldens, <name>.*, count too) and a folder, ending with
# /, any file of which counts.
fixtures_of() {
  case "$1:$2" in
    # lib/src/lints/x.dart -> test/lints/x.dart, and
    # lib/src/assists/<folder>/x.dart -> test/assists/<folder>/x.dart.
    packages/riverpod_lint:src/lints/*.dart | packages/riverpod_lint:src/assists/*.dart)
      local name="${2#src/}"
      name="${name%.dart}"
      echo "packages/riverpod_lint_flutter_test/test/$name.dart"
      echo "packages/riverpod_lint_flutter_test/test/$name/"
      ;;
  esac
}

# Prints the test file that runs the fixtures of fixtures_of for the package
# at PATH. It runs every fixture at once, so it stands for the fixtures of
# each file.
fixtures_runner() {
  case "$1" in
    packages/riverpod_lint) echo "packages/riverpod_lint_flutter_test/test/plugin_test.dart" ;;
  esac
}

# Prints the tests that may test REL, a path relative to lib/ of the package
# at PATH: <package>/test/<rel>_test.dart (lib/src/foo.dart ->
# test/src/foo_test.dart), then its fixtures.
tests_for() {
  echo "$1/test/${2%.dart}_test.dart"
  fixtures_of "$1" "$2"
}

# Prints the test files that run the tests of tests_for: its x_test.dart, and
# the runner of its fixtures, if it has any.
test_files_for() {
  echo "$1/test/${2%.dart}_test.dart"
  [ -z "$(fixtures_of "$1" "$2")" ] || fixtures_runner "$1"
}

# Whether the test file at PATH only runs in a browser (`@TestOn('browser')`),
# where `flutter test` collects no coverage: it only does on the VM.
browser_only() { grep -Eq "^@TestOn\\(['\"]browser['\"]\\)" "$1"; }

# Whether the tests of REL (see test_files_for), a path relative to lib/ of
# the package at PATH, all only run in a browser (see browser_only), so that
# scripts/coverage.sh reports no coverage of REL.
tested_in_browser_only() {
  local test_file found=0
  while IFS= read -r test_file; do
    [ -f "$ROOT/$test_file" ] || continue
    browser_only "$ROOT/$test_file" || return 1
    found=1
  done < <(test_files_for "$1" "$2")
  [ "$found" = 1 ]
}

# Prints the name of the package that the package at PATH holds the tests of,
# if it is a package that only holds the tests of another.
tests_of() {
  case "$1" in
    packages/riverpod_analyzer_utils_tests) echo riverpod_analyzer_utils ;;
    packages/riverpod_lint_flutter_test)    echo riverpod_lint ;;
  esac
}

# ---------------------------------------------------------------------------
# package_graph.yaml readers. The file is generated with a fixed layout (and
# scripts/graph.sh --check guarantees it is current), so line matching is safe.
# It also says how CI tests each package (`test`); see the file's header.
# ---------------------------------------------------------------------------
GRAPH="$ROOT/package_graph.yaml"
# shellcheck disable=SC2034 # used by graph.sh
GRAPH_TOOL="tools/package_graph/bin/package_graph.dart"

require_graph() {
  [ -f "$GRAPH" ] || die "package_graph.yaml is missing. Create it with: scripts/graph.sh"
}

# "<name> <path> <codegen> <test>" for every package.
graph_packages() {
  require_graph
  awk '
    /^[^ #]/            { in_packages = ($0 == "packages:"); next }
    !in_packages        { next }
    /^  [^ ]/           { name = substr($0, 3, length($0) - 3); next }
    /^    path: /       { path[name] = substr($0, 11); order[++n] = name }
    /^    codegen: /    { codegen[name] = substr($0, 14) }
    /^    test: /       { test[name] = substr($0, 11) }
    END {
      for (i = 1; i <= n; i++) {
        p = order[i]
        print p, path[p], codegen[p], test[p]
      }
    }
  ' "$GRAPH"
}

# One line per layer, with space-separated package names.
graph_layers() {
  sed -n '/^layers:$/,$ s/^  - \[\(.*\)\]$/\1/p' "$GRAPH" | sed 's/, */ /g'
}

ci_packages() { graph_packages | awk '{ print $2 }'; }
# The packages whose lib/ files scripts/mutation.sh mutates.
mutated_packages() {
  printf '%s\n' \
    packages/riverpod \
    packages/flutter_riverpod \
    packages/hooks_riverpod \
    packages/riverpod_sqflite \
    packages/riverpod_devtool \
    packages/riverpod_devtool_core \
    packages/riverpod_generator \
    packages/riverpod_mcp \
    packages/riverpod_lint \
    packages/riverpod_lint_flutter_test
}
ci_tested_packages() { graph_packages | awk '$4 != "none" { print $2 }'; }
# none, chrome, flutter or dart.
test_runner() { graph_packages | awk -v p="$1" '$2 == p { print $4 }'; }

# Dies unless every argument is a known package path.
validate_packages() {
  local known p
  known="$(ci_packages)" || exit
  for p in "$@"; do
    # shellcheck disable=SC2001 # sed reads better than ${//} for a prefix
    grep -Fqx "$p" <<<"$known" || die "unknown package '$p'. Known packages:
$(sed "s/^/  /" <<<"$known")"
  done
}
