#!/bin/bash
# offer-global-guidance.sh — offer the toolkit's global guidance rules to an existing ~/.claude/CLAUDE.md.
#
# Rules offered (each is checked, asked and appended on its own; spec v129 added the first, v130 the second):
#   blockers       one bullet in "Uncertainty & Tradeoffs": follow every list of blockers with paths (v129)
#   teams-deploys  the "Working With Teams and Deploys" section: voice, established tool, manual migrations (v130)
#
# Never overwrites the file. A rule is only appended, and only when the user says yes (interactive prompt, once per
# rule) or passes --append. Asking is recorded per rule, so someone who already answered an earlier rule is asked only
# about the new one, and repeated installs stay quiet. Idempotent: a rule already in the file is never added again.
#
# Usage: offer-global-guidance.sh [mode [rule-id]]
#   (no mode)         offer each waiting rule once on a terminal; print a one-line hint per rule when there is no
#                     terminal (not recorded as asked)
#   --append [id]     append the rule(s) without asking (the user's explicit request); no id = every rule missing
#   --pending         exit 0 if an offer is waiting (file exists, a rule is missing and not yet asked), else exit 1
#   --list            print the ids of the rules waiting for an answer, one per line (for /aid-update)
#   --decline [id]    record that the user was asked and said no (never asks again); no id = every waiting rule
#
# State and audit log live in ~/.config/aidev/, never under ~/.claude.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE="${GUIDANCE_TEMPLATE:-$SCRIPT_DIR/../templates/global-claude.md}"
CLAUDE_MD="$HOME/.claude/CLAUDE.md"
STATE_DIR="$HOME/.config/aidev"
AUDIT_FILE="$STATE_DIR/guidance-audit.log"

# id|marker (a phrase that is in the template and, once appended, in the user's file)|heading in the appended block|kind|asked file
RULES=(
    "blockers|follow every list of blockers|Blockers and Paths (from aidev-toolkit)|line|guidance-offered"
    "teams-deploys|in the user's own voice|Working With Teams and Deploys (from aidev-toolkit)|section:## Working With Teams and Deploys|guidance-offered-teams-deploys"
)

field() { echo "$1" | cut -d'|' -f"$2"; }

audit() { # action outcome [rule]
    mkdir -p "$STATE_DIR"
    printf '%s actor=%s action=%s resource=%s rule=%s outcome=%s\n' \
        "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "${USER:-unknown}" "$1" "$CLAUDE_MD" "${3:-all}" "$2" >> "$AUDIT_FILE"
}

# rule_text <rule>: the text to append, taken from the template ("line" = the one marker line, "section:H" = the
# lines under heading H up to the next heading or rule). Empty when the template does not carry the rule.
rule_text() {
    local kind marker
    kind="$(field "$1" 4)"; marker="$(field "$1" 2)"
    case "$kind" in
        line) grep -F "$marker" "$TEMPLATE" 2>/dev/null | head -1 ;;
        section:*)
            awk -v h="${kind#section:}" '$0==h{f=1;next} f&&/^(## |---)/{exit} f&&!s&&$0==""{next} f{s=1;print}' "$TEMPLATE" 2>/dev/null
            ;;
    esac
}

# Fresh installs get the whole template from install.sh; nothing to offer without a file.
# Nothing to offer exits 1 for --pending (so callers do not ask) and 0 for every other mode.
MODE="${1:-}"; WANT="${2:-}"
NOTHING=0; [ "$MODE" = "--pending" ] && NOTHING=1
[ -f "$CLAUDE_MD" ] || exit $NOTHING

# missing_rules [unasked-only]: ids of rules the template carries, the user's file lacks (and, optionally, that
# the user has not been asked about yet).
missing_rules() {
    local r id marker asked
    for r in "${RULES[@]}"; do
        id="$(field "$r" 1)"; marker="$(field "$r" 2)"; asked="$STATE_DIR/$(field "$r" 5)"
        [ -n "$WANT" ] && [ "$WANT" != "$id" ] && continue
        [ -n "$(rule_text "$r")" ] || continue
        grep -qF "$marker" "$CLAUDE_MD" && continue
        if [ "${1:-}" = "unasked" ] && [ -f "$asked" ]; then continue; fi
        echo "$id"
    done
}

rule_by_id() { local r; for r in "${RULES[@]}"; do [ "$(field "$r" 1)" = "$1" ] && { echo "$r"; return; }; done; }

append_rule() { # id
    local r text heading
    r="$(rule_by_id "$1")"; text="$(rule_text "$r")"; heading="$(field "$r" 3)"
    {
        printf '\n## %s\n\n%s\n' "$heading" "$text"
    } >> "$CLAUDE_MD" && audit append ok "$1" || { audit append failed "$1"; return 1; }
    echo "  Appended the $1 rule to $CLAUDE_MD"
}

mark_asked() { mkdir -p "$STATE_DIR"; date -u +%Y-%m-%dT%H:%M:%SZ > "$STATE_DIR/$(field "$(rule_by_id "$1")" 5)"; }

case "$MODE" in
    --pending)
        [ -n "$(missing_rules unasked)" ]
        exit $?
        ;;
    --list)
        missing_rules unasked
        exit 0
        ;;
    --decline)
        for id in $(missing_rules unasked); do mark_asked "$id"; audit offer declined "$id"; done
        exit 0
        ;;
    --append)
        rc=0
        for id in $(missing_rules); do append_rule "$id" || rc=1; done
        exit $rc
        ;;
esac

# Offer mode: one question per waiting rule.
for id in $(missing_rules unasked); do
    r="$(rule_by_id "$id")"
    if [ ! -t 0 ]; then
        echo "  New aidev guidance available for $CLAUDE_MD ($id rule)."
        echo "  Add it with: $SCRIPT_DIR/offer-global-guidance.sh --append $id"
        continue
    fi
    echo ""
    echo "aidev toolkit has a new guidance rule for $CLAUDE_MD ($id):"
    rule_text "$r" | sed 's/^/  /'
    printf "Append it to your file? Your existing content is kept. [y/N] "
    read -r ANSWER
    mark_asked "$id"
    case "$ANSWER" in
        y|Y|yes|YES) append_rule "$id" ;;
        *) audit offer declined "$id"; echo "  Skipped. Add later with: $SCRIPT_DIR/offer-global-guidance.sh --append $id" ;;
    esac
done
exit 0
