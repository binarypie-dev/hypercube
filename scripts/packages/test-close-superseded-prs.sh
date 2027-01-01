#!/bin/bash
# Test close-superseded-prs.sh against a stubbed gh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

cat >"$TMP/gh" <<'STUB'
#!/bin/bash
if [[ "$1 $2" == "pr list" ]]; then
    cat "$PRS_JSON"
elif [[ "$1 $2" == "pr close" ]]; then
    echo "$3" >>"$CLOSED"
fi
STUB
chmod +x "$TMP/gh"

cat >"$TMP/prs.json" <<'JSON'
[
  {"number": 1, "headRefName": "pkg-update/zellij-v0.46.0", "isCrossRepository": false},
  {"number": 2, "headRefName": "pkg-update/zellij-v0.46.1", "isCrossRepository": false},
  {"number": 3, "headRefName": "pkg-update/zellij-v0.46.2", "isCrossRepository": false},
  {"number": 4, "headRefName": "pkg-update/lazygit-v0.69.0", "isCrossRepository": false},
  {"number": 5, "headRefName": "pkg-update/zellij-v0.45.0", "isCrossRepository": true},
  {"number": 6, "headRefName": "pkg-update/zellij-group-v1.0-2.0", "isCrossRepository": false},
  {"number": 7, "headRefName": "pkg-update/zellij-group-v1.0-2.1", "isCrossRepository": false}
]
JSON

FAILED=0
check() {
    local desc=$1 branch=$2 expected=$3 actual
    : >"$TMP/closed"
    PRS_JSON="$TMP/prs.json" CLOSED="$TMP/closed" PATH="$TMP:$PATH" \
        "$SCRIPT_DIR/close-superseded-prs.sh" "$branch" >/dev/null
    actual=$(xargs <"$TMP/closed")
    if [[ "$actual" == "$expected" ]]; then
        echo "PASS: $desc"
    else
        echo "FAIL: $desc (expected '$expected', got '$actual')"
        FAILED=1
    fi
}

check "closes older PRs for the same package only" pkg-update/zellij-v0.46.2 "1 2"
check "closes nothing without older PRs" pkg-update/lazygit-v0.69.0 ""
check "closes nothing when the branch has no open PR" pkg-update/zellij-v0.47.0 ""
check "closes older PRs for the same group only" pkg-update/zellij-group-v1.0-2.1 "6"

exit "$FAILED"
