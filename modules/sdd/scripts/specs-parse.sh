#!/usr/bin/env bash
set -euo pipefail

# specs-parse.sh — Shared parsing infrastructure for SDD module
# Reads specs/README.md and outputs structured data for skill consumption.
# Usage: specs-parse.sh <subcommand>
# Subcommands: status, next-task, next-phase, next-version, staleness, structure, spec-list, spec-roles, spec-work-order, requirements

README="specs/README.md"

# Recognized layer suffixes for sibling specs sharing one base number
# (e.g. "## v68-api: ..." and "## v68-ui: ..."). Pipe-separated; to add one,
# append it here (e.g. "api|ui|cli"). Anything else that looks like a suffix is
# NOT recognized and keeps the legacy behavior (spec-v118, AC-7).
LAYER_SUFFIXES="api|ui"

# Spec header: ## v{N}[-{suffix}]: {Name}  (also v2.1; separators : — – -)
# Captures: 1=number 3=-suffix (with dash, or empty) 4=suffix 5=name
HEADER_RE="^##[[:space:]]+v([0-9]+(\\.[0-9]+)?)(-(${LAYER_SUFFIXES}))?[[:space:]]*[:—–-][[:space:]]*(.*)"

die() { echo "ERROR: $*" >&2; exit 1; }

# resolve_spec_file <base> <suffix> [dir...]
# Print the spec file for base number <base>. With a recognized <suffix> the lookup is
# anchored at the end of the slug (spec-v{base}-*-{suffix}.md); more than one match is an
# error naming every match (no silent head -1). Without a suffix it is the legacy lookup.
# Default dir: specs. Returns 1 on ambiguity.
resolve_spec_file() {
  local base="$1" suffix="$2"; shift 2
  local dirs=("$@"); (( ${#dirs[@]} )) || dirs=(specs)
  local matches=() d f
  if [[ -z "$suffix" ]]; then
    for d in "${dirs[@]}"; do
      ls "$d"/spec-v"${base}"-*.md 2>/dev/null
    done | head -1
    return 0
  fi
  for d in "${dirs[@]}"; do
    for f in "$d"/spec-v"${base}"-*-"${suffix}".md; do
      [[ -f "$f" ]] && matches+=("$f")
    done
  done
  if (( ${#matches[@]} > 1 )); then
    echo "ERROR: ambiguous spec files for v${base}-${suffix}: ${matches[*]}" >&2
    return 1
  fi
  (( ${#matches[@]} )) && echo "${matches[0]}"
  return 0
}

# macOS vs Linux stat for mtime
file_mtime() {
  if [[ "$(uname)" == "Darwin" ]]; then
    stat -f %m "$1" 2>/dev/null || echo 0
  else
    stat -c %Y "$1" 2>/dev/null || echo 0
  fi
}

require_readme() {
  [[ -f "$README" ]] || die "specs/README.md not found. Run /sdd-specs-update to create it."
}

# Parse README into spec sections with checkbox counts
# Outputs TSV: version\tname\tdone\ttotal\tstatus
cmd_status() {
  require_readme

  local version="" name="" done=0 total=0 first=1
  local temp_output
  temp_output=$(mktemp)

  while IFS= read -r line; do
    # Match spec headers: ## v{N}: {Name} or ## v{N} — {Name} or ## v{N} - {Name}
    # Supports decimal versions like v2.1, v4.2
    if [[ "$line" =~ $HEADER_RE ]]; then
      # Emit previous spec if any
      if [[ -n "$version" ]]; then
        local status
        if (( total == 0 )); then
          status="Empty"
        elif (( done == total )); then
          status="Complete"
        elif (( done == 0 )); then
          status="Draft"
        else
          status="In Progress"
        fi
        printf "%s\t%s\t%d\t%d\t%s\n" "$version" "$name" "$done" "$total" "$status" >> "$temp_output"
      fi
      version="v${BASH_REMATCH[1]}${BASH_REMATCH[3]}"
      name="${BASH_REMATCH[5]}"
      # Trim trailing whitespace
      name="${name%"${name##*[![:space:]]}"}"
      done=0
      total=0
    fi
    # Count checkboxes
    if [[ "$line" =~ ^-[[:space:]]\[x\] ]]; then
      (( done++ )) || true
      (( total++ )) || true
    elif [[ "$line" =~ ^-[[:space:]]\[[[:space:]]\] ]]; then
      (( total++ )) || true
    fi
  done < "$README"

  # Emit last spec
  if [[ -n "$version" ]]; then
    local status
    if (( total == 0 )); then
      status="Empty"
    elif (( done == total )); then
      status="Complete"
    elif (( done == 0 )); then
      status="Draft"
    else
      status="In Progress"
    fi
    printf "%s\t%s\t%d\t%d\t%s\n" "$version" "$name" "$done" "$total" "$status" >> "$temp_output"
  fi

  sort -V -k1 "$temp_output"
  rm -f "$temp_output"
}

# Find the first unchecked task with full context
cmd_next_task() {
  require_readme

  local version="" name="" phase="" spec_file=""

  while IFS= read -r line; do
    # Spec header (supports decimal versions like v2.1, v4.2)
    if [[ "$line" =~ $HEADER_RE ]]; then
      version="v${BASH_REMATCH[1]}${BASH_REMATCH[3]}"
      name="${BASH_REMATCH[5]}"
      name="${name%"${name##*[![:space:]]}"}"
      phase=""
      # Find the spec file
      spec_file=$(resolve_spec_file "${BASH_REMATCH[1]}" "${BASH_REMATCH[4]}") || exit 1
    fi
    # Phase header: ### Phase N: Name or ### Name
    if [[ "$line" =~ ^###[[:space:]]+(.*) ]]; then
      phase="${BASH_REMATCH[1]}"
      phase="${phase%"${phase##*[![:space:]]}"}"
    fi
    # First unchecked task
    if [[ "$line" =~ ^-[[:space:]]\[[[:space:]]\][[:space:]]*(.*) ]]; then
      local task="${BASH_REMATCH[1]}"
      echo "spec_version: $version"
      echo "spec_name: $name"
      echo "spec_file: ${spec_file:-not found}"
      echo "phase: ${phase:-unknown}"
      echo "task: $task"
      return 0
    fi
  done < "$README"

  echo "NO_TASKS_REMAINING"
  return 0
}

# All tasks in the current working phase
cmd_next_phase() {
  require_readme

  local version="" name="" phase="" spec_file=""
  local in_target_phase=0 found_phase=0
  local target_version="" target_phase=""

  # First pass: find which spec+phase has the first unchecked item
  while IFS= read -r line; do
    if [[ "$line" =~ $HEADER_RE ]]; then
      version="v${BASH_REMATCH[1]}${BASH_REMATCH[3]}"
      name="${BASH_REMATCH[5]}"
      name="${name%"${name##*[![:space:]]}"}"
      phase=""
      spec_file=$(resolve_spec_file "${BASH_REMATCH[1]}" "${BASH_REMATCH[4]}") || exit 1
    fi
    if [[ "$line" =~ ^###[[:space:]]+(.*) ]]; then
      phase="${BASH_REMATCH[1]}"
      phase="${phase%"${phase##*[![:space:]]}"}"
    fi
    if [[ "$line" =~ ^-[[:space:]]\[[[:space:]]\] ]]; then
      target_version="$version"
      target_phase="$phase"
      found_phase=1
      break
    fi
  done < "$README"

  # Save from first pass
  local target_name="$name"
  local target_spec_file="$spec_file"

  if (( ! found_phase )); then
    echo "NO_TASKS_REMAINING"
    return 0
  fi

  # Second pass: output all tasks in that phase
  version="" name="" phase=""
  local printing=0

  echo "spec_version: $target_version"
  echo "spec_name: $target_name"
  echo "spec_file: ${target_spec_file:-not found}"
  echo "phase: $target_phase"
  echo "---"
  echo "TASKS:"

  while IFS= read -r line; do
    if [[ "$line" =~ $HEADER_RE ]]; then
      version="v${BASH_REMATCH[1]}${BASH_REMATCH[3]}"
      name="${BASH_REMATCH[5]}"
      name="${name%"${name##*[![:space:]]}"}"
      phase=""
      if (( printing )); then
        break
      fi
    fi
    if [[ "$line" =~ ^###[[:space:]]+(.*) ]]; then
      local new_phase="${BASH_REMATCH[1]}"
      new_phase="${new_phase%"${new_phase##*[![:space:]]}"}"
      if (( printing )); then
        # We've moved to a new phase, stop
        break
      fi
      if [[ "$version" == "$target_version" && "$new_phase" == "$target_phase" ]]; then
        printing=1
      fi
      phase="$new_phase"
    fi
    if (( printing )); then
      if [[ "$line" =~ ^-[[:space:]]\[x\][[:space:]]*(.*) ]]; then
        echo "[x] ${BASH_REMATCH[1]}"
      elif [[ "$line" =~ ^-[[:space:]]\[[[:space:]]\][[:space:]]*(.*) ]]; then
        echo "[ ] ${BASH_REMATCH[1]}"
      fi
    fi
  done < "$README"
}

# Check staleness of README vs spec files
cmd_staleness() {
  require_readme

  local readme_mtime
  readme_mtime=$(file_mtime "$README")
  echo "readme_mtime: $readme_mtime"

  local stale_found=0
  echo "STALE_FILES:"
  for f in specs/spec-v*.md specs/completed/spec-v*.md; do
    [[ -f "$f" ]] || continue
    local f_mtime
    f_mtime=$(file_mtime "$f")
    if (( f_mtime > readme_mtime )); then
      echo "  $f"
      stale_found=1
    fi
  done

  if (( ! stale_found )); then
    echo "  (none — README is current)"
  fi
}

# Check specs/ directory structure
cmd_structure() {
  echo "specs_dir: $([ -d specs ] && echo exists || echo missing)"
  echo "readme: $([ -f specs/README.md ] && echo exists || echo missing)"
  echo "template: $([ -f specs/TEMPLATE.md ] && echo exists || echo missing)"

  # Find spec files not linked in README (check for ## v{N} header)
  echo "UNLINKED_SPECS:"
  if [[ -f "$README" ]]; then
    for f in specs/spec-v*.md; do
      [[ -f "$f" ]] || continue
      local basename
      basename=$(basename "$f")
      # Extract version number (supports decimal like v2.1, v4.2)
      if [[ "$basename" =~ spec-v([0-9]+(\.[0-9]+)?) ]]; then
        local vnum="${BASH_REMATCH[1]}" fsuffix="" hdr_re
        # Suffix = recognized layer suffix at the END of the slug, not next to the number
        if [[ "$basename" =~ -(${LAYER_SUFFIXES})\.md$ ]]; then fsuffix="${BASH_REMATCH[1]}"; fi
        if [[ -n "$fsuffix" ]]; then
          hdr_re="^## v${vnum}-${fsuffix}[[:space:]]*[:—–-]"
        else
          hdr_re="^## v${vnum}[[:space:]]*[:—–-]"
        fi
        if ! grep -qE "$hdr_re" "$README" 2>/dev/null; then
          echo "  $f"
        fi
      fi
    done
  fi
}

# List all spec files with versions
# Usage: cmd_spec_list [--all]
# --all: include specs/completed/ in addition to specs/
cmd_spec_list() {
  local include_completed=0
  for arg in "$@"; do
    [[ "$arg" == "--all" ]] && include_completed=1
  done

  echo "SPECS:"
  local search_dirs=("specs")
  (( include_completed )) && search_dirs+=("specs/completed")

  local temp_output
  temp_output=$(mktemp)

  for dir in "${search_dirs[@]}"; do
    [[ -d "$dir" ]] || continue
    for f in "$dir"/spec-v*.md; do
      [[ -f "$f" ]] || continue
      local basename
      basename=$(basename "$f")
      if [[ "$basename" =~ spec-v([0-9]+(\.[0-9]+)?) ]]; then
        printf "v%s\t%s\n" "${BASH_REMATCH[1]}" "$f"
      fi
    done
  done | sort -V -k1 > "$temp_output"

  cat "$temp_output"
  rm -f "$temp_output"
}

# spec_file_for_version <version-without-v>
# Print the spec file (specs/ then specs/completed/) for a version such as 12, 9.1 or 68-api.
# Dies when none exists; ambiguity is an error from resolve_spec_file.
spec_file_for_version() {
  local version="$1" spec_file
  if [[ "$version" =~ ^([0-9]+(\.[0-9]+)?)-(${LAYER_SUFFIXES})$ ]]; then
    spec_file=$(resolve_spec_file "${BASH_REMATCH[1]}" "${BASH_REMATCH[3]}" specs specs/completed) || exit 1
  else
    spec_file=$(ls specs/spec-v"${version}"-*.md specs/completed/spec-v"${version}"-*.md 2>/dev/null | head -1 || true)
  fi
  [[ -n "$spec_file" ]] || die "No spec file found for version v${version}"
  echo "$spec_file"
}

# frontmatter_value <file> <key>
# Print one top-level frontmatter value with any inline comment, quotes and padding removed.
frontmatter_value() {
  local val
  val=$(awk '/^---$/{c++; next} c==1' "$1" | sed -n "s/^$2:[[:space:]]*//p" | head -1)
  val="${val%%#*}"
  val="${val%"${val##*[![:space:]]}"}"
  val="${val#\"}"; val="${val%\"}"
  val="${val#\'}"; val="${val%\'}"
  printf '%s' "$val"
}

# Print creator/owner/developer from a spec file's YAML frontmatter.
# Usage: cmd_spec_roles <version>
# Prints "—" for any field missing from frontmatter (backward compatibility
# with specs written before the role-fields feature).
cmd_spec_roles() {
  local version="${1:-}"
  [[ -n "$version" ]] || die "Usage: specs-parse.sh spec-roles <version>"
  version="${version#v}"

  local spec_file
  spec_file=$(spec_file_for_version "$version") || exit 1

  local frontmatter
  frontmatter=$(awk '/^---$/{c++; next} c==1' "$spec_file")

  local creator owner developer
  creator=$(echo "$frontmatter" | sed -n 's/^creator:[[:space:]]*//p' | head -1)
  owner=$(echo "$frontmatter" | sed -n 's/^owner:[[:space:]]*//p' | head -1)
  developer=$(echo "$frontmatter" | sed -n 's/^developer:[[:space:]]*//p' | head -1)

  # Strip inline comments (e.g. "email@x.com   # rationale"), surrounding quotes, and whitespace
  for var in creator owner developer; do
    local val="${!var}"
    val="${val%%#*}"
    val="${val%"${val##*[![:space:]]}"}"
    val="${val#\"}"; val="${val%\"}"
    val="${val#\'}"; val="${val%\'}"
    printf -v "$var" '%s' "$val"
  done

  echo "creator: ${creator:-—}"
  echo "owner: ${owner:-—}"
  echo "developer: ${developer:-—}"
}

# Print the optional work_order frontmatter value (spec v126; absent means in scope).
# Usage: cmd_spec_work_order <version>  -> "work_order: <value>" ("—" when the spec sets none)
#        cmd_spec_work_order            -> "v<N><TAB><value>" for each spec in specs/ that sets one
cmd_spec_work_order() {
  local version="${1:-}"
  if [[ -z "$version" ]]; then
    local f base name val
    for f in specs/spec-v*.md; do
      [[ -f "$f" ]] || continue
      val=$(frontmatter_value "$f" work_order)
      [[ -n "$val" ]] || continue
      name="$(basename "$f" .md)"
      if [[ "$name" =~ ^spec-v([0-9]+(\.[0-9]+)?)-.*-(${LAYER_SUFFIXES})$ ]]; then
        base="v${BASH_REMATCH[1]}-${BASH_REMATCH[3]}"
      else
        [[ "$name" =~ ^spec-v([0-9]+(\.[0-9]+)?)- ]] || continue
        base="v${BASH_REMATCH[1]}"
      fi
      printf '%s\t%s\n' "$base" "$val"
    done
    return 0
  fi
  version="${version#v}"
  local spec_file val
  spec_file=$(spec_file_for_version "$version") || exit 1
  val=$(frontmatter_value "$spec_file" work_order)
  echo "work_order: ${val:-—}"
}

# Return just the next integer version number (highest existing + 1).
# Lighter-weight than spec-list: no per-file basename regex table, just the max.
cmd_next_version() {
  local max=0
  for dir in specs specs/completed; do
    [[ -d "$dir" ]] || continue
    for f in "$dir"/spec-v*.md; do
      [[ -f "$f" ]] || continue
      local basename
      basename=$(basename "$f")
      if [[ "$basename" =~ spec-v([0-9]+)(\.[0-9]+)?- ]]; then
        local v="${BASH_REMATCH[1]}"
        (( v > max )) && max=$v
      fi
    done
  done
  echo $(( max + 1 ))
}

# Emit a compact requirement index for overlap/contradiction checks (spec v128).
# Usage: cmd_requirements
# Covers specs/ and specs/completed/ (a missing completed/ is skipped, not an error).
# Output, tab-separated, one block per spec in version order:
#   SPEC<TAB>vN<TAB>name<TAB>status<TAB>open|completed<TAB>file
#   US<TAB>vN<TAB><user-story line>      (list items under a "User Stories" heading)
#   AC<TAB>vN<TAB><criterion line>       (list items under an "Acceptance Criteria" heading)
# Only those two sections are read, so cost tracks criteria size, not file size. A spec with no such
# section yields just its SPEC line.
cmd_requirements() {
  local rows dir f ver loc
  rows=$(for dir in specs specs/completed; do
    [[ -d "$dir" ]] || continue
    for f in "$dir"/spec-v*.md; do
      [[ -f "$f" ]] || continue
      if [[ "$(basename "$f")" =~ ^spec-v([0-9]+(\.[0-9]+)?)- ]]; then
        printf '%s\t%s\n' "${BASH_REMATCH[1]}" "$f"
      fi
    done
  done | sort -V -k1,1)

  echo "REQUIREMENTS:"
  [[ -n "$rows" ]] || return 0
  while IFS=$'\t' read -r ver f; do
    loc=open
    [[ "$f" == specs/completed/* ]] && loc=completed
    awk -v ver="v$ver" -v loc="$loc" -v file="$f" '
      function clean(s) {
        sub(/^[^:]*:[[:space:]]*/, "", s); sub(/[[:space:]]+#.*$/, "", s)
        gsub(/"/, "", s); gsub(/\047/, "", s); sub(/[[:space:]]+$/, "", s)
        return s
      }
      function emit() {
        print "SPEC\t" ver "\t" (name == "" ? "-" : name) "\t" (status == "" ? "-" : status) "\t" loc "\t" file
        printed = 1
      }
      BEGIN { fm = 0; printed = 0; sec = "" }
      NR == 1 && $0 == "---" { fm = 1; next }
      fm == 1 {
        if ($0 == "---") { fm = 2; emit(); next }
        if ($0 ~ /^name:/) name = clean($0)
        else if ($0 ~ /^status:/) status = clean($0)
        next
      }
      {
        if (!printed) emit()
        if ($0 ~ /^##[#]?[[:space:]]/) {
          h = tolower($0)
          if (h ~ /acceptance criteria/) sec = "AC"
          else if (h ~ /user stor/) sec = "US"
          else sec = ""
          next
        }
        if (sec != "" && $0 ~ /^[[:space:]]*(-|\*|[0-9]+\.)[[:space:]]/) print sec "\t" ver "\t" $0
      }
      END { if (!printed) emit() }
    ' "$f" || echo "WARN: could not read $f" >&2
  done <<< "$rows"
}

# --- Main dispatch ---
case "${1:-}" in
  status)       cmd_status ;;
  next-task)    cmd_next_task ;;
  next-phase)   cmd_next_phase ;;
  next-version) cmd_next_version ;;
  staleness)    cmd_staleness ;;
  structure)    cmd_structure ;;
  spec-list)    cmd_spec_list "${@:2}" ;;
  spec-roles)   cmd_spec_roles "${2:-}" ;;
  spec-work-order) cmd_spec_work_order "${2:-}" ;;
  requirements) cmd_requirements ;;
  *)
    echo "Usage: specs-parse.sh <status|next-task|next-phase|next-version|staleness|structure|spec-list|spec-roles|spec-work-order|requirements>"
    exit 1
    ;;
esac
