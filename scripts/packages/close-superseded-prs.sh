#!/bin/bash
# Close open package update PRs that a newer one replaces.
#
# Usage: close-superseded-prs.sh <branch>
#   <branch> is the head branch of the latest update PR, e.g.
#   pkg-update/zellij-v0.46.2. Every other open update PR for the same package
#   (or the same package group) is closed. Branches are kept: the version
#   checker uses them to tell which versions it has already proposed.
#
# Does nothing unless <branch> itself has an open PR, so a package is never
# left without one.
# Requires: gh, jq

set -euo pipefail

BRANCH="${1:?usage: close-superseded-prs.sh <branch>}"

# Strip the version: versions start with a digit, package names never end in -v
PREFIX=$(sed -nE 's#^(pkg-update/.+-v)[0-9].*$#\1#p' <<<"$BRANCH")
if [[ -z "$PREFIX" ]]; then
    echo "Not a package update branch: $BRANCH" >&2
    exit 1
fi

PRS=$(gh pr list --state open --label package-update --limit 500 \
    --json number,headRefName,isCrossRepository)
PRS=$(jq -c '[.[] | select(.isCrossRepository | not)]' <<<"$PRS")

CURRENT=$(jq -r --arg branch "$BRANCH" \
    '[.[] | select(.headRefName == $branch) | .number][0] // empty' <<<"$PRS")
if [[ -z "$CURRENT" ]]; then
    echo "No open PR for $BRANCH - nothing to close"
    exit 0
fi

# Require a digit after the prefix so only "<prefix><version>" matches
SUPERSEDED=$(jq -r --arg branch "$BRANCH" --arg prefix "$PREFIX" '
    .[] | select(.headRefName != $branch)
        | select(.headRefName | startswith($prefix))
        | select(.headRefName | ltrimstr($prefix) | test("^[0-9]"))
        | .number' <<<"$PRS")

for pr in $SUPERSEDED; do
    echo "Closing #$pr (superseded by #$CURRENT)"
    gh pr close "$pr" --comment "Superseded by #$CURRENT."
done
