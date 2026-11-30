#!/bin/bash
# Test: spec v141 — spec-loop-gates.py classify gates real gates and nothing else.
# Runs the real script over tests/fixtures/spec-loop-gate-tasks.txt (real task lines) — no mocks, no stubs.
# Fixture line: "EXPECTED :: KIND :: task text" (KIND * pins only BUILDABLE/GATED).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
GATES="$REPO_DIR/modules/sdd/scripts/spec-loop-gates.py"
FIXTURE="$SCRIPT_DIR/fixtures/spec-loop-gate-tasks.txt"
NO_CONFIG="$SCRIPT_DIR/fixtures/no-such-spec-loop-config.yaml"   # absent on purpose: defaults apply
PASS=0
FAIL=0

pass() { echo "  ✓ $1"; ((PASS++)) || true; }
fail() { echo "  ✗ $1"; ((FAIL++)) || true; }

command -v python3 >/dev/null || { echo "python3 not available — blocked"; exit 0; }
[ -f "$FIXTURE" ] || { echo "fixture missing: $FIXTURE"; exit 1; }

# classify_line <task> — prints "GATED|BUILDABLE<TAB>kind"; task goes on stdin, never in a shell argument to python
classify_line() {
    printf '%s\n' "$1" | python3 "$GATES" classify --stdin --file "$NO_CONFIG" 2>/dev/null | head -1 | awk -F'\t' '{gsub(/ +$/,"",$1); print $1 "\t" $2}'
}

echo ""
echo "Test: every fixture line classifies as expected, both directions (AC-7)"
N=0
while IFS= read -r line; do
    case "$line" in ''|'#'*) continue;; esac
    expected="${line%% :: *}"; rest="${line#* :: }"
    kind="${rest%% :: *}"; task="${rest#* :: }"
    got=$(classify_line "$task"); got_state="${got%%$'\t'*}"; got_kind="${got#*$'\t'}"
    ((N++)) || true
    if [ "$got_state" != "$expected" ]; then
        fail "expected $expected, got $got_state/$got_kind: $task"
    elif [ "$kind" != "*" ] && [ "$got_kind" != "$kind" ]; then
        fail "expected kind $kind, got $got_kind: $task"
    else
        pass "$expected ($got_kind): ${task:0:70}"
    fi
done < "$FIXTURE"
[ "$N" -ge 30 ] && pass "fixture has $N lines (both directions covered)" || fail "fixture has only $N lines"

echo ""
echo "Test: unknown task is gated, not built (fail closed, AC-6)"
got=$(classify_line "Ponder the shape of the thing")
[ "$got" = $'GATED\tunclassified' ] && pass "unclassified stays gated" || fail "got: $got"

echo ""
echo "Test: classify logs the deciding rule on stderr (AC-8)"
ERR=$(printf '%s\n' "Draft the three rules in at most ten lines" | python3 "$GATES" classify --stdin --file "$NO_CONFIG" 2>&1 >/dev/null)
case "$ERR" in *"step=classify"*"kind=buildable"*"rule="*) pass "buildable line names its rule";; *) fail "no rule in log: $ERR";; esac
ERR=$(printf '%s\n' "Ponder the shape of the thing" | python3 "$GATES" classify --stdin --file "$NO_CONFIG" 2>&1 >/dev/null)
case "$ERR" in *"kind=unclassified"*"rule=fail-closed"*) pass "unknown line logs rule=fail-closed";; *) fail "no fail-closed rule in log: $ERR";; esac
ERR=$(printf '%s\n' "Send the weekly summary to the team in Slack" | python3 "$GATES" classify --stdin --file "$NO_CONFIG" 2>&1 >/dev/null)
case "$ERR" in *"kind=message"*"rule=message"*) pass "gated line logs the gate name";; *) fail "no gate rule in log: $ERR";; esac

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
