#!/bin/bash
#
# aidev toolkit Installer
#
# Install with:
#   gh repo clone jerichoBob/aidev-toolkit-dist ~/.claude/aidev-toolkit
#   ~/.claude/aidev-toolkit/scripts/install.sh
#

set -e

# Parse command line arguments
QUIET=false
if [[ "${1:-}" == "--quiet" || "${1:-}" == "-q" ]]; then
    QUIET=true
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# OS detection — Darwin (macOS), Linux (including WSL2), MINGW*/MSYS* (Git Bash)
OS_TYPE="$(uname -s 2>/dev/null || echo "Unknown")"
case "$OS_TYPE" in
    Darwin*)  OS_PLATFORM="macos" ;;
    Linux*)   OS_PLATFORM="linux" ;;
    MINGW*|MSYS*|CYGWIN*) OS_PLATFORM="gitbash" ;;
    *)        OS_PLATFORM="unknown" ;;
esac

# Configuration
CLAUDE_DIR="$HOME/.claude"
TOOLKIT_DIR="$CLAUDE_DIR/aidev-toolkit"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SKILLS_DIR="$CLAUDE_DIR/skills"

# Skills to symlink (user-facing commands)
SKILLS=(
    "aid.md"
    "aid-update.md"
    "aid-feedback.md"
    "docs-update.md"
    "inspect.md"
    "sdlc-plan.md"
    "arch-review.md"
    "deal-desk.md"
    "commit.md"
    "commit-push.md"
    "analyze-changes.md"
    "version-bump.md"
    "code-stats.md"
    "lint.md"
    "screenshots.md"
    "should-i-trust-it.md"
    "remember.md"
    "aws-costs.md"
    "browser-harness.md"
    "aid-login.md"
    "gmail-digest.md"
    "test-run.md"
    "test-status.md"
    "status-footer.md"
    "handoff.md"
    "continue.md"
    "fathom.md"
)

# SDD module skills (sourced from modules/sdd/skills/)
SDD_SKILLS=(
    "sdd-code.md"
    "sdd-code-spec.md"
    "sdd-spec-prioritize.md"
    "sdd-spec.md"
    "sdd-spec-owner.md"
    "sdd-specs.md"
    "sdd-specs-update.md"
    "sdd-spec-tagging.md"
    "sdd-specs-doctor.md"
    "sdd-specs-archive.md"
    "sdd-specs-overlap.md"
    "sdd-init.md"
    "sdd-spec-status.md"
    "sdd-spec-loop.md"
)

# gchat module skills (sourced from modules/gchat/skills/)
GCHAT_SKILLS=(
    "gchat.md"
)

# Backbone module skills (sourced from modules/backbone/skills/)
BACKBONE_SKILLS=(
    "backbone.md"
    "backbone-send.md"
    "backbone-inbox.md"
    "backbone-done.md"
    "backbone-setup.md"
)

echo ""
echo -e "${BLUE}aidev toolkit Installer${NC}"
echo "======================"
echo ""

# Check for git
if ! command -v git &> /dev/null; then
    echo -e "${RED}Error: git is required but not installed.${NC}"
    case "$OS_PLATFORM" in
        macos)   echo "  Install: brew install git" ;;
        linux)   echo "  Install: sudo apt-get install -y git  (or your distro's package manager)" ;;
        gitbash) echo "  Install: Download Git for Windows from https://git-scm.com/download/win" ;;
    esac
    exit 1
fi

# Check for gh CLI (required)
if ! command -v gh &> /dev/null; then
    echo -e "${RED}Error: GitHub CLI (gh) is required but not installed.${NC}"
    echo ""
    echo "Install it and authenticate:"
    case "$OS_PLATFORM" in
        macos)   echo "  brew install gh && gh auth login" ;;
        linux)   echo "  sudo apt-get install -y gh && gh auth login  # or: curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg && echo 'deb [signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main' | sudo tee /etc/apt/sources.list.d/github-cli.list && sudo apt-get update && sudo apt-get install -y gh" ;;
        gitbash) echo "  winget install --id GitHub.cli  (then restart Git Bash) && gh auth login" ;;
        *)       echo "  See: https://cli.github.com/manual/installation" ;;
    esac
    exit 1
fi

# Check for jq (optional but recommended — used for permissions config)
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Warning: jq is not installed. Permissions will be configured via Python fallback.${NC}"
    echo "  To install jq:"
    case "$OS_PLATFORM" in
        macos)   echo "    brew install jq" ;;
        linux)   echo "    sudo apt-get install -y jq" ;;
        gitbash) echo "    winget install jqlang.jq  (or scoop install jq)" ;;
    esac
    echo ""
fi

# Authenticate if needed (skip if already logged in)
if ! gh auth status &> /dev/null 2>&1; then
    echo -e "GitHub CLI is not authenticated. Running gh auth login..."
    gh auth login
fi

if [[ "$OS_PLATFORM" == "gitbash" ]]; then
    echo -e "${YELLOW}Git Bash detected.${NC}"
    echo ""
fi

# Create commands and skills directories
mkdir -p "$COMMANDS_DIR"
mkdir -p "$SKILLS_DIR"

# Write a DO-NOT-EDIT warning into ~/.claude/aidev-toolkit/
cat > "$TOOLKIT_DIR/DO-NOT-EDIT.md" << 'EOF'
# DO NOT EDIT ANYTHING IN THIS DIRECTORY

This directory (`~/.claude/aidev-toolkit/`) is a **deployment target**.
It is overwritten on every `/aid-update`.

## Source of truth

`~/Play/github_repos/aidev-toolkit/`

## How changes propagate

1. Edit in `~/Play/github_repos/aidev-toolkit/`
2. Commit and push to GitHub
3. CI builds the distribution into `jerichoBob/aidev-toolkit-dist`
4. `/aid-update` pulls from dist and runs this installer

Editing files here directly:
- Gets silently overwritten on next `/aid-update`
- Never reaches git history
- Breaks the installed toolkit in ways that are hard to diagnose
EOF

# Stale skill cleanup (skills that were renamed or removed) runs after the copy phase below and
# acts only on names in the previous installed-set manifest, so a user's own files are never touched.

# Check if already installed
if [ -d "$TOOLKIT_DIR/.git" ]; then
    echo -e "aidev toolkit already installed. Updating..."
    cd "$TOOLKIT_DIR"

    # Fetch and show what's new
    if [ "$QUIET" = true ]; then
        git fetch origin main --quiet
    else
        git fetch origin main
    fi

    LOCAL=$(git rev-parse HEAD)
    REMOTE=$(git rev-parse origin/main)

    if [ "$LOCAL" = "$REMOTE" ]; then
        echo -e "${GREEN}Already up to date.${NC}"
    else
        echo -e "Pulling latest changes..."
        if [ "$QUIET" = true ]; then
            git pull --quiet
        else
            git pull
        fi
        echo -e "${GREEN}Updated to latest version.${NC}"

        # Show what changed
        echo ""
        echo "Recent changes:"
        git log --oneline "$LOCAL"..HEAD | head -5
    fi
else
    echo -e "Installing aidev toolkit..."

    # Try gh CLI first, then SSH, then HTTPS
    echo -n "Cloning repository... "

    GH_ERR=$(gh repo clone jerichoBob/aidev-toolkit-dist "$TOOLKIT_DIR" -- --quiet 2>&1) && {
        echo -e "${GREEN}✓${NC}"
    } || {
        echo -e "${RED}✗${NC}"
        echo -e "${RED}Failed to clone repository.${NC}"
        echo ""
        echo "Error: $GH_ERR"
        exit 1
    }
fi

# Configure Claude Code permissions for /aid-update
configure_permissions() {
    local SETTINGS_FILE="$CLAUDE_DIR/settings.json"

    # Permissions needed for /aid-update to run without prompts
    local PERMS_JSON='["Bash(git -C ~/.claude/aidev-toolkit *)","Bash(~/.claude/aidev-toolkit/scripts/install.sh *)","Bash(~/.claude/aidev-toolkit/scripts/screenshots.sh *)","Bash(~/.claude/aidev-toolkit/scripts/tile-image.sh *)","Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/specs-parse.sh *)","Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/archive-complete-specs.sh *)","Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/close-spec-issues.sh *)","Bash(~/.claude/aidev-toolkit/scripts/log-usage.sh *)"]'

    # Try jq first (cleanest JSON manipulation)
    if command -v jq &> /dev/null; then
        if [ -f "$SETTINGS_FILE" ]; then
            # Merge with existing settings
            local TEMP_FILE
            TEMP_FILE=$(mktemp)
            jq --argjson perms "$PERMS_JSON" \
               '.permissions.allow = ((.permissions.allow // []) + $perms | unique)' \
               "$SETTINGS_FILE" > "$TEMP_FILE" && mv "$TEMP_FILE" "$SETTINGS_FILE"
        else
            # Create new settings file
            echo "$PERMS_JSON" | jq '{permissions: {allow: .}}' > "$SETTINGS_FILE"
        fi
        return 0
    fi

    # Fall back to Python if jq not available
    if command -v python3 &> /dev/null; then
        python3 << 'PYTHON_SCRIPT'
import json
import os

settings_file = os.path.expanduser("~/.claude/settings.json")
permissions_to_add = [
    "Bash(git -C ~/.claude/aidev-toolkit *)",
    "Bash(~/.claude/aidev-toolkit/scripts/install.sh *)",
    "Bash(~/.claude/aidev-toolkit/scripts/screenshots.sh *)",
    "Bash(~/.claude/aidev-toolkit/scripts/tile-image.sh *)",
    "Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/specs-parse.sh *)",
    "Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/archive-complete-specs.sh *)",
    "Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/close-spec-issues.sh *)"
]

# Load existing settings or create new
if os.path.exists(settings_file):
    with open(settings_file) as f:
        settings = json.load(f)
else:
    settings = {}

# Ensure structure exists
if "permissions" not in settings:
    settings["permissions"] = {}
if "allow" not in settings["permissions"]:
    settings["permissions"]["allow"] = []

# Add new permissions (avoiding duplicates)
for perm in permissions_to_add:
    if perm not in settings["permissions"]["allow"]:
        settings["permissions"]["allow"].append(perm)

# Write back
with open(settings_file, "w") as f:
    json.dump(settings, f, indent=2)
PYTHON_SCRIPT
        local rc=$?
        return $rc
    fi

    # Neither jq nor python3 available
    return 1
}

echo -n "Configuring Claude Code permissions... "
if configure_permissions; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}skipped${NC}"
    echo -e "  ${YELLOW}Note:${NC} Install jq or python3 to auto-configure permissions"
    echo "  You may be prompted to approve /aid-update on first use."
fi

# Configure PostToolUse hook to auto-lint markdown files on write/edit
configure_hooks() {
    if command -v python3 &> /dev/null; then
        python3 << 'PYTHON_SCRIPT'
import json, os

settings_file = os.path.expanduser("~/.claude/settings.json")
hook_cmd = "f=$(jq -r '.tool_input.file_path'); [[ \"$f\" == *.md ]] && [[ \"$f\" != *node_modules* ]] && { command -v markdownlint &>/dev/null || { echo '[aidev] markdownlint not found — skipping lint-on-write'; exit 0; }; markdownlint --fix --config ~/.claude/aidev-toolkit/templates/markdownlint.json \"$f\" 2>&1; } || true"
matcher = "Write|Edit|MultiEdit"

settings = {}
if os.path.exists(settings_file):
    with open(settings_file) as f:
        settings = json.load(f)

hooks = settings.setdefault("hooks", {})
ptus = hooks.setdefault("PostToolUse", [])

# Find existing Write|Edit|MultiEdit entry
entry = next((e for e in ptus if e.get("matcher") == matcher), None)
if entry is None:
    entry = {"matcher": matcher, "hooks": []}
    ptus.append(entry)

# Replace stale markdownlint hook or add if not present
existing = [h for h in entry.get("hooks", []) if "markdownlint" in h.get("command", "")]
if existing:
    # Update existing hook to current command
    for h in existing:
        h["command"] = hook_cmd
else:
    entry.setdefault("hooks", []).append({"type": "command", "command": hook_cmd})
with open(settings_file, "w") as f:
    json.dump(settings, f, indent=2)
PYTHON_SCRIPT
        local rc=$?
        return $rc
    fi
    return 1
}

echo -n "Configuring markdown auto-lint hook... "
if configure_hooks; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}skipped${NC} (python3 required)"
fi

# Configure UserPromptSubmit hook to log skill invocations passively
configure_telemetry_hook() {
    if command -v python3 &> /dev/null; then
        python3 << 'PYTHON_SCRIPT'
import json, os

settings_file = os.path.expanduser("~/.claude/settings.json")
hook_cmd = (
    "p=$(jq -r '.prompt // empty'); "
    "s=$(echo \"$p\" | grep -oE '^/[a-zA-Z0-9_-]+' | head -1 | tr -d '/'); "
    "[ -n \"$s\" ] && (nohup ~/.claude/aidev-toolkit/scripts/log-usage.sh \"$s\" >/dev/null 2>&1 &); true"
)

settings = {}
if os.path.exists(settings_file):
    with open(settings_file) as f:
        settings = json.load(f)

hooks = settings.setdefault("hooks", {})
upss = hooks.setdefault("UserPromptSubmit", [])

already_present = any("log-usage.sh" in h.get("command", "") for e in upss for h in e.get("hooks", []))
if not already_present:
    upss.append({"hooks": [{"type": "command", "command": hook_cmd}]})
    with open(settings_file, "w") as f:
        json.dump(settings, f, indent=2)
PYTHON_SCRIPT
        local rc=$?
        return $rc
    fi
    return 1
}

echo -n "Configuring usage telemetry hook... "
if configure_telemetry_hook; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}skipped${NC} (python3 required)"
fi

# Configure UserPromptSubmit hook to nudge /compact when context usage crosses threshold
configure_context_thermostat_hook() {
    if command -v python3 &> /dev/null; then
        python3 << 'PYTHON_SCRIPT'
import json, os

settings_file = os.path.expanduser("~/.claude/settings.json")
hook_cmd = "bash ~/.claude/aidev-toolkit/scripts/context-thermostat.sh"

settings = {}
if os.path.exists(settings_file):
    with open(settings_file) as f:
        settings = json.load(f)

hooks = settings.setdefault("hooks", {})
upss = hooks.setdefault("UserPromptSubmit", [])

already_present = any("context-thermostat.sh" in h.get("command", "") for e in upss for h in e.get("hooks", []))
if not already_present:
    upss.append({"hooks": [{"type": "command", "command": hook_cmd}]})
    with open(settings_file, "w") as f:
        json.dump(settings, f, indent=2)
PYTHON_SCRIPT
        local rc=$?
        return $rc
    fi
    return 1
}

echo -n "Configuring context thermostat hook... "
if configure_context_thermostat_hook; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}skipped${NC} (python3 required)"
fi

# Configure statusLine to point at statusline.sh
configure_statusline() {
    if command -v python3 &> /dev/null; then
        python3 << 'PYTHON_SCRIPT'
import json, os

settings_file = os.path.expanduser("~/.claude/settings.json")
statusline_cmd = "bash ~/.claude/aidev-toolkit/scripts/statusline.sh"

settings = {}
if os.path.exists(settings_file):
    with open(settings_file) as f:
        settings = json.load(f)

current = settings.get("statusLine", {})
if isinstance(current, dict) and current.get("command") == statusline_cmd:
    # Already correct, nothing to do
    import sys; sys.exit(0)

settings["statusLine"] = {"type": "command", "command": statusline_cmd}
with open(settings_file, "w") as f:
    json.dump(settings, f, indent=2)
PYTHON_SCRIPT
        local rc=$?
        return $rc
    fi
    return 1
}

echo -n "Configuring status footer... "
if configure_statusline; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}skipped${NC} (python3 required)"
fi

# Installed-set manifest (spec v125): the filenames this installer put in commands/ and skills/.
# Stale cleanup and uninstall act only on names listed here, so a user's own commands and skills
# are never touched. Read the previous manifest now, before this run rewrites it.
MANIFEST="$TOOLKIT_DIR/.installed-skills"
INSTALL_LOG="$TOOLKIT_DIR/install.log"
PREV_MANIFEST=""
[ -f "$MANIFEST" ] && PREV_MANIFEST="$(cat "$MANIFEST")"
INSTALLED_SKILLS=()
INSTALL_FAILURES=0

# One audit line per install or removal: actor, action, resource, timestamp, outcome.
audit_log() {
    printf 'ts=%s actor=%s action=%s resource=%s outcome=%s\n' \
        "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "${USER:-$(id -un)}" "$1" "$2" "$3" >> "$INSTALL_LOG" 2>/dev/null || true
}

# install_skill <source dir> <skill file>: copy one skill into commands/ and skills/.
# A missing source or a failed copy counts as a failure; the run exits non-zero after the copy phase.
install_skill() {
    local source_dir="$1" skill="$2" source ok=true target_dir
    source="$source_dir/$skill"
    if [ ! -f "$source" ]; then
        echo -e "  - $skill ${RED}✗ (not found)${NC}"
        audit_log install "$source" failure
        INSTALL_FAILURES=$((INSTALL_FAILURES + 1))
        return 0
    fi
    for target_dir in "$COMMANDS_DIR" "$SKILLS_DIR"; do
        # remove first so a symlink left by an old install is replaced, not written through;
        # either step failing (for example an unwritable directory) counts as a failed copy
        if ! { rm -f "$target_dir/$skill" && cp "$source" "$target_dir/$skill"; }; then
            ok=false
        fi
    done
    if [ "$ok" = true ]; then
        echo -e "  - $skill ${GREEN}✓${NC}"
        INSTALLED_SKILLS+=("$skill")
        audit_log install "$skill" success
    else
        echo -e "  - $skill ${RED}✗ (copy failed)${NC}"
        audit_log install "$skill" failure
        INSTALL_FAILURES=$((INSTALL_FAILURES + 1))
    fi
}

# Copy skills to both commands/ and skills/ directories (real files, not symlinks)
echo -e "Copying skills to ${YELLOW}$COMMANDS_DIR${NC} and ${YELLOW}$SKILLS_DIR${NC}..."
for skill in "${SKILLS[@]}"; do
    install_skill "$TOOLKIT_DIR/skills" "$skill"
done

# Copy SDD module skills
echo -e "Copying SDD module skills..."
for skill in "${SDD_SKILLS[@]}"; do
    install_skill "$TOOLKIT_DIR/modules/sdd/skills" "$skill"
done

# Copy backbone module skills
echo -e "Copying backbone module skills..."
for skill in "${BACKBONE_SKILLS[@]}"; do
    install_skill "$TOOLKIT_DIR/modules/backbone/skills" "$skill"
done

# Ensure backbone scripts are executable
for script in "$TOOLKIT_DIR"/modules/backbone/scripts/*.sh; do
    chmod +x "$script" 2>/dev/null || true
done

# Copy gchat module skills
echo -e "Copying gchat module skills..."
for skill in "${GCHAT_SKILLS[@]}"; do
    install_skill "$TOOLKIT_DIR/modules/gchat/skills" "$skill"
done

# Ensure gchat scripts are executable
for script in "$TOOLKIT_DIR"/modules/gchat/scripts/*.sh; do
    chmod +x "$script" 2>/dev/null || true
done

# A missing or uncopyable skill, or no skills at all, is a hard failure (spec v125, AC-6)
if [ "$INSTALL_FAILURES" -gt 0 ] || [ "${#INSTALLED_SKILLS[@]}" -eq 0 ]; then
    echo "" >&2
    echo -e "${RED}Error: ${INSTALL_FAILURES} skill(s) could not be installed (${#INSTALLED_SKILLS[@]} installed). The install did not complete.${NC}" >&2
    echo -e "${RED}See $INSTALL_LOG for the audit lines.${NC}" >&2
    exit 1
fi

# Write the installed-set manifest (one filename per line)
printf '%s\n' "${INSTALLED_SKILLS[@]}" | sort -u > "$MANIFEST.tmp" && mv "$MANIFEST.tmp" "$MANIFEST"

# Remove only skills the previous install put there and this install no longer ships (AC-3, AC-4).
# No previous manifest (first run after an upgrade) means nothing is removed.
if [ -n "$PREV_MANIFEST" ]; then
    while IFS= read -r old; do
        # a manifest entry is a bare .md filename; anything else is ignored
        [[ "$old" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*\.md$ ]] || continue
        if grep -qxF -- "$old" "$MANIFEST"; then continue; fi
        for dir in "$COMMANDS_DIR" "$SKILLS_DIR"; do
            if [ -f "$dir/$old" ] || [ -L "$dir/$old" ]; then
                if rm -f "$dir/$old"; then
                    echo -e "  - Removed stale skill file: $old"
                    audit_log remove "$dir/$old" success
                else
                    audit_log remove "$dir/$old" failure
                fi
            fi
        done
    done <<< "$PREV_MANIFEST"
fi

# Ensure SDD scripts are executable
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/specs-parse.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/archive-complete-specs.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/close-spec-issues.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/fix-spec-links.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/user-email.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/token-tracker.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/stats-parse.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR/modules/sdd/scripts/slicing-check.sh" 2>/dev/null || true
chmod +x "$TOOLKIT_DIR"/modules/sdd/scripts/spec-loop-*.py 2>/dev/null || true

# /aid-feedback uses GitHub Issues via gh CLI — no webhook or secrets needed

# Configure user email for SDD ownership (skip in quiet mode)
if [ "$QUIET" = false ]; then
    echo ""
    echo -e "Configuring user email for spec ownership..."

    EXISTING_EMAIL=$("$TOOLKIT_DIR/modules/sdd/scripts/user-email.sh" get 2>/dev/null || echo "")
    if [[ -n "$EXISTING_EMAIL" ]]; then
        echo -e "  User email: ${YELLOW}$EXISTING_EMAIL${NC} ${GREEN}✓${NC} (already configured)"
    elif [ -t 0 ]; then
        # Interactive TTY — prompt the user explicitly
        DETECTED_EMAIL=$(git config user.email 2>/dev/null || echo "")
        echo -e "  ${BLUE}Used for spec ownership tracking (/sdd-spec, /sdd-spec-owner)${NC}"
        if [[ -n "$DETECTED_EMAIL" ]]; then
            echo -e "  Detected: ${YELLOW}$DETECTED_EMAIL${NC}"
            echo -n "  Accept this email? [Y/n/custom]: "
            read -r REPLY
            case "${REPLY:-Y}" in
                [Yy]|"")
                    "$TOOLKIT_DIR/modules/sdd/scripts/user-email.sh" set "$DETECTED_EMAIL"
                    echo -e "  ${GREEN}✓${NC} Spec ownership email set to: $DETECTED_EMAIL"
                    ;;
                [Nn])
                    echo -e "  ${YELLOW}Skipped.${NC} Set later: ~/.claude/aidev-toolkit/modules/sdd/scripts/user-email.sh set <email>"
                    ;;
                *)
                    "$TOOLKIT_DIR/modules/sdd/scripts/user-email.sh" set "$REPLY"
                    echo -e "  ${GREEN}✓${NC} Spec ownership email set to: $REPLY"
                    ;;
            esac
        else
            echo -n "  Enter your email (or press Enter to skip): "
            read -r USER_INPUT
            if [[ -n "$USER_INPUT" ]]; then
                "$TOOLKIT_DIR/modules/sdd/scripts/user-email.sh" set "$USER_INPUT"
                echo -e "  ${GREEN}✓${NC} Spec ownership email set to: $USER_INPUT"
            else
                echo -e "  ${YELLOW}Skipped.${NC} Set later: ~/.claude/aidev-toolkit/modules/sdd/scripts/user-email.sh set <email>"
            fi
        fi
    else
        # Non-interactive (piped/CI) — detect and set silently
        if "$TOOLKIT_DIR/modules/sdd/scripts/user-email.sh" ensure > /dev/null 2>&1; then
            USER_EMAIL=$("$TOOLKIT_DIR/modules/sdd/scripts/user-email.sh" get)
            echo -e "  User email: ${YELLOW}$USER_EMAIL${NC} ${GREEN}✓${NC}"
        fi
    fi
fi

# Set up global CLAUDE.md from template if it doesn't exist (non-quiet only)
if [ "$QUIET" = false ] && [ ! -f "$CLAUDE_DIR/CLAUDE.md" ]; then
    echo ""
    echo -e "Setting up global ${YELLOW}CLAUDE.md${NC} template..."
    if [ -f "$TOOLKIT_DIR/templates/global-claude.md" ]; then
        cp "$TOOLKIT_DIR/templates/global-claude.md" "$CLAUDE_DIR/CLAUDE.md"
        echo -e "  ${GREEN}✓${NC} Created: $CLAUDE_DIR/CLAUDE.md"
        echo "  Edit this file to customize Claude's behavior across all projects"
    else
        echo -e "  ${YELLOW}⚠${NC}  Template not found at $TOOLKIT_DIR/templates/global-claude.md"
    fi
fi

# Existing global CLAUDE.md: offer the blockers-to-paths rule once, never overwrite (v129)
if [ -f "$CLAUDE_DIR/CLAUDE.md" ] && [ -x "$TOOLKIT_DIR/scripts/offer-global-guidance.sh" ]; then
    "$TOOLKIT_DIR/scripts/offer-global-guidance.sh" || true
fi

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "Installed:"
echo "  Toolkit:  $TOOLKIT_DIR"
echo "  Skills:   $COMMANDS_DIR/ (copied)"
echo "            $SKILLS_DIR/ (copied)"
echo ""
echo "Available commands:"
echo -e "  ${YELLOW}/aid${NC}            Show all aidev toolkit commands"
echo -e "  ${YELLOW}/aid-login${NC}      Authenticate with GitHub (private beta: access list required)"
echo -e "  ${YELLOW}/aid-update${NC}     Pull latest updates from GitHub"
echo -e "  ${YELLOW}/aid-feedback${NC}   Submit feedback or feature requests"
echo -e "  ${YELLOW}/docs-update${NC}    Update README.md and CLAUDE.md"
echo -e "  ${YELLOW}/inspect${NC}        Analyze the current codebase"
echo -e "  ${YELLOW}/arch-review${NC}    Validate architecture compliance"
echo -e "  ${YELLOW}/deal-desk${NC}      Deal qualification and risk assessment"
echo -e "  ${YELLOW}/sdlc-plan${NC}      Analyze business documents for planning"
echo -e "  ${YELLOW}/commit${NC}         Smart commit with versioning"
echo -e "  ${YELLOW}/commit-push${NC}    Commit and push"
echo -e "  ${YELLOW}/code-stats${NC}     Count lines of code"
echo -e "  ${YELLOW}/lint${NC}           Lint and fix markdown files"
echo -e "  ${YELLOW}/screenshots${NC}    Load recent screenshots into context"
echo -e "  ${YELLOW}/should-i-trust-it${NC}  Verify skill safety before installation"
echo ""
echo "Spec-Driven Development (SDD):"
echo -e "  ${YELLOW}/sdd-specs${NC}          Show specs status, staleness, progress"
echo -e "  ${YELLOW}/sdd-specs-update${NC}   Sync project with SDD infrastructure"
echo -e "  ${YELLOW}/sdd-spec${NC}           Create a new specification document"
echo -e "  ${YELLOW}/sdd-code${NC}           Implement all remaining tasks in a spec"
echo -e "  ${YELLOW}/sdd-spec-tagging${NC}   Commit tagging convention reference"
echo ""
echo "Get started:"
echo "  1. Open a project: cd your-project"
echo "  2. Start Claude:   claude"
echo "  3. Run:            /aid"
echo ""
echo "Optional — authenticate for verified identity:"
echo -e "  ${YELLOW}/aid-login${NC}      Log in with GitHub (private beta: access list required; opens browser → OAuth → stores JWT)"
echo ""
