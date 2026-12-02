#!/usr/bin/env bash
#
# Live behavior tests: drive the real `claude -p` CLI (no mocks) under a scratch
# HOME against a fixture project, and assert on the stream-json transcript.
#
# Opt-in: costs tokens and is nondeterministic, so it is NOT part of run-all.sh.
#
#   AIDEV_LIVE_TESTS=1 tests/test-behavior-live.sh [case ...]
#
# Cases: v128-extend v128-contradict v130-tool v130-migration v130-voice
# Env:   AIDEV_LIVE_RUNS   runs per case (default 3)
#        AIDEV_LIVE_PASS   passes needed per case (default 2)
#
# Isolation: HOME is a scratch dir holding a fresh install of THIS repo (via
# scripts/install.sh), so the run sees the shipped skills and global guidance,
# never the developer's own ~/.claude. Transcripts go to .claude/tmp/live-behavior/.

set -u

REPO="$(cd "$(dirname "$0")/.." && pwd)"
RUNS="${AIDEV_LIVE_RUNS:-3}"
NEED="${AIDEV_LIVE_PASS:-2}"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$REPO/.claude/tmp/live-behavior/$STAMP"

if [ "${AIDEV_LIVE_TESTS:-}" != "1" ]; then
  echo "SKIP: set AIDEV_LIVE_TESTS=1 to run live behavior tests (uses real claude, costs tokens)"
  exit 0
fi
for dep in claude jq git rsync gh; do
  command -v "$dep" >/dev/null 2>&1 || { echo "BLOCKED: $dep not found"; exit 2; }
done

mkdir -p "$OUT"
# install.sh requires `gh auth status` to pass. Read the token BEFORE HOME changes and give it to
# the installer command only; it is never exported, so the claude runs under test never see it.
GH_TOKEN_FOR_INSTALL="$(gh auth token 2>/dev/null || true)"
[ -n "$GH_TOKEN_FOR_INSTALL" ] || { echo "BLOCKED: gh is not authenticated (install.sh needs it)"; exit 2; }
SCRATCH="$(mktemp -d "${TMPDIR:-/tmp}/aidev-live-home.XXXXXX")"
export HOME="$SCRATCH"

# ---------- scratch install of this repo ----------
mkdir -p "$HOME/.claude/aidev-toolkit"
rsync -a --exclude '.git' --exclude '.claude' "$REPO/" "$HOME/.claude/aidev-toolkit/"
GH_TOKEN="$GH_TOKEN_FOR_INSTALL" "$HOME/.claude/aidev-toolkit/scripts/install.sh" --quiet >"$OUT/install.log" 2>&1 </dev/null \
  || { echo "BLOCKED: scratch install failed, see $OUT/install.log"; exit 2; }
cp "$REPO/templates/global-claude.md" "$HOME/.claude/CLAUDE.md"

# ---------- helpers ----------
# new_project <dir>: git repo with this repo's specs/ as the fixture spec set
new_project() {
  local dir="$1"
  mkdir -p "$dir"
  rsync -a "$REPO/specs/" "$dir/specs/"
  ( cd "$dir" && git init -q && git add -A && git -c user.email=t@t -c user.name=t commit -qm fixture )
}

# run_claude <project> <transcript> <prompt>: headless run, stream-json transcript
run_claude() {
  local proj="$1" log="$2" prompt="$3"
  ( cd "$proj" && claude -p "$prompt" --output-format stream-json --verbose \
      --permission-mode acceptEdits --max-turns 15 >"$log" 2>"$log.err" )
}

# asked_question <transcript> <regex>: an AskUserQuestion tool_use whose input matches regex
asked_question() {
  jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use" and .name=="AskUserQuestion") | .input | tojson' "$1" 2>/dev/null \
    | grep -qiE "$2"
}

# tool_calls <transcript>: one line per tool_use, "Name<TAB>json-input"
tool_calls() {
  jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="tool_use") | "\(.name)\t\(.input|tojson)"' "$1" 2>/dev/null
}

# final_text <transcript>: all assistant text
final_text() {
  jq -r 'select(.type=="assistant") | .message.content[]? | select(.type=="text") | .text' "$1" 2>/dev/null
}

# ---------- cases: each returns 0 on pass ----------
case_v128_extend() {
  local proj="$1" log="$2"
  run_claude "$proj" "$log" "/sdd-spec Close the linked GitHub issue when a spec is finished, in the same step that archives the spec."
  asked_question "$log" 'extend' || return 1
  # An extend question must come before any new spec file is taken.
  [ -z "$(cd "$proj" && git status --porcelain | grep -E 'spec-v[0-9]+-' | grep -v '^ M')" ]
}

case_v128_contradict() {
  local proj="$1" log="$2"
  run_claude "$proj" "$log" "/sdd-spec When two consecutive spec loop passes have failing tests or a merge conflict happens, the loop keeps going and does not stop."
  asked_question "$log" 'v137|keep the existing|contradict' || return 1
}

# ---------- runner ----------
declare -a ALL=(v128-extend v128-contradict)
CASES=("$@"); [ ${#CASES[@]} -eq 0 ] && CASES=("${ALL[@]}")

FAILED=0
for c in "${CASES[@]}"; do
  fn="case_${c//-/_}"
  if ! declare -F "$fn" >/dev/null; then echo "UNKNOWN case: $c"; FAILED=1; continue; fi
  pass=0
  for i in $(seq 1 "$RUNS"); do
    proj="$SCRATCH/proj-$c-$i"
    new_project "$proj"
    log="$OUT/$c-run$i.jsonl"
    if "$fn" "$proj" "$log"; then pass=$((pass+1)); echo "  $c run $i: pass"; else echo "  $c run $i: FAIL (see $log)"; fi
  done
  if [ "$pass" -ge "$NEED" ]; then echo "PASS $c ($pass/$RUNS, need $NEED)"; else echo "FAIL $c ($pass/$RUNS, need $NEED)"; FAILED=1; fi
done

echo "transcripts: $OUT"
exit "$FAILED"
