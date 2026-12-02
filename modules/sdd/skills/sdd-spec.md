---
name: sdd-spec
tier: core
description: "Create a new specification document from a user prompt"
argument-hint: "[-p|--prioritize] <description> | --config [key=value]"
allowed-tools: Read, Write, Edit, Glob, Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/*:*), Bash(git push:*), Bash(git ls-remote:*), AskUserQuestion
---

# Create a New Spec

Create a new specification document based on the user's prompt: $ARGUMENTS

## Step 0: Routing

First check for the config flag:

- **If `--config` is present anywhere in `$ARGUMENTS`**: Follow **Config Flow**. This takes priority over every other flag/routing check below.

Otherwise, check if `$ARGUMENTS` is empty or only contains flags (no description):

- **If empty or no description**: Follow **Checkout Flow** (resume or claim a spec)
- **If description provided**: Check for prioritize flag:
  - **If `-p` or `--prioritize` present**: Follow **Prioritization Flow**
  - **Otherwise**: Follow **Normal Append Flow**

## Step 0.5: Verify User Email

Before proceeding, ensure user email is configured:

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/user-email.sh ensure
```

This will prompt for email if not already set. The email is stored in `~/.claude/aidev-toolkit/.user-email` and used for spec ownership tracking.

## Step 0.6: Load Coding Rules (if present)

Check for a `coding-rules.md` file. Resolution order: project root first, then `.claude/`, then none.

```bash
if [ -f coding-rules.md ]; then cat coding-rules.md
elif [ -f .claude/coding-rules.md ]; then cat .claude/coding-rules.md
fi
```

- If found: read it and store the rules. Report: "Loaded coding rules from {path}"
- If not found: proceed with no rules (no change in behavior)

The format is plain markdown — each rule is a bullet or numbered item. No special syntax required.

## Step 0.7: Load Architecture Principles

Every spec must be drafted with the aidev-toolkit architecture principles in mind — this is not optional. Resolve the principles directory in this order:

1. **Local project**: `architecture-principles/*.md` — if present, use it.
2. **Global fallback**: `~/.claude/aidev-toolkit/architecture-principles/*.md` — used if the local directory doesn't exist (this is the normal case for consuming projects; the toolkit ships its principles here).

Read each file's frontmatter (`id`, `title`, `severity`, `category`, `applies_to`) — the file bodies are only needed later, in Step 4.7, when checking specific tasks. Also check for **custom project-level principles** in `.aid/principles/` (same frontmatter format) and load those too — they're additive, not a replacement for core principles.

If neither the local nor global directory exists, proceed without principles and note in the final report: "Architecture principles not found — install aidev-toolkit for AP-001..AP-007 coverage."

Store the loaded principle list (id + title) for reference in Step 4.5, Step 4.7, and the final report. Of particular relevance to spec creation is **AP-005 (Runtime Security Patterns)**, which is scoped specifically to `[specs, sdd-workflow]` and requires every spec's `## Security` section to contain explicit, non-placeholder decisions for Authentication, Authorization, and Audit Logging — this is exactly what Step 4.5 below produces.

## Step 0.8: Find the Nearest Specs (Normal Append and `-p` flows only; spec v128)

Before anything is drafted, look at what already exists, so that the request can extend a spec (inheriting its assumptions and base requirements) instead of becoming a new one. **Run this before any version number is taken**: spec-guard reserves a number in Step 1 (and in Step 3 of the `-p` flow), and an extend must not consume one.

Pass the request on stdin with a quoted heredoc, never as a shell argument (it is user text and may contain quotes or backticks):

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/spec-neighbors.py --query - --criteria <<'REQUEST'
{the description, with any -p / --prioritize flag removed}
REQUEST
```

It reads the current project's `specs/` and `specs/completed/` and prints up to five lines, `score<TAB>band<TAB>vN<TAB>open|completed<TAB>category<TAB>title`, each followed by that spec's user stories and acceptance criteria. The band comes from the script (`extend`, `related` or `weak`); do not apply your own cut-offs.

- **The command fails, exits non-zero or is missing** (AC-12): say `Neighbor step skipped: {reason}` in one line and go on. Never block spec creation on it.
- **No output, or every band is `weak`**: say `Nearest specs: none close (top {score} {vN})` in one line and go on.
- **Show what was found**: list the lines briefly (version, status, score, title). Read the criteria of the `extend` and `related` ones before judging; do not read whole spec files.
- **The nearest is `extend`**: print a message of at most four lines that stands alone: the request and the existing spec's name, score and what it already covers; what *Extend* changes (that spec and its README section are amended, no new version number is used, and the new tasks point at its requirements and assumptions instead of restating them); what *Create a new spec* changes; what happens if the question is left. Then ask one `AskUserQuestion`: *Extend {vN}* (recommended), *Create a new spec*, *Cancel*.
  - **Extend {vN}**: follow the *Extend* action in Step 4.9: amend the existing spec file (new user stories and criteria, a Changelog line) and its section in `specs/README.md` (new tasks, never check boxes, progress count equal to the real task count). Write the new tasks so they reference the base spec's requirements and assumptions. Take no version number, create no new file, skip the rest of this flow, and report `Folded into {vN}`.
  - **Create a new spec**: continue, and keep the neighbors for the report and for `Related:` (below).
  - **Cancel, no answer, or `AskUserQuestion` unavailable**: stop (cancel) or continue as a new spec (no answer), and say which.
- **Neighbors in the `related` band** (and an `extend` neighbor the user chose not to extend): when the new spec is written, add a line `Related: vN, vM` to its Technical Notes and put in `depends_on` the ones the request builds on. This is what links sibling specs to each other.

The requirement-index check in Step 4.8 still runs after drafting; this step only narrows what you read first.

---

## Step 0.9: Load the Work Order (Normal Append and `-p` flows only; spec v126)

A project may keep a work-order file naming the work currently in scope (format: `~/.claude/aidev-toolkit/modules/sdd/templates/WORK-ORDER.md`). Resolve its path with the script, never by guessing:

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/aid-config.sh work-order-path
```

It prints the `work-order-file` value from `.aid/config.yaml`, else `specs/work-order.md`.

- **The file does not exist** (AC-6): skip this step silently. Say nothing, ask nothing, and behave exactly as before, including any `## Milestones` handling.
- **The file exists**: read it and keep its work-order id and `In scope` / `Not in scope` bullets in mind as the work order. A spec's own `work_order:` frontmatter field is optional; absent means in scope.

This step only loads the file. The per-requirement scope check that uses it is specified in spec v126 Phase 2 and is not part of this step yet.

---

## Config Flow

Use this flow when `--config` is present anywhere in `$ARGUMENTS`.

This project's SDD config lives in `.aid/config.yaml` (per-project, not global). Right now the only documented key is `spec-guard` (see `.aid/config.yaml.example` for the full comment). This flow is the switch for viewing and changing it — no need to hand-edit YAML.

### Step G1: Parse the Config Arguments

Take `$ARGUMENTS`, remove the `--config` token, and look at what's left:

- **Nothing left (or only whitespace)**: this is a **status request** — go to Step G2.
- **A `key=value` or `key value` pair** (e.g., `spec-guard=true`, `spec-guard true`): this is a **set request** — go to Step G3.
- **Anything else** (unrecognized key, malformed pair): report the problem and show usage:

  ```text
  Usage:
    /sdd-spec --config                  Show current config
    /sdd-spec --config spec-guard=true  Enable spec-guard
    /sdd-spec --config spec-guard=false Disable spec-guard
  ```

  Exit the skill.

### Step G2: Show Current Config (status request)

Run:

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/aid-config.sh spec-guard-enabled
```

Report to the user:

```text
SDD project config (.aid/config.yaml)

  spec-guard: {true|false}   {— using default, no .aid/config.yaml yet | — from .aid/config.yaml}

spec-guard reserves spec numbers via the git remote instead of local
state, so two contributors running /sdd-spec at the same time can't
claim the same number. Requires push access to the remote.

To change it:
  /sdd-spec --config spec-guard=true
  /sdd-spec --config spec-guard=false
```

Determine the "using default" vs "from .aid/config.yaml" note by checking whether `.aid/config.yaml` exists (`[ -f .aid/config.yaml ]`). Exit the skill after reporting.

### Step G3: Set a Config Value (set request)

Currently the only supported key is `spec-guard`, with value `true` or `false`.

- If the key is not `spec-guard`, or the value is not `true`/`false`: report "Unknown key or invalid value" plus the usage block from Step G1, and exit without writing anything.
- Otherwise, run:

  ```bash
  ~/.claude/aidev-toolkit/modules/sdd/scripts/aid-config.sh set spec-guard <true|false>
  ```

  This creates `.aid/config.yaml` (seeded from `.aid/config.yaml.example` if present) if it doesn't exist yet, and updates the `spec-guard:` line in place.

Report:

```text
spec-guard set to {true|false} in .aid/config.yaml
```

If enabling (`true`), add a one-line reminder: "Requires push access to the configured git remote (default: origin) — /sdd-spec will stop with an error rather than fall back if the remote is unreachable."

Exit the skill.

---

## Checkout Flow

Use this flow when user runs `/sdd-spec` with no description.

### Step C1: Get User Email

```bash
USER_EMAIL=$(~/.claude/aidev-toolkit/modules/sdd/scripts/user-email.sh get)
```

### Step C2: Check for Owned Unfinished Specs

Read `specs/README.md` Quick Status table. Find all specs where:

- Status is `🔧 In Progress` or `✏️ Draft`
- Owner column matches `$USER_EMAIL`

If multiple owned unfinished specs exist, prioritize the first `In Progress` one, then first `Draft` one.

### Step C3: Prompt to Resume (if owned spec found)

If an owned unfinished spec exists, use AskUserQuestion to ask:

```text
You have an unfinished spec:
  v{N}: {Name} — {done}/{total} tasks complete

Continue working on this spec?
```

Options:

- "Yes — Resume v{N}" (recommended)
- "No — Find a different spec"

If user selects "Yes":

- Report: "Resuming v{N}: {Name}"
- Suggest: "Run `/sdd-next` to see the next task"
- Exit the skill (no need to claim - already owned)

If user selects "No", continue to Step C4.

### Step C4: Find Unblocked Unowned Spec

Read `specs/README.md` Quick Status table. Find the first spec where:

- Status is `🔧 In Progress` or `✏️ Draft` (has uncompleted work)
- Owner is `—` (unowned)

**Sort order**: Prioritize `In Progress` specs before `Draft` specs, then by version number (v1 before v2, etc.)

### Step C5: Prompt to Claim

If an unblocked unowned spec exists, use AskUserQuestion to ask:

```text
Available spec to work on:
  v{N}: {Name} — {done}/{total} tasks complete

Claim this spec?
```

Options:

- "Yes — Claim v{N}" (recommended)
- "No — Don't claim"

If user selects "Yes", go to Step C6.

If user selects "No":

- Report: "No spec claimed. To create a new spec, run: `/sdd-spec <description>`"
- Exit the skill

### Step C6: Update Owner in README

Update the Quick Status table in `specs/README.md`:

- Find the row for v{N}
- Replace the Owner column value from `—` to `$USER_EMAIL`

Also update the spec file's frontmatter (`specs/spec-v{N}-*.md`):

- Set `developer: $USER_EMAIL`
- Leave `creator` and `owner` unchanged

Report:

- "Claimed v{N}: {Name}"
- "Owner set to: {USER_EMAIL}"
- "Developer set to: {USER_EMAIL}"
- Suggest: "Run `/sdd-next` to see the next task"

### Step C7: Handle No Available Specs

If no unfinished specs exist (all complete or empty):

- Report: "All specs are complete! 🎉"
- Suggest: "To create a new spec, run: `/sdd-spec <description>`"
- Exit the skill

---

## Normal Append Flow

## Step 1: Gather Data

Check whether spec-guard mode is enabled for this project:

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/aid-config.sh spec-guard-enabled
```

- **If `false` (default)**: get the next version number directly from local state (lighter-weight than parsing the full spec list):

  ```bash
  ~/.claude/aidev-toolkit/modules/sdd/scripts/specs-parse.sh next-version
  ```

- **If `true`**: use the GitHub remote as the arbiter instead of local state, so two contributors running `/sdd-spec` at nearly the same time can't claim the same number:

  ```bash
  ~/.claude/aidev-toolkit/modules/sdd/scripts/spec-guard.sh claim
  ```

  `claim` atomically reserves a number on the remote (retrying on collision, bounded to 10 attempts) and prints the reserved integer on success.

  **If `claim` fails or exits nonzero** (unreachable remote, no push access, retries exhausted): **stop immediately**. Report the error to the user verbatim and do NOT fall back to `specs-parse.sh next-version` — a fallback here would defeat the purpose of spec-guard by reintroducing the exact collision it exists to prevent. Do not create a spec file.

## Step 2: Create the Spec

1. **Determine the version number**: Use the integer returned by `next-version` (spec-guard off) or `spec-guard.sh claim` (spec-guard on) directly. If no specs exist and spec-guard is off, `next-version` returns `1`.

2. **Find the template**: Resolve the template path in this order:
   1. **Local project**: `specs/TEMPLATE.md` — if present, use it. If it exists but fails to read or is empty/malformed, stop and report an error (do NOT silently fall back to the global template).
   2. **Global fallback**: `~/.claude/aidev-toolkit/modules/sdd/templates/TEMPLATE.md` — used only if `specs/TEMPLATE.md` does not exist.

   Store the resolved path and its source (`local` or `global`) for the report in Step 3.

3. **Create a short name**: Based on the user's prompt (`$ARGUMENTS`), create a kebab-case name (e.g., "user-authentication", "dark-mode"). The filename should be: `spec-v{N}-{short-name}.md`

4. **Draft the spec**:
   - Parse `$ARGUMENTS` to identify the WHY (problem/goal), WHAT (requirements), and HOW (approach)
   - Fill in the template with reasonable defaults
   - **Use YAML frontmatter** for metadata (version, name, display_name, status, created, creator, owner, developer, depends_on, tags)
   - Set `status: draft` in frontmatter
   - Set `created:` to today's date
   - Get user email: `USER_EMAIL=$(~/.claude/aidev-toolkit/modules/sdd/scripts/user-email.sh get)`
   - Set `creator: $USER_EMAIL` and `owner: $USER_EMAIL` — leave `developer: ""` empty
   - **Do NOT use checkboxes** (`- [ ]` / `- [x]`) anywhere in the spec file — use plain bullets instead
   - **Related specs (Step 0.8)**: if neighbors were found in the `related` band (or an `extend` neighbor was not extended), add `Related: vN, vM` to Technical Notes and list in `depends_on` the specs this request builds on
   - The spec file is a **design document**, not a progress tracker

4.4. **Step 2.45 — Check for horizontal layer slicing**:

Specs should close on their own layer. A spec that bundles a core logic/API phase with a UI/frontend phase that leans on shared infra nobody has built gets stuck at "N-1/N" indefinitely. Run the heuristic helper over the drafted phases (write the draft's phase headings and tasks to a temp file, or pipe them via stdin):

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/slicing-check.sh -
```

- **No output**: no warning — continue silently, exactly as before. The helper is deliberately conservative (AC-5): a phase it cannot confidently classify as logic/API or UI/frontend never triggers anything.
- **`WARN<TAB>phase<TAB>infra` lines**: for each, confirm the named infra (e.g. an authenticated-fetch layer, shared component library, shared API client) is not covered by an existing completed or in-progress spec (`~/.claude/aidev-toolkit/modules/sdd/scripts/specs-parse.sh spec-list`). If it is covered, drop the warning. If it is not, print:

  ```text
  ⚠️  Horizontal slicing risk: "{phase}" depends on {infra}, which no existing spec provides.
      This spec may stall at N-1/N because that phase cannot close. Recommended:
      (a) split the UI phase into its own spec, or
      (b) add the UI need as an acceptance item on the spec that owns {infra}.
  ```

  Then use `AskUserQuestion` with three options — **Split UI phase into its own spec**, **Add as acceptance item on the infra-owning spec**, **Proceed anyway (bundled)** — and route:
  - **Split**: remove that phase from the current draft and create it as a separate new spec by running this Normal Append Flow again with the UI-only content (new version number).
  - **Acceptance item**: if a spec owning the infra exists, `Edit` it to add an acceptance item noting the new consumer. If none exists, **always ask first** whether to create one — never auto-create a spec without confirmation.
  - **Proceed anyway**: continue unchanged. Mention the override in the report in Step 3.

4.45. **Verify code-state claims** (always run; after the draft is formed and before Step 4.5; spec v117):

A spec that states how the code works today ("X currently sources from Y", "Z is hardcoded in W") can bake a false premise into Phase 1. Check those sentences against the files they name before they are written. Only the Why/Context section is checked; What and How describe the target state.

The mechanical part is a script, so do not re-derive it inline. Pass the drafted text on stdin with a quoted heredoc, never as a shell argument (it is user text and may contain quotes or backticks), from the project root:

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/spec-claim-check.py <<'DRAFT'
{the drafted spec text, or its Why section}
DRAFT
```

It prints one line per claim: `status<TAB>file<TAB>symbol<TAB>line<TAB>claim`. It reads only inside the project root. Act on each status:

- **No output** (AC-6): there are no checkable claims. Do nothing, add nothing to the spec, and say nothing in the report.
- **The command fails, exits non-zero or is missing**: say `Claim check skipped: {reason}` in one line and go on. Never block spec creation on it.
- **`found`** (AC-1, AC-2): read about 20 lines around `line` in `file`. If the source confirms the claim, keep it as written (counts as *verified*). If the source shows something else, rewrite the sentence to say what the source shows and cite the file and line (counts as *rewritten*). Never keep the original wording once it is contradicted.
- **`symbol-not-in-file`** (AC-2): the named file exists but does not contain the symbol. Read the file, then rewrite the claim to match what it does contain, citing the file (*rewritten*).
- **`file-missing`, `symbol-missing`** (AC-3): the named file or symbol cannot be found. Keep the sentence but prefix it `**Unverified assumption:**` (*flagged*). Never assert it as fact and never silently drop it.
- **`broad`** (AC-4): the claim spans the whole system or an absence, which a bounded read cannot confirm. Prefix it `**Unverified assumption:**` (*flagged*). Whenever confidence is not established, flag; do not assert.

Keep the counts (verified, rewritten, flagged) and, for each rewritten or flagged claim, the original wording and its outcome, for the report.

4.5. **Populate the Security section** (always required — this satisfies **AP-005: Runtime Security Patterns**, loaded in Step 0.7):

After drafting the spec content, fill in the `## Security` section based on the description context. Do not leave it as template boilerplate. Apply this logic:

- **User-facing feature** (involves users, UI, API endpoints, data access): Set AuthN to "Required". Choose an appropriate default mechanism based on project context (JWT bearer token if API-based, session cookie if web app). Note roles/permissions based on what the feature does. Set audit logging for all state-mutating operations.
- **Internal/background process** (cron job, data pipeline, worker): Note service identity requirements (e.g., "service account with read access to X"). Set AuthZ to the minimum privilege needed. Audit log job start, end, and any failures.
- **Infrastructure/tooling** (CLI tool, script, dev tool with no user-facing surface): State "Not applicable — internal tool only" with rationale for each subsection. At minimum one subsection must be non-"Not applicable" unless all three genuinely don't apply (which is rare).

After filling in the Security section, confirm it was populated in the report (Step 3 / Step 8).

**Boilerplate detection**: If the Security section still contains placeholder text like `{e.g.,` or `(e.g.,` or subsection headers with no content below them, emit a warning:

```text
⚠️  Security section may still contain template placeholders. Review before committing.
```

4.6. **Check tasks against coding rules** (only if rules were loaded in Step 0.6):

- For each task in the draft spec, check whether it would violate any loaded rule
- Example: if a rule says "never use mocks, vi.mock, jest.mock, sinon stubs", any task like "write mock-based tests for X" or "stub out Y with vi.mock" violates it
- For any violating task: rewrite the task to comply with the rule (e.g., rewrite mock test → integration test or real-implementation test)
- Show the user: original task, rule triggered, rewritten task
- Add a note in the spec's Technical Notes section: "Coding rules applied: [list of rules that triggered rewrites]"
- If no violations found: continue silently

4.7. **Check the draft against architecture principles** (only if principles were loaded in Step 0.7):

For each **required**-severity principle other than AP-005 (already handled in Step 4.5), check whether the drafted spec addresses it, and patch the gap directly rather than flagging it for later:

- **AP-001 Secure Development Practices**: if the feature touches external input, database access, or auth boundaries, ensure at least one task covers input validation/parameterized queries — add one if missing.
- **AP-002 Observable Systems / AP-007 Runtime-Adjustable Observability**: if the feature has a runtime component (service, job, long-running process), ensure a task covers structured logging with correlation IDs — add one if missing.
- **AP-003 Intentional Error Handling**: check that tasks describing new logic also account for failure modes (not just the happy path) — rewrite a task's description if it only covers success.
- **AP-004 Test Critical Paths**: every phase must end with (or include) a task that adds tests for that phase's critical path — add one if a phase has none.
- **AP-006 Supply Chain Integrity**: if the How section proposes a new external dependency, add a task/note to vet it (license, maintenance status, known CVEs) before adoption.

For each gap patched, note it: original state → what was added/changed → principle ID. Add a line to the spec's Technical Notes section: "Architecture principles applied: [list of principle IDs that triggered additions/rewrites]". If no gaps found, continue silently — do not pad the spec with restatements of principles that already hold.

4.8. **Check the draft for overlap and contradiction** (always run; after the draft is formed and before the file is written):

Build the requirement index. It covers open specs (`specs/`) and completed specs (`specs/completed/`) and reads only each spec's User Stories and Acceptance Criteria, so it stays compact on large spec sets. A missing `specs/completed/` is skipped, not an error.

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/specs-parse.sh requirements
```

Output is tab-separated: `SPEC<TAB>vN<TAB>name<TAB>status<TAB>open|completed<TAB>file`, followed by that spec's `US<TAB>vN<TAB>...` and `AC<TAB>vN<TAB>...` lines.

Compare each drafted acceptance criterion against the `AC` and `US` lines of every other spec (judge from the text; no external services):

- **Overlap**: a drafted criterion restates or extends an existing one. Record the existing spec (`vN`, open or completed), its requirement ID and text, and the drafted criterion.
- **Contradiction**: a drafted criterion cannot hold together with an existing one. Record both requirements side by side with their spec versions.
- **Nothing found**: say so in one line (`Overlap check: no overlap or contradiction found against {count} specs`) and continue exactly as before.

Findings are listed in the report (Step 3) and resolved one at a time in Step 4.9. With no findings there is no prompt.

4.9. **Resolve each finding, one per turn** (only when Step 4.8 found something; spec v128). Never batch findings into one question, and never block: skipping is always allowed.

Before each `AskUserQuestion` call, print a message of at most four lines that stands alone: the drafted criterion and the existing requirement side by side (with spec versions, open or completed), why they were flagged (overlap or contradiction), what each option changes, and what happens if it stays undecided. Then ask a single question with the recommended option first, labelled "(Recommended)", the reason for the recommendation being in the message text:

- **Overlap** — options: *Extend {vN}* (Recommended when the drafted criterion restates or extends the existing one), *Create anyway*, *Drop the drafted criterion*.
- **Contradiction** — options: *Keep the existing requirement* (rewrite or drop the drafted criterion), *Keep the drafted requirement* (note that the existing spec needs a change), *Create anyway*.

Act on the answer:

- **Extend {vN}:** amend the existing spec file (add or adjust the acceptance criterion, add a Changelog line) and its section in `specs/README.md` (add tasks for the new work, never check boxes, and keep the Quick Status progress count equal to the real task count), then remove the criterion from the new draft. If no criteria remain in the draft, do not create an empty spec: report that the request was folded into {vN} and stop.
- **Create anyway:** keep the criterion and add a line to the new spec's Technical Notes, `Overlap override ({date}): {drafted criterion} vs {vN} {requirement id}`, and list the override in the report.
- **Drop / keep the existing requirement:** remove or rewrite the drafted criterion to fit the existing one.
- **Keep the drafted requirement (contradiction):** keep it, record the same override line, and say in the report that {vN} must change.
- **No answer, cancel, or `AskUserQuestion` unavailable:** keep the draft, record the finding under the new spec's `## Open Questions` as unresolved, and say so in the report.

1. **Write the file**: Save to `specs/spec-v{N}-{short-name}.md`

   **If spec-guard is enabled and this write (or the README update in the next step) fails**: report to the user that v{N} was reserved on the remote but never used, and that they should run `spec-guard.sh release {N}` if the number should be freed for reuse. Do NOT automatically release it — a failed write could still be retried by the same caller, and auto-releasing would reopen the race spec-guard exists to close.

2. **Update README**: Add the new spec to `specs/README.md`:
   - Add a new `## v{N}: {Name}` section with Phase/Task **checklists** (`- [ ]` items)
   - Count the total number of checklist items (`- [ ]`) you added to the section
   - Get user email: `USER_EMAIL=$(~/.claude/aidev-toolkit/modules/sdd/scripts/user-email.sh get)`
   - Add a Quick Status table row with format: `| v{N} | {Name} | 0/{TASK_COUNT} | ✏️ Draft | {USER_EMAIL} |`
   - **CRITICAL**: The progress count must match the actual number of tasks in the README section
   - **Only `specs/README.md` gets checkboxes** — it is the sole progress tracker

3. **Report back**: Tell the user:
   - Spec was created with version v{N}
   - Filename: `spec-v{N}-{short-name}.md`
   - **Template source**: `Using template: {path} (local | global)` — from the resolution in Step 2
   - Confirm: Quick Status table updated with correct progress (0/{TASK_COUNT})
   - **Security section**: Confirm it was populated (not boilerplate). Summarize in one line what was set for AuthN, AuthZ, and Audit Logging (AP-005).
   - **Architecture principles**: If principles were loaded (Step 0.7), list which ones triggered a task addition/rewrite in Step 4.7 (or "no gaps found" if none did). If principles weren't found, say so.
   - **Nearest specs** (Step 0.8): the one-line result (none close, skipped with the reason, or the specs listed and what was chosen)
   - **Overlap check** (Step 4.8): the one-line "no overlap" result, or each finding (existing spec and requirement, drafted criterion, overlap or contradiction)
   - **Code-state claims** (Step 4.45; AC-5): `Code-state claims: {N} verified, {M} rewritten, {K} flagged unverified`, then one line per rewritten or flagged claim (`original → outcome`) so the user can review before `/sdd-code`. Omit the whole line and the list when N, M and K are all zero (AC-6).
   - **spec-guard**: One line noting whether it's enabled or disabled for this project (from Step 1's check), e.g. `spec-guard: disabled (default) — /sdd-spec --config to view/change`
   - Next steps: Edit the spec file to flesh out details, then run `/sdd-code v{N}`

## Two-File Model

- **Spec file** (`specs/spec-v{N}-*.md`): Design document with YAML frontmatter. Contains Why/What/How as prose and plain bullets. No checkboxes.
- **README** (`specs/README.md`): Progress tracker. Contains `- [ ]` / `- [x]` checklists. This is the single source of truth for what's done.

## Example

If the user runs `/sdd-spec add ability to export classifications to CSV`, create:

- File: `specs/spec-v5-csv-export.md`
- Frontmatter: `version: 5`, `name: csv-export`, `display_name: "CSV Export"`, `status: draft`
- Why: "As a user, I want to export classifications to CSV so that I can analyze data in spreadsheets"
- What: Requirements for CSV export feature (plain bullets)
- How: Phased approach plan (plain bullets, no checkboxes)

---

## Prioritization Flow

Use this flow when user includes `-p` or `--prioritize` flag.

## Step 1: Query Incomplete Specs

Run specs-parse.sh to get all specs:

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/specs-parse.sh status
```

Filter output to only specs with `status = "Draft"` or `status = "In Progress"`. Store these as an array of incomplete specs.

## Step 2: Present Insertion Menu

Display a numbered menu showing incomplete specs plus an "At the end" option:

```text
Where should this spec be inserted?
1) Before v9: Testing & CI
2) Before v10: Spec Prioritize Flag
3) At the end (after v10)

Enter number:
```

Use **AskUserQuestion** to present this menu and get the user's selection.

## Step 3: Calculate Decimal Version

Based on user selection, compute the candidate decimal version from **local** state first (this determines *where* it slots in; spec-guard, when enabled, only arbitrates whether that exact number is free to claim):

**If "At the end" selected:**

- Find highest version number from all specs
- New version = max_version + 1 (e.g., if max is v10, use v11)

**If "Before vN" selected:**

- Find the version immediately before the target (vN-1)
- Calculate decimal version between them
- **Algorithm:**
  - If inserting before v9 and previous is v8: use v8.9
  - If inserting before v10 and previous is v9: use v9.9
  - If gap already has decimals (e.g., v8.1, v8.2 exist between v8 and v9):
    - Find highest decimal in that gap (e.g., v8.2)
    - Use next increment (e.g., v8.3)
  - If all .1-.9 slots are full in a gap, use deeper decimal (e.g., v8.15)

**Special case - inserting before v1:**

- Use v0.9

**Edge case warning:**

- If 9 decimals already exist in a gap (v8.1 through v8.9), warn user and suggest using deeper decimal (v8.15, v8.25, etc.)

**Spec-guard reservation (only if enabled):**

Check spec-guard mode the same way as the Normal Append Flow:

```bash
~/.claude/aidev-toolkit/modules/sdd/scripts/aid-config.sh spec-guard-enabled
```

- **If `false` (default)**: use the candidate decimal version computed above as-is — no change from existing behavior.
- **If `true`**: reserve that exact decimal number on the remote before writing anything:

  ```bash
  ~/.claude/aidev-toolkit/modules/sdd/scripts/spec-guard.sh reserve <N.M>
  ```

  - Exit `0` (`RESERVED`): proceed with `<N.M>` as computed.
  - Exit `2` (`COLLISION`): another contributor already claimed exactly this decimal slot. Recompute the next decimal in the same gap (per the algorithm above, e.g. v8.9 taken → try v8.91 or the next open `.N` slot) and retry `reserve`, bounded to 10 attempts total.
  - Exit `1` (hard failure — unreachable remote, no push access): **stop immediately**, report the error verbatim, and do NOT fall back to using the unreserved decimal version. Do not create a spec file.
  - Retries exhausted: stop and report the error; do not fall back.

## Step 4: Extract Description

- Remove `-p` or `--prioritize` flag from `$ARGUMENTS`
- Remaining text is the spec description
- Create kebab-case short name (lowercase, hyphens, max 30 chars)

## Step 5: Insert README Section

Find all `## v{N}:` section headers in README.

**Algorithm:**

1. Parse all version section headers with their line numbers
2. Sort versions numerically to determine insertion point
3. Insert new section **before** the target version's section
4. Section template:

```markdown
## v{N.M}: {Display Name}

**Spec**: [spec-v{N.M}-{short-name}.md](spec-v{N.M}-{short-name}.md)

### Phase 1: Placeholder

- [ ] Task placeholder

---
```

1. Maintain spacing: blank line before section, `---` separator after

## Step 6: Insert Quick Status Table Row

Now that the README section with tasks exists, update the Quick Status table:

**Algorithm:**

1. Count the total number of checklist items (`- [ ]`) in the section you just created
2. Read `specs/README.md` and locate the Quick Status table (typically lines 9-25)
3. Parse all existing version rows from table
4. Get user email: `USER_EMAIL=$(~/.claude/aidev-toolkit/modules/sdd/scripts/user-email.sh get)`
5. Add new version to list: `| v{N.M} | {Name} | 0/{TASK_COUNT} | ✏️ Draft | {USER_EMAIL} |`
   - **CRITICAL**: Use the actual task count from Step 5, not "0/0"
6. Sort all versions **numerically**: 8 < 8.1 < 8.2 < 8.9 < 9 < 10 < 10.1
   - Use numeric comparison, not string sort
   - Split on dot: compare major, then minor
7. Insert new row at correct sorted position in table
8. Write updated README

## Step 6.5: Check Tasks Against Coding Rules (only if rules loaded in Step 0.6)

Before creating the spec file, check the tasks defined in Step 5 against any loaded coding rules:

- For each task, identify if it would violate any rule
- For any violating task: rewrite it to comply, show user the original + rewrite + rule triggered
- Add a note in the spec's Technical Notes section: "Coding rules applied: [list of rules that triggered rewrites]"
- If no violations: continue silently

## Step 6.6: Check Tasks Against Architecture Principles (only if principles loaded in Step 0.7)

Apply the same check as Step 4.7 in the Normal Append Flow to the tasks defined in Step 5: for each required-severity principle (AP-001, AP-002/AP-007, AP-003, AP-004, AP-006), check the drafted tasks for gaps and patch them directly (add a missing test task, add input-validation/logging tasks, rewrite happy-path-only task descriptions, etc.). Add a note in the spec's Technical Notes section: "Architecture principles applied: [list of principle IDs that triggered additions/rewrites]". If no gaps found, continue silently.

## Step 6.7: Check the Description for Overlap and Contradiction (spec v128)

The `-p` flow drafts no acceptance criteria yet, so run the Step 4.8 index and comparison against the user's description instead: compare what it asks for against the `AC` and `US` lines of the other specs, and resolve each finding with Step 4.9 (extend an existing spec, create anyway, or drop). Record any override in the new spec's Technical Notes. With no findings, say so in one line and continue.

## Step 7: Create Spec File

**Find the template**: Resolve the template path in this order:

1. **Local project**: `specs/TEMPLATE.md` — if present, use it. If it exists but fails to read or is empty/malformed, stop and report an error (do NOT silently fall back to the global template).
2. **Global fallback**: `~/.claude/aidev-toolkit/modules/sdd/templates/TEMPLATE.md` — used only if `specs/TEMPLATE.md` does not exist.

Store the resolved path and its source (`local` or `global`) for the report in Step 8.

Fill in:

- **Frontmatter:**
  - `version: {N.M}` (decimal version, e.g., 8.9 or 10.1)
  - `name: {short-name}` (kebab-case)
  - `display_name: "{Display Name}"`
  - `status: draft`
  - `created: {today's date in YYYY-MM-DD format}`
  - `creator: $USER_EMAIL` and `owner: $USER_EMAIL` (reuse `$USER_EMAIL` from Step 6) — leave `developer: ""` empty

- **Related specs (Step 0.8):** add `Related: vN, vM` to Technical Notes for neighbors found in the `related` band, and list in `depends_on` the specs the request builds on
- **Why section:** Use user's description as the primary content, then run the **Verify code-state claims** step (Step 4.45 in the Normal Append Flow) over it before the file is written, so a present-tense claim about existing code is checked or flagged, not asserted
- **What/How sections:** Leave as boilerplate placeholders from template
- **Security section:** Populate it now using the same logic as Step 4.5 in the Normal Append Flow (always required — satisfies AP-005). Do not leave it as template boilerplate; apply the boilerplate-detection warning from Step 4.5 if placeholder text remains.

Save to: `specs/spec-v{N.M}-{short-name}.md`

**If spec-guard is enabled and this write (or the Step 5/6 README updates) fails**: report that v{N.M} was reserved on the remote but never used, and that the user should run `spec-guard.sh release {N.M}` if it should be freed. Do not auto-release (same rationale as the Normal Append Flow).

## Step 8: Report Back

Tell user:

- Spec created with version v{N.M}
- Inserted before v{target} (or "at the end" if appended)
- Filename: `spec-v{N.M}-{short-name}.md`
- **Template source**: `Using template: {path} (local | global)` — from the resolution in Step 7
- Confirm: Quick Status table updated with correct progress (0/{TASK_COUNT})
- **Security section**: Confirm it was populated (not boilerplate). Summarize in one line what was set for AuthN, AuthZ, and Audit Logging (AP-005).
- **Architecture principles**: If principles were loaded (Step 0.7), list which ones triggered a task addition/rewrite in Step 6.6 (or "no gaps found" if none did). If principles weren't found, say so.
- **Nearest specs** (Step 0.8): the one-line result, as in the Normal Append report
- **Code-state claims** (Step 4.45): the summary line and the list of rewritten or flagged claims, as in the Normal Append report; omitted when all counts are zero
- **spec-guard**: One line noting whether it's enabled or disabled for this project (from Step 3's check), e.g. `spec-guard: disabled (default) — /sdd-spec --config to view/change`
- Next steps: Edit the spec file to flesh out What/How sections, then run `/sdd-code v{N.M}`
