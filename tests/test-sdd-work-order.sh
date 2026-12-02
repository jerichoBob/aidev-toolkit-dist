#!/bin/bash
#
# Integration tests for the work-order pieces of spec v126 (Phases 1, 3 and 4):
#   - aid-config.sh: work-order-file get/set, work-order-path default and override,
#     path validation, the audit line on every write (AC-7)
#   - specs-parse.sh: spec-work-order, one spec and the bulk listing (AC-4 input)
#   - the shipped templates and skill text that carry the field and the flag
# Runs the real scripts against fixture specs in a temp directory — no mocks, no stubs.
#
# Out of scope here: the model's per-requirement scope check and the ranking it does
# (sdd-spec.md / sdd-spec-prioritize.md); those need a live model session.
#

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG="$REPO_DIR/modules/sdd/scripts/aid-config.sh"
PARSE="$REPO_DIR/modules/sdd/scripts/specs-parse.sh"
PRIORITIZE="$REPO_DIR/modules/sdd/skills/sdd-spec-prioritize.md"
SPEC_SKILL="$REPO_DIR/modules/sdd/skills/sdd-spec.md"
PASS=0
FAIL=0

pass() { echo "  ✓ $1"; ((PASS++)) || true; }
fail() { echo "  ✗ $1"; ((FAIL++)) || true; }
has() { case "$1" in *"$2"*) return 0;; *) return 1;; esac; }
check() { if has "$2" "$3"; then pass "$1"; else fail "$1 (missing: $3)"; fi; }
check_not() { if has "$2" "$3"; then fail "$1 (unexpected: $3)"; else pass "$1"; fi; }
eq() { if [ "$2" = "$3" ]; then pass "$1"; else fail "$1 (expected '$3', got '$2')"; fi; }

WORK="$(mktemp -d "${TMPDIR:-/tmp}/aidev-work-order-test.XXXXXX")"
# No cleanup trap on purpose: the temp dir is small and the OS clears its temp area.

# ---------------------------------------------------------------- aid-config
PROJ="$WORK/cfg"
mkdir -p "$PROJ"
cfg() { (cd "$PROJ" && bash "$CONFIG" "$@"); }

echo ""
echo "Test: work-order-path defaults to specs/work-order.md when nothing is configured (AC-7)"
eq "default path" "$(cfg work-order-path 2>/dev/null)" "specs/work-order.md"
eq "get on a missing config is empty" "$(cfg get work-order-file 2>/dev/null)" ""

echo ""
echo "Test: set work-order-file stores a nested path and work-order-path returns it (AC-7)"
OUT=$(cfg set work-order-file docs/work-orders/current.md 2>/dev/null)
eq "stdout keeps the 'key: value' contract" "$OUT" "work-order-file: docs/work-orders/current.md"
eq "get returns the path" "$(cfg get work-order-file)" "docs/work-orders/current.md"
eq "work-order-path returns the configured path" "$(cfg work-order-path)" "docs/work-orders/current.md"

echo ""
echo "Test: set replaces the key in place, with no duplicate line"
cfg set work-order-file specs/wo.md >/dev/null 2>&1
eq "one work-order-file line" "$(grep -c '^work-order-file:' "$PROJ/.aid/config.yaml")" "1"
eq "new value wins" "$(cfg work-order-path)" "specs/wo.md"
cfg set work-order-file 'specs/a&b\c.md' >/dev/null 2>&1
eq "a value with & and a backslash round-trips" "$(cfg get work-order-file)" 'specs/a&b\c.md'

echo ""
echo "Test: every write attempt emits one audit line (actor, action, resource, key, timestamp, outcome)"
ERR=$(cfg set work-order-file specs/wo.md 2>&1 >/dev/null)
check "audit line prefix" "$ERR" "aid-config ts="
check "actor" "$ERR" "actor="
check "action" "$ERR" "action=set"
check "resource" "$ERR" "resource=.aid/config.yaml"
check "key" "$ERR" "key=work-order-file"
check "success outcome" "$ERR" "outcome=ok"
eq "exactly one audit line" "$(printf '%s\n' "$ERR" | grep -c '^aid-config ')" "1"

echo ""
echo "Test: unsafe work-order paths are rejected, audited as failures, and leave the config untouched"
BEFORE=$(cat "$PROJ/.aid/config.yaml")
for bad in "/etc/passwd" "../outside.md" "a/../../b.md" ".."; do
  ERR=$(cfg set work-order-file "$bad" 2>&1 >/dev/null); RC=$?
  [ "$RC" -ne 0 ] && pass "'$bad' exits non-zero" || fail "'$bad' was accepted"
  check "'$bad' audited as failure" "$ERR" "outcome=failure"
done
eq "config unchanged after rejections" "$(cat "$PROJ/.aid/config.yaml")" "$BEFORE"

echo ""
echo "Test: a value with a newline is rejected for any key"
ERR=$(cfg set spec-guard $'true\nevil: 1' 2>&1 >/dev/null); RC=$?
[ "$RC" -ne 0 ] && pass "newline value exits non-zero" || fail "newline value accepted"
check_not "no injected key" "$(cat "$PROJ/.aid/config.yaml")" "evil:"

echo ""
echo "Test: an invalid value already in the file falls back to the default with a warning"
printf 'work-order-file: ../escape.md\n' > "$PROJ/.aid/config.yaml"
OUT=$(cfg work-order-path 2>"$WORK/warn.txt")
eq "falls back to the default" "$OUT" "specs/work-order.md"
check "warns on stderr" "$(cat "$WORK/warn.txt")" "ignoring invalid work-order-file"

echo ""
echo "Test: the existing spec-guard behavior is unchanged"
cfg set spec-guard true >/dev/null 2>&1
eq "spec-guard-enabled" "$(cfg spec-guard-enabled)" "true"

# ---------------------------------------------------------------- specs-parse
SP="$WORK/specs-proj"
mkdir -p "$SP/specs/completed"
mkfm() { # file, extra frontmatter line (may be empty)
  printf -- '---\nversion: 1\nname: x\ncreator: a@b.c\nowner: a@b.c\ndeveloper: ""\ndepends_on: []\n%s\n---\n\n# Spec\n' "$2" > "$1"
}
mkfm "$SP/specs/spec-v1-alpha.md" 'work_order: future'
mkfm "$SP/specs/spec-v2-beta.md" 'work_order: WO-3   # next quarter'
mkfm "$SP/specs/spec-v3-gamma.md" ''
mkfm "$SP/specs/spec-v4-delta.md" 'work_order: "WO-1"'
mkfm "$SP/specs/completed/spec-v5-epsilon.md" 'work_order: future'
mkfm "$SP/specs/spec-v6-zeta-api.md" 'work_order: future'
mkfm "$SP/specs/spec-v7-eta.md" '# work_order: future'
sp() { (cd "$SP" && bash "$PARSE" "$@"); }

echo ""
echo "Test: spec-work-order prints one spec's value, '—' when none is set"
eq "plain value" "$(sp spec-work-order v1)" "work_order: future"
eq "inline comment stripped" "$(sp spec-work-order v2)" "work_order: WO-3"
eq "no value means in scope" "$(sp spec-work-order v3)" "work_order: —"
eq "quotes stripped" "$(sp spec-work-order v4)" "work_order: WO-1"
eq "found in specs/completed/" "$(sp spec-work-order v5)" "work_order: future"
eq "layer-suffixed spec resolves" "$(sp spec-work-order v6-api)" "work_order: future"
eq "a commented-out field is not a value" "$(sp spec-work-order v7)" "work_order: —"
sp spec-work-order v99 >/dev/null 2>&1; RC=$?
[ "$RC" -ne 0 ] && pass "unknown version exits non-zero" || fail "unknown version exited 0"

echo ""
echo "Test: spec-work-order with no version lists every active spec that sets one"
BULK=$(sp spec-work-order)
check "v1" "$BULK" "$(printf 'v1\tfuture')"
check "v2" "$BULK" "$(printf 'v2\tWO-3')"
check "v4" "$BULK" "$(printf 'v4\tWO-1')"
check "layer suffix kept" "$BULK" "$(printf 'v6-api\tfuture')"
check_not "spec with no value is not listed" "$BULK" "v3"
check_not "completed specs are not listed" "$BULK" "v5"
check_not "commented-out field is not listed" "$BULK" "v7"
eq "four lines" "$(printf '%s\n' "$BULK" | grep -c .)" "4"
EMPTY="$WORK/no-specs"; mkdir -p "$EMPTY"
OUT=$(cd "$EMPTY" && bash "$PARSE" spec-work-order 2>/dev/null); RC=$?
eq "no specs directory: no output" "$OUT" ""
eq "no specs directory: exit 0" "$RC" "0"

echo ""
echo "Test: spec-roles still resolves through the shared lookup"
ROLES=$(sp spec-roles v1)
check "creator" "$ROLES" "creator: a@b.c"
check "owner" "$ROLES" "owner: a@b.c"
check "layer-suffixed roles" "$(sp spec-roles v6-api)" "owner: a@b.c"
sp spec-roles v99 >/dev/null 2>&1; RC=$?
[ "$RC" -ne 0 ] && pass "spec-roles on an unknown version exits non-zero" || fail "exited 0"

# ---------------------------------------------------------------- templates and skills
echo ""
echo "Test: both spec templates carry the optional field as a comment (absent means in scope)"
for t in "$REPO_DIR/specs/TEMPLATE.md" "$REPO_DIR/modules/sdd/templates/TEMPLATE.md"; do
  name="${t#"$REPO_DIR"/}"
  check "$name has the field" "$(cat "$t")" "# work_order: future"
  check "$name lists the accepted values" "$(cat "$t")" "future | WO-<n>"
done
cp "$REPO_DIR/modules/sdd/templates/TEMPLATE.md" "$SP/specs/spec-v8-from-template.md"
eq "a spec made from the template reads as in scope" "$(sp spec-work-order v8)" "work_order: —"

echo ""
echo "Test: the work-order file format ships with its rules"
WO=$(cat "$REPO_DIR/modules/sdd/templates/WORK-ORDER.md")
check "id heading" "$WO" "# Work Order: WO-1"
check "in-scope section" "$WO" "## In scope"
check "not-in-scope section" "$WO" "## Not in scope"
check "accepted values documented" "$WO" "\`future\` or \`WO-<n>\`"
check "absent means in scope" "$WO" "Absent: the spec is in scope"

echo ""
echo "Test: the skills carry the step, the flag and the section"
PR=$(cat "$PRIORITIZE")
SK=$(cat "$SPEC_SKILL")
check "prioritize argument hint" "$(sed -n 5p "$PRIORITIZE")" "[--include-out-of-scope]"
check "prioritize resolves the path by script" "$PR" "aid-config.sh work-order-path"
check "prioritize reads work_order by script" "$PR" "specs-parse.sh spec-work-order"
check "prioritize silent without a file (AC-6)" "$PR" "skip this step silently"
check "prioritize separate section" "$PR" "Outside current work order"
check "prioritize override rule" "$PR" "--include-out-of-scope"
check "sdd-spec loads the work order" "$SK" "Step 0.9: Load the Work Order"
check "sdd-spec silent without a file (AC-6)" "$SK" "skip this step silently"
SC=$(grep -n "^## Step 0.9" "$SPEC_SKILL" | head -1 | cut -d: -f1)
CF=$(grep -n "^## Config Flow" "$SPEC_SKILL" | head -1 | cut -d: -f1)
[ -n "$SC" ] && [ -n "$CF" ] && [ "$SC" -lt "$CF" ] && pass "step 0.9 runs before the flows" || fail "step order wrong ($SC vs $CF)"

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
