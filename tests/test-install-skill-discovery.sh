#!/bin/bash
#
# Integration tests for spec v125 (installed-set manifest): the real install.sh and uninstall.sh run
# against a scratch HOME — no mocks, no stubs, never the real ~/.claude.
#
# Covers AC-2 (manifest), AC-3 (user files survive install, re-install and uninstall), AC-4 (a
# skill the previous manifest lists and this install no longer ships is cleaned up), AC-5
# (uninstall reads the manifest, including the 7 skills the old hardcoded list missed) and AC-6
# (a missing or uncopyable skill exits non-zero). Also checks the audit lines in install.log.
#
# Drift guard (US-3): the expected set is built from the skill files on disk, so a skill file that
# the installer does not install fails this test. Not covered yet: AC-1's "no installer edit" half,
# which needs the glob-discovery tasks of v125 Phase 1 (the skill arrays are still in install.sh).
#
# Needs a GitHub token (install.sh checks `gh auth status`); without one the test is BLOCKED.
#

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PASS=0
FAIL=0
BLOCKED=0

pass() { echo "  ✓ $1"; ((PASS++)) || true; }
fail() { echo "  ✗ $1"; ((FAIL++)) || true; }
blocked() { echo "  ⊘ $1 [BLOCKED: $2]"; ((BLOCKED++)) || true; }
has() { case "$1" in *"$2"*) return 0;; *) return 1;; esac; }
check() { if has "$2" "$3"; then pass "$1"; else fail "$1 (missing: $3)"; fi; }
check_not() { if has "$2" "$3"; then fail "$1 (unexpected: $3)"; else pass "$1"; fi; }
eq() { if [ "$2" = "$3" ]; then pass "$1"; else fail "$1 (expected '$3', got '$2')"; fi; }

command -v python3 >/dev/null 2>&1 || { echo "python3 not available — blocked"; exit 0; }
if [ -z "${GH_TOKEN:-}" ]; then GH_TOKEN="$(gh auth token 2>/dev/null || true)"; export GH_TOKEN; fi
if [ -z "${GH_TOKEN:-}" ]; then echo "  ⊘ install tests [BLOCKED: no GitHub token; install.sh checks gh auth]"; exit 0; fi

WORK="$(mktemp -d "${TMPDIR:-/tmp}/aidev-install-test.XXXXXX")"   # left for the OS to clear

# new_home <name>: scratch HOME holding a copy of this repo as ~/.claude/aidev-toolkit.
# install.sh updates an existing toolkit checkout with `git fetch origin main`, so the copy is a
# small git repo whose `origin` is a local bare clone of itself: offline, and always up to date.
new_home() {
  local h="$WORK/$1" t
  t="$h/.claude/aidev-toolkit"
  mkdir -p "$t"
  tar -C "$REPO_DIR" --exclude=.git --exclude=.claude --exclude=tests/results -cf - . | tar -C "$t" -xf -
  (
    cd "$t" || exit 1
    git init -q -b main
    git add -A
    git -c user.email=t@t -c user.name=t commit -qm fixture
    git clone -q --bare . "$h/origin.git"
    git remote add origin "$h/origin.git"
    git fetch -q origin main
  ) >/dev/null 2>&1 || { echo "BLOCKED: could not build the fixture toolkit repo" >&2; exit 0; }
  echo "$h"
}
install_in() { HOME="$1" bash "$1/.claude/aidev-toolkit/scripts/install.sh" --quiet 2>&1; }
uninstall_in() { HOME="$1" bash "$1/.claude/aidev-toolkit/scripts/uninstall.sh" 2>&1; }
shipped() { # skill files on disk in the toolkit directory (skills/*.md, modules/*/skills/*.md), one name per line
  local t="$1/.claude/aidev-toolkit" f
  for f in "$t"/skills/*.md "$t"/modules/*/skills/*.md; do
    [ -f "$f" ] || continue
    [ "$(basename "$f")" = "SKILL-TEMPLATE.md" ] && continue
    basename "$f"
  done | sort -u
}

echo ""
echo "Test: a fresh install writes the manifest and puts every shipped skill in both directories (AC-2)"
H="$(new_home fresh)"
OUT="$(install_in "$H")"; RC=$?
eq "install exits 0" "$RC" "0"
M="$H/.claude/aidev-toolkit/.installed-skills"
[ -f "$M" ] && pass "manifest written at ~/.claude/aidev-toolkit/.installed-skills" || fail "manifest missing"
MISSING_CMD=""; MISSING_SK=""; MISSING_M=""
while IFS= read -r s; do
  [ -f "$H/.claude/commands/$s" ] || MISSING_CMD="$MISSING_CMD $s"
  [ -f "$H/.claude/skills/$s" ] || MISSING_SK="$MISSING_SK $s"
  grep -qxF "$s" "$M" 2>/dev/null || MISSING_M="$MISSING_M $s"
done < <(shipped "$H")
eq "no shipped skill missing from commands/" "$MISSING_CMD" ""
eq "no shipped skill missing from skills/" "$MISSING_SK" ""
eq "no shipped skill missing from the manifest" "$MISSING_M" ""
eq "manifest lists exactly the files in commands/" "$(sort "$M")" "$(ls "$H/.claude/commands" | sort)"
eq "manifest lists exactly the files in skills/" "$(sort "$M")" "$(ls "$H/.claude/skills" | sort)"
eq "manifest has no duplicate lines" "$(sort "$M" | uniq -d)" ""

echo ""
echo "Test: the audit log records each install (actor, action, resource, timestamp, outcome)"
LOG="$H/.claude/aidev-toolkit/install.log"
[ -f "$LOG" ] && pass "install.log exists" || fail "install.log missing"
L1="$(grep 'action=install' "$LOG" | head -1)"
check "timestamp" "$L1" "ts="
check "actor" "$L1" "actor="
check "action" "$L1" "action=install"
check "resource" "$L1" "resource="
check "outcome" "$L1" "outcome=success"
eq "one install line per skill" "$(grep -c 'action=install .*outcome=success' "$LOG")" "$(wc -l < "$M" | tr -d ' ')"

echo ""
echo "Test: a user's own command and skill survive install and re-install (AC-3)"
printf 'mine\n' > "$H/.claude/commands/mine.md"
printf 'mine\n' > "$H/.claude/skills/mine.md"
OUT="$(install_in "$H")"; RC=$?
eq "re-install exits 0" "$RC" "0"
[ -f "$H/.claude/commands/mine.md" ] && pass "commands/mine.md survives re-install" || fail "commands/mine.md was removed"
[ -f "$H/.claude/skills/mine.md" ] && pass "skills/mine.md survives re-install" || fail "skills/mine.md was removed"
check_not "mine.md is not in the manifest" "$(cat "$M")" "mine.md"
check_not "re-install reports no removals" "$OUT" "Removed stale"

echo ""
echo "Test: a skill the previous manifest lists and this install no longer ships is cleaned up (AC-4)"
printf 'old\n' > "$H/.claude/commands/retired-skill.md"
printf 'old\n' > "$H/.claude/skills/retired-skill.md"
printf 'retired-skill.md\n' >> "$M"
OUT="$(install_in "$H")"; RC=$?
eq "install exits 0" "$RC" "0"
[ ! -e "$H/.claude/commands/retired-skill.md" ] && pass "retired skill removed from commands/" || fail "retired skill still in commands/"
[ ! -e "$H/.claude/skills/retired-skill.md" ] && pass "retired skill removed from skills/" || fail "retired skill still in skills/"
check "removal is reported" "$OUT" "retired-skill.md"
check_not "manifest is rewritten without it" "$(cat "$M")" "retired-skill.md"
check "removal is audited" "$(cat "$LOG")" "action=remove"
[ -f "$H/.claude/commands/mine.md" ] && pass "mine.md still untouched" || fail "mine.md was removed"

echo ""
echo "Test: manifest entries that are not bare .md filenames are ignored"
printf 'keep\n' > "$H/.claude/outside.md"
printf '../outside.md\nsub/dir.md\n' >> "$M"
install_in "$H" >/dev/null
[ -f "$H/.claude/outside.md" ] && pass "a ../ entry removes nothing outside commands/ and skills/" || fail "../outside.md was removed"

echo ""
echo "Test: first install after an upgrade (no manifest) removes nothing"
H2="$(new_home upgrade)"
mkdir -p "$H2/.claude/commands" "$H2/.claude/skills"
printf 'legacy\n' > "$H2/.claude/commands/legacy.md"
printf 'legacy\n' > "$H2/.claude/skills/legacy.md"
OUT="$(install_in "$H2")"; RC=$?
eq "install exits 0" "$RC" "0"
[ -f "$H2/.claude/commands/legacy.md" ] && [ -f "$H2/.claude/skills/legacy.md" ] && pass "files not in any manifest are left alone" || fail "a pre-existing file was removed"

echo ""
echo "Test: a skill whose source file is missing is a hard failure (AC-6)"
H3="$(new_home missing)"
mv "$H3/.claude/aidev-toolkit/skills/lint.md" "$H3/.claude/aidev-toolkit/skills/lint.md.moved"
OUT="$(install_in "$H3")"; RC=$?
[ "$RC" -ne 0 ] && pass "install exits non-zero (exit $RC)" || fail "install exited 0 with a missing skill"
check "says which skill and why" "$OUT" "lint.md"
check "clear message" "$OUT" "could not be installed"
check_not "does not claim completion" "$OUT" "Installation complete"
check "failure is audited" "$(cat "$H3/.claude/aidev-toolkit/install.log")" "outcome=failure"
[ ! -f "$H3/.claude/aidev-toolkit/.installed-skills" ] && pass "no manifest is written for a failed install" || fail "manifest written despite the failure"

echo ""
echo "Test: a skill that cannot be copied is a hard failure (AC-6)"
H4="$(new_home readonly)"
install_in "$H4" >/dev/null
chmod a-w "$H4/.claude/commands"
if [ -w "$H4/.claude/commands" ]; then
  blocked "unwritable commands/ directory" "running as a user who can write to a read-only directory (root)"
else
  OUT="$(install_in "$H4")"; RC=$?
  [ "$RC" -ne 0 ] && pass "install exits non-zero (exit $RC)" || fail "install exited 0 with an unwritable directory"
  check "reports the copy failure" "$OUT" "copy failed"
  check_not "does not claim completion" "$OUT" "Installation complete"
fi
chmod u+w "$H4/.claude/commands"

echo ""
echo "Test: uninstall removes every manifest entry from both directories and spares the user's files (AC-3, AC-5)"
OLD7="backbone.md backbone-send.md backbone-inbox.md backbone-done.md gchat.md continue.md fathom.md"
for s in $OLD7; do
  [ -f "$H/.claude/commands/$s" ] || fail "setup: $s was not installed"
done
printf 'mine\n' > "$H/.claude/commands/mine.md"
OUT="$(uninstall_in "$H")"; RC=$?
eq "uninstall exits 0" "$RC" "0"
LEFT=""
while IFS= read -r s; do
  [ -e "$H/.claude/commands/$s" ] && LEFT="$LEFT commands/$s"
  [ -e "$H/.claude/skills/$s" ] && LEFT="$LEFT skills/$s"
done < "$H2/.claude/aidev-toolkit/.installed-skills"
eq "no toolkit skill is left in either directory" "$LEFT" ""
for s in $OLD7; do
  { [ ! -e "$H/.claude/commands/$s" ] && [ ! -e "$H/.claude/skills/$s" ]; } || fail "uninstall left $s (a skill the old hardcoded list missed)"
done
pass "the 7 skills the old hardcoded list missed are gone"
[ -f "$H/.claude/commands/mine.md" ] && [ -f "$H/.claude/skills/mine.md" ] && pass "mine.md survives uninstall in both directories" || fail "uninstall removed mine.md"
[ ! -d "$H/.claude/aidev-toolkit" ] && pass "toolkit directory removed" || fail "toolkit directory still present"
check "each removal is audited on screen" "$OUT" "action=remove"

echo ""
echo "Test: uninstall with no manifest falls back to the skills the toolkit ships and still spares user files"
H5="$(new_home nomanifest)"
install_in "$H5" >/dev/null
printf 'mine\n' > "$H5/.claude/commands/mine.md"
mv "$H5/.claude/aidev-toolkit/.installed-skills" "$H5/.installed-skills.moved"
OUT="$(uninstall_in "$H5")"; RC=$?
eq "uninstall exits 0" "$RC" "0"
check "warns that the manifest is missing" "$OUT" "No .installed-skills manifest"
[ ! -e "$H5/.claude/commands/commit.md" ] && pass "shipped skills are removed" || fail "commit.md left behind"
[ -f "$H5/.claude/commands/mine.md" ] && pass "mine.md survives" || fail "mine.md removed"

echo ""
echo "Test: the leftover fixes (AC-7, installer side)"
check "clean-install clones the dist repo" "$(cat "$REPO_DIR/scripts/clean-install.sh")" "gh repo clone jerichoBob/aidev-toolkit-dist "
check_not "clean-install no longer clones the source repo" "$(cat "$REPO_DIR/scripts/clean-install.sh")" "gh repo clone jerichoBob/aidev-toolkit \""
check_not "uninstall has no hardcoded skill list" "$(cat "$REPO_DIR/scripts/uninstall.sh")" '"sdd-spec-loop.md"'

echo ""
echo "Results: $PASS passed, $FAIL failed, $BLOCKED blocked"
[ "$FAIL" -eq 0 ]
