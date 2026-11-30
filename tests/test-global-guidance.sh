#!/bin/bash
# Test: v129 global guidance delivery. Real script, temp HOME, no mocks.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
OFFER="$REPO_DIR/scripts/offer-global-guidance.sh"
TEMPLATE="$REPO_DIR/templates/global-claude.md"
MARKER="follow every list of blockers"
PASS=0
FAIL=0
pass() { echo "  ✓ $1"; ((PASS++)) || true; }
fail() { echo "  ✗ $1"; ((FAIL++)) || true; }
count() { grep -cF "$MARKER" "$1" 2>/dev/null || true; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
echo ""
echo "Test: global guidance (v129)"

# Template carries the rule, short enough to stay a guideline (AC-1, AC-6)
if [ "$(count "$TEMPLATE")" = "1" ]; then pass "template contains the rule once"; else fail "template rule count"; fi
LEN=$(grep -F "$MARKER" "$TEMPLATE" | wc -l | tr -d ' ')
[ "$LEN" -le 5 ] && pass "rule is at most five lines" || fail "rule too long"
grep -F "$MARKER" "$TEMPLATE" | grep -q "do not invent one" && pass "rule says not to invent paths" || fail "invent clause missing"

# Existing file with user edits, no terminal: hint only, file untouched
export HOME="$TMP/h1"; mkdir -p "$HOME/.claude"
printf '# Mine\n\nuser edit line\n' > "$HOME/.claude/CLAUDE.md"
cp "$HOME/.claude/CLAUDE.md" "$TMP/before1"
OUT="$("$OFFER" < /dev/null)"
cmp -s "$TMP/before1" "$HOME/.claude/CLAUDE.md" && pass "no terminal: file unchanged" || fail "file changed without consent"
case "$OUT" in *"--append"*) pass "no terminal: prints how to add it" ;; *) fail "no hint printed" ;; esac
[ ! -f "$HOME/.config/aidev/guidance-offered" ] && pass "no terminal: not recorded as asked" || fail "recorded as asked"

# --append keeps user content, adds the rule once, logs an audit line
"$OFFER" --append > /dev/null
grep -q "user edit line" "$HOME/.claude/CLAUDE.md" && pass "--append preserves user content" || fail "user content lost"
[ "$(count "$HOME/.claude/CLAUDE.md")" = "1" ] && pass "--append adds the rule once" || fail "rule count after append"
grep -q "action=append.*outcome=ok" "$HOME/.config/aidev/guidance-audit.log" && pass "audit line written" || fail "no audit line"

# Repeat runs are idempotent
"$OFFER" --append > /dev/null; "$OFFER" < /dev/null > /dev/null
[ "$(count "$HOME/.claude/CLAUDE.md")" = "1" ] && pass "repeat runs keep one copy" || fail "rule duplicated"

# --pending / --decline drive the /aid-update question
export HOME="$TMP/h3"; mkdir -p "$HOME/.claude"; printf 'x\n' > "$HOME/.claude/CLAUDE.md"
"$OFFER" --pending && pass "--pending: offer waiting" || fail "--pending should exit 0"
"$OFFER" --decline > /dev/null
"$OFFER" --pending && fail "--pending after decline" || pass "--pending: quiet after decline"
[ "$(count "$HOME/.claude/CLAUDE.md")" = "0" ] && pass "--decline leaves the file alone" || fail "decline changed file"
grep -q "action=offer.*outcome=declined" "$HOME/.config/aidev/guidance-audit.log" && pass "decline audited" || fail "decline not audited"
"$OFFER" --pending && fail "--pending: already asked must not be pending" || pass "--pending: exit 1 once asked"
export HOME="$TMP/h4"; mkdir -p "$HOME/.claude"
"$OFFER" --pending && fail "--pending: no CLAUDE.md must not be pending" || pass "--pending: exit 1 with no CLAUDE.md"
export HOME="$TMP/h3"
SK="$REPO_DIR/skills/aid-update.md"
grep -q "offer-global-guidance.sh --pending" "$SK" && grep -q "AskUserQuestion" "$SK" && pass "aid-update skill asks via AskUserQuestion" || fail "skill missing the question"

# Missing file: nothing created (fresh installs use the template copy in install.sh)
export HOME="$TMP/h2"; mkdir -p "$HOME/.claude"
"$OFFER" --append > /dev/null
[ ! -f "$HOME/.claude/CLAUDE.md" ] && pass "no CLAUDE.md: nothing created" || fail "created a file"

# Fresh install path: install.sh copies the template, which holds the rule (AC-4)
grep -q 'cp "$TOOLKIT_DIR/templates/global-claude.md"' "$REPO_DIR/scripts/install.sh" && pass "install.sh copies the template on fresh install" || fail "template copy missing"
grep -q "offer-global-guidance.sh" "$REPO_DIR/scripts/install.sh" && pass "install.sh calls the offer for existing files" || fail "install.sh does not call the offer"

# ---------------------------------------------------------------------------
# v130: voice, established tool and manual-migration rules ("Working With Teams and Deploys")
# ---------------------------------------------------------------------------
M2="in the user's own voice"
H2="## Working With Teams and Deploys"
count2() { grep -cF "$M2" "$1" 2>/dev/null || true; }
section() { awk -v h="$H2" '$0==h{f=1;next} f&&/^(## |---)/{exit} f' "$1"; }
echo ""
echo "Test: v130 rules in the template (AC-1 to AC-4, AC-6)"
[ "$(count2 "$TEMPLATE")" = "1" ] && pass "template carries the voice rule once" || fail "voice rule count in template"
[ "$(grep -cxF "$H2" "$TEMPLATE")" = "1" ] && pass "its own section heading, once" || fail "section heading count"
HL=$(grep -nF "$MARKER" "$TEMPLATE" | head -1 | cut -d: -f1); HS=$(grep -nxF "$H2" "$TEMPLATE" | cut -d: -f1)
[ -n "$HL" ] && [ -n "$HS" ] && [ "$HS" -gt "$HL" ] && pass "separate from (after) the blockers rule" || fail "section not separate from v129's rule"
[ "$(section "$TEMPLATE" | grep -c '^- ')" = "3" ] && pass "three rules, one bullet each" || fail "expected three bullets"
[ "$(section "$TEMPLATE" | wc -l | tr -d ' ')" -le 10 ] && pass "section is at most ten lines (AC-4)" || fail "section longer than ten lines"
section "$TEMPLATE" | grep -q "disclose AI use" && pass "voice rule lets the user ask for disclosure (AC-6)" || fail "disclosure clause missing"
section "$TEMPLATE" | grep -q 'git log' && section "$TEMPLATE" | grep -q "established\|earlier work" && pass "established-tool rule searches scripts and git log (AC-2)" || fail "established-tool rule missing"
section "$TEMPLATE" | grep -q "applied by hand" && section "$TEMPLATE" | grep -q "ask before any push that triggers an automatic deploy" && pass "manual-migration rule asks before an auto-deploying push (AC-3)" || fail "manual-migration rule missing"

echo ""
echo "Test: v130 delivery to an existing file (AC-5)"
export HOME="$TMP/h5"; mkdir -p "$HOME/.claude"; printf '# Mine\n\nuser edit line\n' > "$HOME/.claude/CLAUDE.md"
LIST="$("$OFFER" --list)"
case "$LIST" in *blockers*teams-deploys*) pass "--list names both waiting rules, in order" ;; *) fail "--list: $LIST" ;; esac
"$OFFER" --append > /dev/null
[ "$(count2 "$HOME/.claude/CLAUDE.md")" = "1" ] && [ "$(count "$HOME/.claude/CLAUDE.md")" = "1" ] && pass "--append adds each rule once" || fail "rule counts after append"
grep -q "user edit line" "$HOME/.claude/CLAUDE.md" && pass "user content preserved" || fail "user content lost"
grep -qxF "$H2 (from aidev-toolkit)" <(sed 's/^## /## /' "$HOME/.claude/CLAUDE.md") && pass "appended under its own heading" || fail "appended heading missing"
[ "$(awk -v h="$H2 (from aidev-toolkit)" '$0==h{f=1;next} f&&/^## /{exit} f&&/^- /' "$HOME/.claude/CLAUDE.md" | wc -l | tr -d ' ')" = "3" ] && pass "all three rules appended" || fail "appended bullet count"
grep -q "rule=teams-deploys outcome=ok" "$HOME/.config/aidev/guidance-audit.log" && pass "audit line names the rule" || fail "audit missing the rule"
printf 'my own note after the rules\n' >> "$HOME/.claude/CLAUDE.md"
"$OFFER" --append > /dev/null; "$OFFER" < /dev/null > /dev/null; "$OFFER" --append teams-deploys > /dev/null
[ "$(count2 "$HOME/.claude/CLAUDE.md")" = "1" ] && [ "$(count "$HOME/.claude/CLAUDE.md")" = "1" ] && pass "repeat runs add nothing (installed once)" || fail "rules duplicated on repeat"
grep -q "my own note after the rules" "$HOME/.claude/CLAUDE.md" && pass "user edits after the rules survive repeat runs" || fail "user edit lost"
"$OFFER" --pending && fail "--pending after both appended" || pass "--pending: quiet once both are present"

echo ""
echo "Test: someone who answered v129 long ago is asked only about the new rules (AC-5)"
export HOME="$TMP/h6"; mkdir -p "$HOME/.claude" "$HOME/.config/aidev"
{ printf '# Mine\n\nuser edit line\n\n## Blockers and Paths (from aidev-toolkit)\n\n'; grep -F "$MARKER" "$TEMPLATE" | head -1; } > "$HOME/.claude/CLAUDE.md"
date -u +%Y-%m-%dT%H:%M:%SZ > "$HOME/.config/aidev/guidance-offered"
"$OFFER" --pending && pass "--pending: the new rules are waiting" || fail "--pending should exit 0"
[ "$("$OFFER" --list)" = "teams-deploys" ] && pass "--list names only the new rule" || fail "--list: $("$OFFER" --list)"
"$OFFER" --append teams-deploys > /dev/null
[ "$(count "$HOME/.claude/CLAUDE.md")" = "1" ] && [ "$(count2 "$HOME/.claude/CLAUDE.md")" = "1" ] && pass "v129 rule not duplicated, v130 rule added once" || fail "counts after targeted append"
grep -q "user edit line" "$HOME/.claude/CLAUDE.md" && pass "user content preserved" || fail "user content lost"

echo ""
echo "Test: declining is remembered per rule"
export HOME="$TMP/h7"; mkdir -p "$HOME/.claude"; printf 'x\n' > "$HOME/.claude/CLAUDE.md"
"$OFFER" --decline blockers > /dev/null
[ "$("$OFFER" --list)" = "teams-deploys" ] && pass "declined rule is not asked again, the other still is" || fail "--list after one decline"
[ -f "$HOME/.config/aidev/guidance-offered" ] && [ ! -f "$HOME/.config/aidev/guidance-offered-teams-deploys" ] && pass "separate state file per rule" || fail "state files not per rule"
"$OFFER" --decline > /dev/null
"$OFFER" --pending && fail "--pending after declining all" || pass "--pending: quiet after declining all"
[ "$(count2 "$HOME/.claude/CLAUDE.md")" = "0" ] && pass "decline leaves the file alone" || fail "decline changed file"

echo ""
echo "Test: fresh install already has both rules, nothing to offer (AC-5)"
export HOME="$TMP/h8"; mkdir -p "$HOME/.claude"; cp "$TEMPLATE" "$HOME/.claude/CLAUDE.md"
"$OFFER" --pending && fail "--pending on a fresh template copy" || pass "--pending: nothing to offer"
"$OFFER" --append > /dev/null
[ "$(count2 "$HOME/.claude/CLAUDE.md")" = "1" ] && [ "$(count "$HOME/.claude/CLAUDE.md")" = "1" ] && pass "--append on a fresh copy adds nothing" || fail "fresh copy duplicated a rule"

echo ""
echo "Test: a template without the v130 rules offers only what it carries"
export HOME="$TMP/h9"; mkdir -p "$HOME/.claude"; printf 'x\n' > "$HOME/.claude/CLAUDE.md"
awk -v h="$H2" '$0==h{skip=1;next} skip&&/^---/{skip=0;next} !skip' "$TEMPLATE" > "$TMP/template-v129-only.md"
[ "$(GUIDANCE_TEMPLATE="$TMP/template-v129-only.md" "$OFFER" --list)" = "blockers" ] && pass "only the rule the template carries is offered" || fail "template without v130 offered a missing rule"

echo ""
echo "Test: /aid-update asks once per waiting rule"
SK="$REPO_DIR/skills/aid-update.md"
grep -q "offer-global-guidance.sh --list" "$SK" && grep -q -- "--append <id>" "$SK" && grep -q -- "--decline <id>" "$SK" && pass "skill lists the rules and appends or declines per id" || fail "skill not updated for per-rule questions"
export HOME="$TMP/h3"

echo ""
echo "Passed: $PASS  Failed: $FAIL"
[ "$FAIL" -eq 0 ]
