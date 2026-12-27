#!/usr/bin/env bash
# Proposes the change that a run left in baselines/mutation.yaml (see
# scripts/mutation.sh --update-baseline) in a pull request: the file is
# committed on the branch mutation/baseline, which is pushed over what it
# held, and a pull request is opened from it unless one is already open,
# whose description is then set to the new change.
# The script then fails, so that the run that found the change is red too.
# Nothing is done when the file did not change.
#
# Used by the daily CI run, with GH_TOKEN set to a token that may push and
# open pull requests.
#
# Usage: scripts/baseline_pr.sh

set -uo pipefail
# shellcheck source=lib/common.sh
. "$(dirname "$0")/lib/common.sh"

cd "$ROOT" || exit 1

file="baselines/mutation.yaml"
branch="mutation/baseline"
base="${GITHUB_REF_NAME:-master}"

if git diff --quiet -- "$file"; then
  echo "$file is up to date."
  exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -B "$branch" || die "cannot make the branch $branch"
git commit --quiet -m "Update the baseline of the surviving mutants" -- "$file" ||
  die "cannot commit $file"
git push --force origin "$branch" || die "cannot push $branch"

# Describes the change now on the branch, not the one it was opened with.
body="The daily mutation run found other survivors than $file lists:
this sets the entries of the files that changed to what it found.

$(git diff --stat HEAD^ HEAD -- "$file")"

open="$(gh pr list --head "$branch" --base "$base" --state open \
  --json url --jq '.[0].url')" || die "cannot list the pull requests"
if [ -z "$open" ]; then
  open="$(gh pr create --base "$base" --head "$branch" \
    --title "Update the baseline of the surviving mutants" \
    --body "$body")" ||
    die "cannot open the pull request"
else
  gh pr edit "$open" --body "$body" >/dev/null ||
    die "cannot update the description of $open"
fi
die "the surviving mutants differ from $file: see $open"
