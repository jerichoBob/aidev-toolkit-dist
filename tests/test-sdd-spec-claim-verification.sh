#!/bin/bash
#
# Integration tests for spec-claim-check.py and the /sdd-spec "Verify code-state claims" step
# (spec v117, Phase 4: AC-1 to AC-6). Runs the real script against a fixture project — no mocks.
#   fixtures/claim-check/proj: engine.py (one hardcoded constant), batch_runner.py (live config)
#
# Out of scope here: the model's confirm-or-contradict judgement on a `found` claim
# (sdd-spec.md Step 4.45); that is covered by the opt-in tests/test-behavior-live.sh.
#

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CHECK="$REPO_DIR/modules/sdd/scripts/spec-claim-check.py"
SKILL="$REPO_DIR/modules/sdd/skills/sdd-spec.md"
PROJ="$SCRIPT_DIR/fixtures/claim-check/proj"
PASS=0
FAIL=0

pass() { echo "  ✓ $1"; ((PASS++)) || true; }
fail() { echo "  ✗ $1"; ((FAIL++)) || true; }
has() { case "$1" in *"$2"*) return 0;; *) return 1;; esac; }
check() { if has "$2" "$3"; then pass "$1"; else fail "$1 (missing: $3)"; fi; }
check_not() { if has "$2" "$3"; then fail "$1 (unexpected: $3)"; else pass "$1"; fi; }

command -v python3 >/dev/null || { echo "python3 not available — blocked"; exit 0; }

# c <draft>: run from inside the fixture project, draft on stdin, stdout only
c() { (cd "$PROJ" && printf '%s\n' "$1" | python3 -B "$CHECK" 2>/dev/null); }
# status_of <output>: first field of the first line
status_of() { printf '%s\n' "$1" | sed -n 1p | cut -f1; }

wrap() { printf '## Why (Problem Statement)\n\n### Context\n\n- %s\n\n## What (Requirements)\n\n- target state\n' "$1"; }

echo ""
echo "Test: a claim the source confirms is returned as 'found' with the line to read (AC-1)"
OUT=$(c "$(wrap '`engine.py` currently defines `RULE3_SATURATION_HEIGHT_FLOOR` as a hardcoded constant.')")
[ "$(status_of "$OUT")" = "found" ] && pass "status found" || fail "expected found, got: $OUT"
check "names the file" "$OUT" "engine.py"
check "names the symbol" "$OUT" "RULE3_SATURATION_HEIGHT_FLOOR"
[ "$(printf '%s\n' "$OUT" | sed -n 1p | cut -f4)" = "2" ] && pass "points at line 2 of engine.py" || fail "wrong line: $OUT"

echo ""
echo "Test: a claim the source contradicts is flagged for rewrite (AC-2)"
OUT=$(c "$(wrap '`engine.py` currently sources `RULE1_THRESHOLD` from a module-level constant.')")
[ "$(status_of "$OUT")" = "symbol-not-in-file" ] && pass "status symbol-not-in-file" || fail "expected symbol-not-in-file, got: $OUT"

echo ""
echo "Test: a claim naming a file that does not exist is unverified (AC-3)"
OUT=$(c "$(wrap '`missing_module.py` currently handles retries for the batch.')")
[ "$(status_of "$OUT")" = "file-missing" ] && pass "status file-missing" || fail "expected file-missing, got: $OUT"
OUT=$(c "$(wrap 'The helper `no_such_function` is hardcoded in the loader.')")
[ "$(status_of "$OUT")" = "symbol-missing" ] && pass "unknown symbol with no file: symbol-missing" || fail "expected symbol-missing, got: $OUT"

echo ""
echo "Test: a claim about the whole system is not asserted (AC-4)"
OUT=$(c "$(wrap 'The whole pipeline in `batch_runner.py` never retries.')")
[ "$(status_of "$OUT")" = "broad" ] && pass "status broad" || fail "expected broad, got: $OUT"

echo ""
echo "Test: no claims is a silent no-op (AC-6)"
OUT=$(c "$(wrap 'Add a `--dry-run` flag so the loop can print the queue.')")
[ -z "$OUT" ] && pass "no output for a new-feature request" || fail "expected no output, got: $OUT"
OUT=$(c "$(wrap 'The runner currently feels slow, in general.')")
[ -z "$OUT" ] && pass "a present-tense sentence naming nothing is not a claim" || fail "expected no output, got: $OUT"
(cd "$PROJ" && printf '%s\n' "$(wrap 'Nothing to check.')" | python3 -B "$CHECK" >/dev/null 2>&1); RC=$?
[ "$RC" -eq 0 ] && pass "exits 0 with no claims" || fail "exit $RC"

echo ""
echo "Test: only the Why section is checked (out of scope: What/How)"
OUT=$(c "$(printf '## Why\n\n- Plain motivation.\n\n## What\n\n- `engine.py` currently sources `RULE1_THRESHOLD` from a constant.\n')")
[ -z "$OUT" ] && pass "a claim in What is ignored" || fail "expected no output, got: $OUT"

echo ""
echo "Test: reads stay inside the project (Authorization)"
OUT=$(c "$(wrap '`../../../../etc/passwd` currently lists the accounts.')")
[ "$(status_of "$OUT")" = "file-missing" ] && pass "path outside the project is never read" || fail "expected file-missing, got: $OUT"

echo ""
echo "Test: quotes and backticks in the draft are data, not shell (heredoc-safe)"
OUT=$(c "$(wrap '`engine.py` currently has "$(touch /tmp/claim-check-injected)" in it.')")
[ ! -e /tmp/claim-check-injected ] && pass "no command was executed" || fail "command injected (a file was created at /tmp/claim-check-injected)"

echo ""
echo "Test: the progress line goes to stderr, not stdout"
ERR=$(cd "$PROJ" && printf '%s\n' "$(wrap '`engine.py` currently defines `RULE3_SATURATION_HEIGHT_FLOOR`.')" | python3 -B "$CHECK" 2>&1 >/dev/null)
check "structured stderr line" "$ERR" "step=scan outcome=ok claims=1"

echo ""
echo "Test: the skill carries the step, the statuses and the report line"
SK=$(cat "$SKILL")
check "step 4.45 present" "$SK" "Verify code-state claims"
check "calls the script by installed path" "$SK" "modules/sdd/scripts/spec-claim-check.py"
for s in found symbol-not-in-file file-missing symbol-missing broad; do check "handles status $s" "$SK" "\`$s\`"; done
check "flag prefix" "$SK" "**Unverified assumption:**"
check "report line" "$SK" "Code-state claims: {N} verified, {M} rewritten, {K} flagged unverified"
check "silent when none (AC-6)" "$SK" "Omit the whole line"
STEP=$(grep -n "Verify code-state claims\*\* (always run" "$SKILL" | head -1 | cut -d: -f1)
SEC=$(grep -n "^4.5. \*\*Populate the Security section" "$SKILL" | head -1 | cut -d: -f1)
[ -n "$STEP" ] && [ -n "$SEC" ] && [ "$STEP" -lt "$SEC" ] && pass "step sits before Step 4.5" || fail "step order wrong ($STEP vs $SEC)"

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
