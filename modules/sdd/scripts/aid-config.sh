#!/usr/bin/env bash
# aid-config.sh — read simple key: value pairs from .aid/config.yaml
# No YAML library dependency — this file is intentionally a flat key: value list.
# Usage: aid-config.sh get <key>
#        aid-config.sh set <key> <value>
#        aid-config.sh spec-guard-enabled
#        aid-config.sh work-order-path

set -euo pipefail

CONFIG_FILE=".aid/config.yaml"
CONFIG_EXAMPLE=".aid/config.yaml.example"
DEFAULT_WORK_ORDER_FILE="specs/work-order.md"

# One audit line per write attempt (actor, action, resource, key, timestamp, outcome).
# Goes to stderr so stdout keeps its "key: value" contract.
audit() {
  printf 'aid-config ts=%s actor=%s action=set resource=%s key=%s outcome=%s\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "${USER:-$(id -un)}" "$CONFIG_FILE" "$1" "$2" >&2
}

# A work-order path must be a relative path that stays inside the project.
valid_work_order_path() {
  local v="$1"
  [[ -n "$v" && "$v" != /* && "$v" != *$'\n'* ]] || return 1
  [[ "$v" == ".." || "$v" == ../* || "$v" == */../* || "$v" == */.. ]] && return 1
  return 0
}

# Return the raw value for a top-level "key: value" line, or empty string
# if the file/key is missing or unreadable. Never errors — callers rely on
# the empty-string default to mean "off"/"unset".
get_value() {
  local key="$1"
  [[ -f "$CONFIG_FILE" ]] || { echo ""; return 0; }

  local line
  line=$(grep -E "^${key}:" "$CONFIG_FILE" 2>/dev/null | head -1) || true
  [[ -z "$line" ]] && { echo ""; return 0; }

  local value="${line#*:}"
  value="${value%%#*}"
  value="$(echo "$value" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e "s/^\"\\(.*\\)\"\$/\\1/" -e "s/^'\\(.*\\)'\$/\\1/")"
  echo "$value"
}

# Write "key: value" into .aid/config.yaml, creating the file (from the
# .example template if available) if it doesn't exist yet, and replacing
# an existing "key:" line in place rather than appending a duplicate.
set_value() {
  local key="$1"
  local value="$2"

  mkdir -p .aid

  if [[ ! -f "$CONFIG_FILE" ]]; then
    if [[ -f "$CONFIG_EXAMPLE" ]]; then
      cp "$CONFIG_EXAMPLE" "$CONFIG_FILE"
    else
      : > "$CONFIG_FILE"
    fi
  fi

  if grep -qE "^${key}:" "$CONFIG_FILE" 2>/dev/null; then
    # awk with ENVIRON, not sed: a value may hold "/", "&" or "\\" (a path, for example)
    local tmp
    tmp="$(mktemp)"
    K="$key" V="$value" awk 'index($0, ENVIRON["K"] ":") == 1 { print ENVIRON["K"] ": " ENVIRON["V"]; next } { print }' \
      "$CONFIG_FILE" > "$tmp"
    mv "$tmp" "$CONFIG_FILE"
  else
    printf '%s: %s\n' "$key" "$value" >> "$CONFIG_FILE"
  fi
}

case "${1:-}" in
  get)
    [[ -z "${2:-}" ]] && { echo "Usage: $0 get <key>" >&2; exit 1; }
    get_value "$2"
    ;;
  set)
    [[ -z "${2:-}" || -z "${3:-}" ]] && { echo "Usage: $0 set <key> <value>" >&2; exit 1; }
    if [[ ! "$2" =~ ^[A-Za-z0-9_-]+$ || "$3" == *$'\n'* ]]; then
      audit "$2" failure
      echo "Invalid key or value (key: letters, digits, - and _; value: one line)" >&2
      exit 1
    fi
    if [[ "$2" == "work-order-file" ]] && ! valid_work_order_path "$3"; then
      audit "$2" failure
      echo "Invalid work-order-file: must be a relative path inside the project (no leading / and no .. segments)" >&2
      exit 1
    fi
    if set_value "$2" "$3"; then
      audit "$2" ok
    else
      audit "$2" failure
      exit 1
    fi
    echo "$2: $3"
    ;;
  work-order-path)
    val="$(get_value "work-order-file")"
    if [[ -n "$val" ]] && ! valid_work_order_path "$val"; then
      echo "aid-config: ignoring invalid work-order-file '$val'; using $DEFAULT_WORK_ORDER_FILE" >&2
      val=""
    fi
    echo "${val:-$DEFAULT_WORK_ORDER_FILE}"
    ;;
  spec-guard-enabled)
    val="$(get_value "spec-guard")"
    if [[ "$val" == "true" ]]; then echo "true"; else echo "false"; fi
    ;;
  *)
    echo "Usage: $0 {get <key>|set <key> <value>|spec-guard-enabled|work-order-path}" >&2
    echo "" >&2
    echo "Commands:" >&2
    echo "  get <key>            - Raw value of a top-level key from .aid/config.yaml (empty if unset)" >&2
    echo "  set <key> <value>    - Write key: value into .aid/config.yaml (creates the file if missing)" >&2
    echo "  spec-guard-enabled   - 'true' if spec-guard: true is set, else 'false' (default)" >&2
    echo "  work-order-path      - work-order file path: 'work-order-file' from the config, else $DEFAULT_WORK_ORDER_FILE" >&2
    exit 1
    ;;
esac
