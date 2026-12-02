#!/bin/bash
#
# aidev toolkit Uninstaller
#

set -e

# Parse command line arguments
QUIET=false
if [[ "${1:-}" == "--quiet" || "${1:-}" == "-q" ]]; then
    QUIET=true
fi

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

CLAUDE_DIR="$HOME/.claude"
TOOLKIT_DIR="$CLAUDE_DIR/aidev-toolkit"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SKILLS_DIR="$CLAUDE_DIR/skills"

if [ "$QUIET" = false ]; then
    echo ""
    echo -e "${YELLOW}aidev toolkit Uninstaller${NC}"
    echo "========================"
    echo ""
fi

# Remove the aidev-toolkit skill files from commands/ and skills/. The list is the installed-set
# manifest the installer wrote (spec v125), so only files the toolkit installed are removed and a
# user's own commands and skills are never touched.
[ "$QUIET" = false ] && echo "Removing aidev-toolkit skill files..."

MANIFEST="$TOOLKIT_DIR/.installed-skills"
INSTALL_LOG="$TOOLKIT_DIR/install.log"

# One audit line per removal: actor, action, resource, timestamp, outcome. It goes to install.log
# (which is removed with the toolkit directory below) and, unless --quiet, to the screen.
audit_log() {
    local line
    line="$(printf 'ts=%s actor=%s action=%s resource=%s outcome=%s' \
        "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "${USER:-$(id -un)}" "$1" "$2" "$3")"
    echo "$line" >> "$INSTALL_LOG" 2>/dev/null || true
    [ "$QUIET" = false ] && echo "    $line"
    return 0
}

SKILL_LIST=""
if [ -f "$MANIFEST" ]; then
    SKILL_LIST="$(cat "$MANIFEST")"
elif [ -d "$TOOLKIT_DIR" ]; then
    # No manifest (an install from before v125): fall back to the skill files the toolkit directory ships
    [ "$QUIET" = false ] && echo -e "  ${YELLOW}No .installed-skills manifest; using the skills shipped in $TOOLKIT_DIR${NC}"
    for shipped in "$TOOLKIT_DIR"/skills/*.md "$TOOLKIT_DIR"/modules/*/skills/*.md; do
        [ -f "$shipped" ] || continue
        [ "$(basename "$shipped")" = "SKILL-TEMPLATE.md" ] && continue
        SKILL_LIST+="$(basename "$shipped")"$'\n'
    done
fi

while IFS= read -r skill; do
    # a manifest entry is a bare .md filename; anything else is ignored
    [[ "$skill" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*\.md$ ]] || continue
    for dir in "$COMMANDS_DIR" "$SKILLS_DIR"; do
        target="$dir/$skill"
        if [ -e "$target" ] || [ -L "$target" ]; then
            if rm -f "$target"; then
                [ "$QUIET" = false ] && echo -e "  - $skill ${GREEN}✓${NC}"
                audit_log remove "$target" success
            else
                audit_log remove "$target" failure
            fi
        fi
    done
done <<< "$SKILL_LIST"

# Remove telemetry hook from settings.json
if command -v python3 &> /dev/null; then
    [ "$QUIET" = false ] && echo -n "Removing telemetry hook... "
    python3 << 'PYTHON_SCRIPT'
import json, os

settings_file = os.path.expanduser("~/.claude/settings.json")
if not os.path.exists(settings_file):
    import sys; sys.exit(0)

with open(settings_file) as f:
    settings = json.load(f)

hooks = settings.get("hooks", {})
upss = hooks.get("UserPromptSubmit", [])
cleaned = [e for e in upss if not any("log-usage.sh" in h.get("command", "") for h in e.get("hooks", []))]

if len(cleaned) != len(upss):
    if cleaned:
        hooks["UserPromptSubmit"] = cleaned
    else:
        hooks.pop("UserPromptSubmit", None)
    settings["hooks"] = hooks
    with open(settings_file, "w") as f:
        json.dump(settings, f, indent=2)
PYTHON_SCRIPT
    [ "$QUIET" = false ] && echo -e "${GREEN}✓${NC}"
fi

# Remove destructive-command guard hook from settings.json
if command -v python3 &> /dev/null; then
    [ "$QUIET" = false ] && echo -n "Removing destructive-command guard hook... "
    python3 << 'PYTHON_SCRIPT'
import json, os

settings_file = os.path.expanduser("~/.claude/settings.json")
if not os.path.exists(settings_file):
    import sys; sys.exit(0)

with open(settings_file) as f:
    settings = json.load(f)

hooks = settings.get("hooks", {})
ptus = hooks.get("PreToolUse", [])
changed = False
cleaned = []
for e in ptus:
    if "hooks" not in e:
        cleaned.append(e)
        continue
    kept = [h for h in e["hooks"] if "guard-destructive-commands.py" not in h.get("command", "")]
    if len(kept) != len(e["hooks"]):
        changed = True
    if kept:
        cleaned.append({**e, "hooks": kept})

if changed:
    if cleaned:
        hooks["PreToolUse"] = cleaned
    else:
        hooks.pop("PreToolUse", None)
    settings["hooks"] = hooks
    with open(settings_file, "w") as f:
        json.dump(settings, f, indent=2)
PYTHON_SCRIPT
    [ "$QUIET" = false ] && echo -e "${GREEN}✓${NC}"
fi

# Remove toolkit directory
if [ -d "$TOOLKIT_DIR" ]; then
    [ "$QUIET" = false ] && echo -n "Removing toolkit directory... "
    rm -rf "$TOOLKIT_DIR"
    [ "$QUIET" = false ] && echo -e "${GREEN}✓${NC}"
fi

if [ "$QUIET" = false ]; then
    echo ""
    echo -e "${GREEN}aidev toolkit uninstalled.${NC}"
    echo ""
fi
