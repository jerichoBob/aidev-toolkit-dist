#!/bin/bash
#
# Integration tests for spec-neighbors.py (spec v128, Phase 4: AC-9, AC-12 to AC-16).
# Runs the real script against two fixture projects of different layout and size — no mocks, no stubs.
#   proj-a: 4 specs (a near-duplicate pair, an unrelated spec, one in specs/completed/) and a category file
#   proj-b: 2 specs, no specs/completed/, no category file
#

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
NEIGHBORS="$REPO_DIR/modules/sdd/scripts/spec-neighbors.py"
SKILL="$REPO_DIR/modules/sdd/skills/sdd-spec.md"
FIX="$SCRIPT_DIR/fixtures/spec-neighbors"
PASS=0
FAIL=0

pass() { echo "  ✓ $1"; ((PASS++)) || true; }
fail() { echo "  ✗ $1"; ((FAIL++)) || true; }
has() { case "$1" in *"$2"*) return 0;; *) return 1;; esac; }
check() { if has "$2" "$3"; then pass "$1"; else fail "$1 (missing: $3)"; fi; }
check_not() { if has "$2" "$3"; then fail "$1 (unexpected: $3)"; else pass "$1"; fi; }

command -v python3 >/dev/null || { echo "python3 not available — blocked"; exit 0; }

# q <project> <request> [extra args]: run from inside the project (its own ./specs), request on stdin
q() {
    local proj="$1" req="$2"; shift 2
    (cd "$FIX/$proj" && printf '%s\n' "$req" | python3 -B "$NEIGHBORS" --query - "$@" 2>/dev/null)
}

echo ""
echo "Test: a request that restates a spec ranks the near-duplicate pair first, as 'extend' (AC-9, AC-10)"
OUT=$(q proj-a "export the classification results to a CSV file with a header row")
TOP=$(echo "$OUT" | sed -n 1p | cut -f3); SECOND=$(echo "$OUT" | sed -n 2p | cut -f3)
case "$TOP $SECOND" in "v1 v2"|"v2 v1") pass "v1 and v2 are the two nearest ($TOP, $SECOND)";; *) fail "expected v1/v2 first, got: $TOP $SECOND";; esac
check "nearest is in the extend band" "$(echo "$OUT" | sed -n 1p | cut -f2)" "extend"
[ "$(echo "$OUT" | wc -l | tr -d ' ')" -le 5 ] && pass "at most five neighbors" || fail "more than five lines"

echo ""
echo "Test: a request unrelated to every spec returns nothing close (AC-14)"
OUT=$(q proj-a "satellite telemetry antenna calibration for orbital drones")
check_not "no extend band" "$OUT" "extend"
check_not "no related band" "$OUT" "related"

echo ""
echo "Test: a completed spec is found, with its category (AC-9)"
OUT=$(q proj-a "group unread email by urgency in a morning digest")
LINE=$(echo "$OUT" | sed -n 1p)
check "nearest is v4" "$LINE" "	v4	"
check "marked completed" "$LINE" "	completed	"
check "category comes from the project's own specs/spec-categories.md" "$LINE" "	Mail	"

echo ""
echo "Test: a smaller project with no completed/ and no category file works (AC-15)"
OUT=$(q proj-b "add a dark mode toggle to the settings page"); RC=$?
LINE=$(echo "$OUT" | sed -n 1p)
check "nearest is the dark-mode spec" "$LINE" "	v1	"
check "category shows ? when the project has no category file" "$LINE" "	?	"
check_not "only this project's specs are listed (no toolkit spec leaks in)" "$OUT" "spec-loop"
[ "$RC" -eq 0 ] && pass "exit 0" || fail "exit $RC"

echo ""
echo "Test: --specs-dir lets it run from anywhere, same result as running inside the project (AC-15)"
A=$(printf '%s\n' "export classification results as csv" | python3 -B "$NEIGHBORS" --query - --specs-dir "$FIX/proj-a/specs" 2>/dev/null)
B=$(q proj-a "export classification results as csv")
[ -n "$A" ] && [ "$A" = "$B" ] && pass "identical output from another working directory" || fail "outputs differ"

echo ""
echo "Test: empty request, empty project and missing specs directory do not fail (AC-12, AC-14)"
OUT=$(q proj-a ""); RC=$?
[ "$RC" -eq 0 ] && [ -z "$OUT" ] && pass "empty request: exit 0, no output" || fail "empty request: rc=$RC out=$OUT"
OUT=$(printf '%s\n' "anything at all" | python3 -B "$NEIGHBORS" --query - --specs-dir "$SCRIPT_DIR/fixtures/spec-overlap/empty/specs" 2>/dev/null); RC=$?
[ "$RC" -eq 0 ] && [ -z "$OUT" ] && pass "no specs: exit 0, no output" || fail "no specs: rc=$RC out=$OUT"

echo ""
echo "Test: the same input always gives the same output (AC-14)"
R1=$(q proj-a "classification csv export header"); R2=$(q proj-a "classification csv export header")
[ -n "$R1" ] && [ "$R1" = "$R2" ] && pass "repeat run is identical" || fail "outputs differ between runs"

echo ""
echo "Test: --criteria prints the neighbor's user stories and acceptance criteria (AC-9)"
OUT=$(q proj-a "export classification results as csv" --criteria)
check "user story shown" "$OUT" "US-1"
check "acceptance criterion shown" "$OUT" "AC-1"

echo ""
echo "Test: the report counts specs, lists the pair and writes nothing without --out (AC-13)"
BEFORE=$(find "$FIX" -type f | wc -l | tr -d ' ')
REP=$(cd "$FIX/proj-a" && python3 -B "$NEIGHBORS" --report --threshold 0.15 2>/dev/null); RC=$?
AFTER=$(find "$FIX" -type f | wc -l | tr -d ' ')
[ "$RC" -eq 0 ] && pass "exit 0" || fail "exit $RC"
check "spec and completed counts" "$REP" "Specs analysed: 4 (1 completed)"
check "the near-duplicate pair is in the top pairs" "$REP" "v1 / v2"
check "category overlap section from the project's category file" "$REP" "Data export"
[ "$BEFORE" = "$AFTER" ] && pass "no file written without --out" || fail "files changed: $BEFORE -> $AFTER"
OUT=$(cd "$FIX/proj-a" && python3 -B "$NEIGHBORS" --report --out /dev/null/nope/report.md 2>&1); RC=$?
[ "$RC" -eq 2 ] && pass "unwritable --out fails with exit 2" || fail "unwritable --out: rc=$RC"
check "and says why" "$OUT" "cannot write"

echo ""
echo "Test: the log line names the step and outcome (AP-002)"
ERR=$(cd "$FIX/proj-a" && printf 'csv export\n' | python3 -B "$NEIGHBORS" --query - 2>&1 >/dev/null)
check "load line" "$ERR" "step=load outcome=ok specs=4 categories=4"
check "query line" "$ERR" "step=query outcome=ok"

echo ""
echo "Test: /sdd-spec runs the step before any version number and never blocks on it (AC-9, AC-10, AC-12)"
SK=$(cat "$SKILL")
check "step exists" "$SK" "Step 0.8: Find the Nearest Specs"
check "calls the shipped script by installed path" "$SK" "modules/sdd/scripts/spec-neighbors.py"
check "request goes on stdin, not in an argument" "$SK" "--query - --criteria <<'REQUEST'"
check "runs before a version number is taken" "$SK" "Run this before any version number is taken"
check "skip path never blocks spec creation" "$SK" "Neighbor step skipped"
check "offers extend first" "$SK" "*Extend {vN}* (recommended)"
check "related neighbors are linked" "$SK" "Related: vN, vM"

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
