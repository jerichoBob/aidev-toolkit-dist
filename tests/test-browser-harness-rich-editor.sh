#!/bin/bash
#
# Static assertions for spec v132: /browser-harness carries the "Rich editors that ignore
# insertText" note (symptom, triple-click, pbcopy, Meta+V paste, gotchas, PowerPoint Online as the
# confirmed example) and a pointer from Step 5. Sits next to test-browser-harness-tab-reuse.sh.
#
# Not asserted here: the staged upstream domain note (v132 AC-5) -- that task is parked by the
# spec loop, so there is no file to check yet. Add the assertion when it exists.
#

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILL="$REPO_DIR/skills/browser-harness.md"
PASS=0
FAIL=0

pass() { echo "  ✓ $1"; ((PASS++)) || true; }
fail() { echo "  ✗ $1"; ((FAIL++)) || true; }
has() { case "$1" in *"$2"*) return 0;; *) return 1;; esac; }
check() { if has "$2" "$3"; then pass "$1"; else fail "$1 (missing: $3)"; fi; }
check_not() { if has "$2" "$3"; then fail "$1 (unexpected: $3)"; else pass "$1"; fi; }

[ -f "$SKILL" ] || { echo "  ✗ skills/browser-harness.md not found"; exit 1; }
ALL="$(cat "$SKILL")"
# the subsection only: from its heading to the next "## " heading
NOTE="$(awk '/^### Rich editors that ignore/{f=1;print;next} f&&/^## /{exit} f{print}' "$SKILL")"

echo ""
echo "Test: the subsection exists and names the symptom (AC-1)"
[ -n "$NOTE" ] && pass "subsection 'Rich editors that ignore insertText' present" || fail "subsection missing"
check "names insertText" "$NOTE" "insertText"
check "symptom: no error" "$NOTE" "no error"
check "symptom: no text appears" "$NOTE" "no text appears"
check "fix: paste command" "$NOTE" 'commands=["paste"]'
check "fix: rawKeyDown" "$NOTE" "rawKeyDown"
check "fix: Meta+V key fields" "$NOTE" 'code="KeyV"'
check "fix: virtual key code and Meta modifier" "$NOTE" "windowsVirtualKeyCode=86, modifiers=4"
check "fix: matching keyUp" "$NOTE" "keyUp"

echo ""
echo "Test: the triple-click detail (AC-2)"
check "clickCount sequence 1, 2, 3 in sequence" "$NOTE" "\`clickCount\` 1, then 2, then 3, sent in sequence"
check "click_at_xy clicks=3 is not enough" "$NOTE" "click_at_xy(x, y, clicks=3)"
check "says why (one event, caret only)" "$NOTE" "only places a caret"

echo ""
echo "Test: the clipboard step is macOS-specific with a pointer elsewhere (AC-6)"
check "pbcopy" "$NOTE" "pbcopy"
check "macOS named" "$NOTE" "On macOS"
check "other platforms" "$NOTE" "platform's clipboard tool"

echo ""
echo "Test: the gotchas (AC-3)"
check "re-screenshot after the first click" "$NOTE" "capture_screenshot(path)"
check "reflow reason" "$NOTE" "reflows it"
check "edit bottom-up" "$NOTE" "Edit bottom-up"
check "page_info" "$NOTE" "page_info()"
check "devicePixelRatio" "$NOTE" "devicePixelRatio"
check "clipboard overwrite disclosed" "$NOTE" "overwrites the user's clipboard"

echo ""
echo "Test: PowerPoint Online is the confirmed example, with the date (AC-4)"
check "PowerPoint Online" "$NOTE" "PowerPoint Online"
check "confirmation date" "$NOTE" "2026-11-06"
check "sharepoint.com" "$NOTE" "sharepoint.com"
check "officeapps.live.com" "$NOTE" "officeapps.live.com"
check "editor iframe" "$NOTE" "usc-powerpoint.officeapps.live.com"
check "focus element" "$NOTE" "#WACViewPanel_EditingElement"

echo ""
echo "Test: Step 5 points to the note, and the existing steps are unchanged (AC-7)"
STEP5="$(awk '/^### Step 5/{f=1;print;next} f&&/^### /{exit} f{print}' "$SKILL")"
check "Step 5 pointer" "$STEP5" "Rich editors that ignore"
check "Step 5 still checks domain-skills" "$STEP5" "domain-skills"
STEP7="$(awk '/^### Step 7/{f=1;print;next} f&&/^##/{exit} f{print}' "$SKILL")"
check "Step 7 contribution path unchanged" "$STEP7" "Then open a PR to \`browser-use/browser-harness\`."
check "Step 7 still writes domain-skills/<site>/README.md" "$STEP7" "domain-skills/<site>/README.md"
check "tab reuse intact: find_matching_tabs" "$ALL" "def find_matching_tabs"
check "tab reuse intact: never close a foreign tab" "$ALL" "never close a tab the harness did not create"

echo ""
echo "Test: the note names only helpers that exist (no nonexistent goto/screenshot helpers)"
if printf '%s\n' "$NOTE" | grep -nE '(^|[^_a-z])goto\(|[^_a-z]screenshot\(' >/dev/null; then
  fail "note references goto( or screenshot( (nonexistent helpers)"
else
  pass "no nonexistent helper names"
fi
check_not "no placeholder text" "$NOTE" "TODO"

echo ""
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
