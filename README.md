# aidev-toolkit

**AI-powered slash commands & skills for Claude Code that handle the tedious parts of software development — commits, specs, code review, and more.**

Built for developers who use [Claude Code](https://claude.ai/code) and want a consistent, automated SDLC workflow across all their projects.

```bash
gh repo clone jerichoBob/aidev-toolkit-dist ~/.claude/aidev-toolkit && ~/.claude/aidev-toolkit/scripts/install.sh
```

Then open any project in Claude Code and run `/aid` to see what's available.

---

## What You Can Do

**Smart commits in one command**

Instead of manually staging, writing commit messages, bumping versions, and pushing:

```text
/commit-push
```

It analyzes your changes, groups them into logical commits, writes conventional commit messages, bumps the version, updates the changelog, and pushes — all without you writing a single commit message.

**Spec-driven development**

Describe a feature, get a full implementation plan with phases and tasks:

```text
/sdd-spec "add OAuth login with GitHub"
/sdd-code v5
```

Claude creates the spec, then implements it phase by phase with a living checklist in `specs/README.md`. You always know what's done, what's next, and why decisions were made.

**Instant codebase orientation**

Drop into an unfamiliar repo and get oriented in 30 seconds:

```text
/inspect
```

Returns architecture, tech stack, entry points, patterns, and anything you'd want to know before making changes.

**Architecture review**

Check your codebase against security, observability, error handling, and testing principles:

```text
/arch-review
```

Flags issues against documented principles with severity levels and remediation suggestions.

**Gmail triage**

Fetch your inbox via the Gmail API and categorize unread emails by urgency — without leaving Claude Code:

```text
/gmail-digest
```

---

## Install

### macOS

**Requirements:** [Claude Code](https://claude.ai/code), [GitHub CLI](https://cli.github.com/), `git`, `jq`

```bash
gh repo clone jerichoBob/aidev-toolkit-dist ~/.claude/aidev-toolkit
~/.claude/aidev-toolkit/scripts/install.sh
```

<details>
<summary>Other install methods (SSH / HTTPS)</summary>

```bash
# SSH
git clone git@github.com:jerichoBob/aidev-toolkit-dist.git ~/.claude/aidev-toolkit
~/.claude/aidev-toolkit/scripts/install.sh

# HTTPS
git clone https://github.com/jerichoBob/aidev-toolkit-dist.git ~/.claude/aidev-toolkit
~/.claude/aidev-toolkit/scripts/install.sh
```

</details>

### Windows (WSL2 — recommended)

WSL2 runs a full Linux kernel and is the recommended path for Windows users.

**Prerequisites:**

1. Install [WSL2](https://learn.microsoft.com/en-us/windows/wsl/install): `wsl --install` in PowerShell (Admin)
2. Inside WSL2, install dependencies:

   ```bash
   sudo apt-get update && sudo apt-get install -y git jq
   # Install GitHub CLI
   type -p curl >/dev/null || sudo apt-get install -y curl
   curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
     | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
   echo "deb [signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
     | sudo tee /etc/apt/sources.list.d/github-cli.list
   sudo apt-get update && sudo apt-get install -y gh
   gh auth login
   ```

3. Then install aidev-toolkit (same one-liner as macOS):

   ```bash
   gh repo clone jerichoBob/aidev-toolkit-dist ~/.claude/aidev-toolkit
   ~/.claude/aidev-toolkit/scripts/install.sh
   ```

### Windows (Git Bash — secondary)

Git Bash has partial support. Symlink creation requires [Developer Mode](https://learn.microsoft.com/en-us/windows/apps/get-started/enable-your-device-for-development) enabled in Windows Settings.

**Prerequisites:** [Git for Windows](https://git-scm.com/download/win), then in Git Bash:

```bash
winget install jqlang.jq       # jq
winget install --id GitHub.cli # gh CLI (restart Git Bash after)
gh auth login
```

Then run the same installer. The install script will warn you about symlink requirements automatically.

> **macOS-only skills:** `/screenshots` and `/browser-harness` require macOS
> (macOS screenshot paths, Google Chrome via `osascript`). These skills will display a clear
> error message on Linux/Windows rather than silently failing.

The installer symlinks skills to `~/.claude/commands/` and `~/.claude/skills/` so they're available as slash commands in every Claude Code session.

**To update:**

```text
/aid-update
```

---

## Skills

Skills are organized into two tiers: **core** (daily drivers, shown by default in `/aid`) and **extended** (powerful when needed, available via `/aid --all`).

### Dev Workflow

| Command         | What it does                                                    |
| --------------- | --------------------------------------------------------------- |
| `/commit`       | Group changes, write conventional commit messages, bump version |
| `/commit-push`  | Same as `/commit` plus auto-push, tests, and dist publish       |
| `/lint`         | Lint and auto-fix markdown files                                |
| `/gmail-digest` | Fetch Gmail inbox via OAuth and categorize unread emails by urgency |
| `/remember`     | Save a note to persistent memory (project or user scope)        |

### Analysis & Review

| Command        | What it does                                                              |
| -------------- | ------------------------------------------------------------------------- |
| `/inspect`     | Analyze any codebase — identity, architecture, tech stack, patterns       |
| `/arch-review` | Validate codebase against security, observability, and testing principles |

### Spec-Driven Development (SDD)

A full workflow for writing specs before code, tracking implementation phase by phase.

| Command          | What it does                                            |
| ---------------- | ------------------------------------------------------- |
| `/sdd-spec`      | Create a new specification document from a description  |
| `/sdd-specs`     | Show all specs — status, staleness, progress summary    |
| `/sdd-code`      | Walk through the spec's open questions, then implement all remaining tasks end-to-end (`--skip-questions` to skip the walkthrough) |
| `/sdd-init`      | Scaffold a `specs/` directory for a new project         |

### Toolkit Management

| Command         | What it does                        |
| --------------- | ----------------------------------- |
| `/aid`          | Show core commands (daily drivers)  |
| `/aid-update`   | Pull latest updates from GitHub     |
| `/aid-feedback` | Submit feedback or feature requests |

<details>
<summary>Extended skills — available but not shown by default</summary>

Run `/aid --all` to see these in the terminal.

#### Dev Workflow

| Command              | What it does                                                              |
| -------------------- | ------------------------------------------------------------------------- |
| `/test-run`          | Run the full test suite, save a timestamped report                        |
| `/test-status`       | Show results table from the last test run                                 |
| `/code-stats`        | Count lines of code by language                                           |
| `/should-i-trust-it` | Verify a skill file for malicious patterns before installing              |
| `/browser-harness`   | Direct Chrome CDP control — install, connect, and run browser tasks       |
| `/screenshots`       | Load recent macOS screenshots into Claude's context                       |
| `/aws-costs`         | Show AWS spend by service, daily trend, and active resources              |
| `/status-footer`     | Configure the Claude Code status line (dir, branch, ctx%, etc.)           |
| `/analyze-changes`   | Analyze git changes and determine version bump type (support skill)       |
| `/version-bump`      | Bump version and update changelog (support skill)                         |

#### Multi-Agent Coordination

| Command             | What it does                                                                 |
| ------------------- | ---------------------------------------------------------------------------- |
| `/backbone-setup`   | Create or join the shared backbone directory (team git remote, local, or import), offer the session hooks |
| `/backbone-send`    | Send a message to another agent or a topic (secret check and no-ack ping included) |
| `/backbone-inbox`   | See and claim messages addressed to you                                      |
| `/backbone-done`    | Finish a claimed message and archive it                                      |
| `/backbone`         | `status`, `join`, `leave`, `subscribe`, `unsubscribe`, `name`, `update`      |

The backbone is for agents on **different machines** (or other LLM tools); sessions on one machine can use Claude Code's own inter-agent features. The commands come with the toolkit (`modules/backbone/`) and are installed globally by `/aid-update`; no files are copied into your project and no other repo is required. See `modules/backbone/README.md` and `modules/backbone/docs/` for the workflow, git transport and notifier.

#### Chat

| Command | What it does |
| ------- | ------------ |
| `/gchat` | Google Chat: `list` spaces, `read` history, `send` a message (asks first by default; `confirm auto` opts out), `setup` |

One-time setup per person: enable the Google Chat API in a Cloud project, save a Desktop OAuth client as `~/.config/aidev/gchat/credentials.json`, then run `! ~/.claude/aidev-toolkit/modules/gchat/scripts/gchat.sh auth`. Run `/aid gchat` for details, including using Chat as the backbone notifier.

#### Analysis & Planning

| Command      | What it does                                                       |
| ------------ | ------------------------------------------------------------------ |
| `/deal-desk` | Deal qualification and risk assessment from project documents      |
| `/sdlc-plan` | Parse RFQ/RFP/PRD/SOW documents into a phased implementation plan |

#### Spec-Driven Development (SDD)

| Command               | What it does                                                    |
| --------------------- | --------------------------------------------------------------- |
| `/sdd-next`           | Show the next unimplemented task across all specs               |
| `/sdd-next-phase`     | Show all tasks in the current phase                             |
| `/sdd-code-phase`     | Implement all tasks in the current phase                        |
| `/sdd-spec-prioritize`| Recommend top N specs to focus on next                          |
| `/sdd-spec-loop`      | Build eligible specs in turn until the queue, pass limit or budget runs out |
| `/sdd-spec-status`    | Show phase-by-phase progress for a specific spec                |
| `/sdd-spec-owner`     | Set or unset spec owner                                         |
| `/sdd-spec-tagging`   | Commit tagging convention reference                             |
| `/sdd-specs-archive`  | Move completed specs to specs/completed/ to declutter           |
| `/sdd-specs-doctor`   | Migrate spec files to YAML frontmatter format                   |
| `/sdd-specs-update`   | Sync project with SDD infrastructure                            |

#### Toolkit Management

| Command         | What it does                             |
| --------------- | ---------------------------------------- |
| `/aid-login`    | Authenticate via browser-based GitHub OAuth (private beta: access list required) |
| `/docs-update`  | Update README.md and CLAUDE.md           |

</details>

---

## How It Works

Skills are markdown files. Each file contains frontmatter (name, description, allowed tools) and a set of instructions Claude follows when you invoke the command.

```text
~/.claude/
├── commands/
│   ├── commit.md -> ../aidev-toolkit/skills/commit.md
│   ├── inspect.md -> ../aidev-toolkit/skills/inspect.md
│   └── ...
└── aidev-toolkit/          ← git clone of this repo
    ├── skills/             ← core skill files
    ├── modules/sdd/        ← Spec-Driven Development module
    └── modules/backbone/   ← agent message bus (scripts, skills, types, docs, templates)
```

Because skills are just text files, they're readable, forkable, and customizable. You can modify any skill to change how it behaves, or create new ones. The `install.sh` script symlinks them so updates via `/aid-update` propagate instantly.

---

## Architecture Principles

The `/arch-review` command evaluates codebases against these principles:

| ID     | Principle                  | Focus                                                  |
| ------ | -------------------------- | ------------------------------------------------------ |
| AP-001 | Security by Default        | Input validation, secrets, auth, injection prevention  |
| AP-002 | Observable Systems         | Structured logging, correlation IDs, health endpoints  |
| AP-003 | Intentional Error Handling | No silent failures, consistent error responses         |
| AP-004 | Test Critical Paths        | Critical path coverage, testable architecture          |

Full definitions in `architecture-principles/`.

---

## Global Guidance

`templates/global-claude.md` carries two pieces of guidance for `~/.claude/CLAUDE.md`:

- **Blockers and paths** (v129): when you have a known goal, every list of blockers is followed by the paths that reach it (what it takes, who does it, how long, a recommendation and a first step), and no path is invented when none exists.
- **Working With Teams and Deploys** (v130), its own section of three rules:
  - drafts for other people are written in your voice, without crediting the assistant (ask for a disclosure and you get one);
  - before choosing a tool for a recurring task, the assistant searches your scripts and `git log` for how earlier work did it and uses that tool unless there is a stated reason not to;
  - when a change ships database migrations that are applied by hand, the assistant says so and asks before any push that triggers an automatic deploy.

- **Fresh install**: the installer copies the template, so both are already there.
- **Existing `~/.claude/CLAUDE.md`**: your file is never overwritten. Each rule is offered once on its own: on a terminal the installer asks, and `/aid-update` asks through Claude Code, one question per rule. The answer is recorded per rule (`~/.config/aidev/guidance-offered` for blockers, `guidance-offered-teams-deploys` for the new section), so someone who already answered the first is asked only about the second. Without a terminal the installer prints a one-line hint. Add everything any time with `~/.claude/aidev-toolkit/scripts/offer-global-guidance.sh --append`, or one rule with `--append blockers` or `--append teams-deploys`.
- Every append writes an audit line, with the rule name, to `~/.config/aidev/guidance-audit.log`. Repeat runs never duplicate a rule or touch your own edits.

---

## Clean Install / Uninstall

```bash
# Fresh reinstall (removes and reinstalls toolkit only — leaves CLAUDE.md, settings.json untouched)
~/.claude/aidev-toolkit/scripts/clean-install.sh

# Remove toolkit
~/.claude/aidev-toolkit/scripts/uninstall.sh
```

---

## Version

0.121.0

### Release Notes

#### v0.121.0 (2026-12-02) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): work-order-aware spec creation and prioritization. `work_order:` frontmatter (`future` or `WO-<n>`) keeps specs outside the current work order out of `/sdd-spec-prioritize` ranking, listed in their own section; `--include-out-of-scope` overrides. No work-order file means no change (v126)
- feat(install): skills are discovered by glob instead of hardcoded arrays, the installed set is tracked in `.installed-skills`, uninstall reads it, and each install/removal writes an audit line; a failed copy is a hard failure (v125)
- fix(clean-install): clone the dist repo
- docs(browser-harness): paste workaround for rich editors that ignore `insertText`
- test: opt-in live behavior tests (`AIDEV_LIVE_TESTS=1`) and a login check script
- docs(specs): v125 at 9/15, v126 at 8/15

#### v0.120.0 (2026-12-01) — author: robert.w.seaton.jr@gmail.com

- feat(sdd-spec): `/sdd-spec` checks present-tense claims about existing code before writing them. New Step 4.45 runs `spec-claim-check.py` over the drafted Why/Context: a claim that names a file or symbol is confirmed, rewritten from the source, or flagged "**Unverified assumption:**" when the file or symbol is missing or the claim spans the whole system; no claims means no output and no report line (v117)
- feat(guidance): the global template gains an "Installed Toolkit Commands Are Global" section telling Claude to propose `/aid-feedback` instead of editing installed commands and skills. Delivery to existing installs is still an open question in the spec (v123)
- docs(specs): v117 at 13 of 14 (the issue close remains) and v123 at 3 of 11 (the delivery mechanism, its tests and the issue close are parked)
- chore: add session handoff

#### v0.119.0 (2026-11-30) — author: robert.w.seaton.jr@gmail.com

- feat(guidance): the global template gains a "Working With Teams and Deploys" section: drafts for other people are written in the user's voice, a recurring task uses the tool earlier work used (scripts and `git log` first), and hand-applied migrations are announced with a question before an auto-deploying push (v130)
- feat(guidance): existing `~/.claude/CLAUDE.md` files are offered each rule once on its own; the answer is recorded per rule, so anyone who already answered the blockers rule is asked only about the new section. `offer-global-guidance.sh` gains `--list` and per-rule `--append <id>` / `--decline <id>`, and `/aid-update` asks one question per waiting rule (v130)
- docs(specs): v130 at 7 of 9 (manual verification and the issue close remain)

#### v0.118.0 (2026-11-30) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `/sdd-spec` shows the five nearest existing specs before it drafts or takes a version number, and offers to extend one that scores 0.25 or more instead of creating a new spec; weaker matches are linked as `Related:` (v128)
- feat(sdd): `/sdd-specs-overlap` reports how much a project's specs overlap (pair counts, top pairs, clusters, overlap by category) or finds the specs nearest to an idea; `spec-neighbors.py` works in any project that uses `/sdd-*` and reads that project's own `specs/` (v128)
- feat(spec-loop): the gate classifier gates actions, not subject words: an authoring task such as drafting a rule about migrations is buildable, `reuse`/`capture`/`resolve`/`grep`/`scan`/`flag` are build verbs, and bare `confirm` no longer gates; real gates and unknown tasks stay gated, and each classification logs the rule that decided it (v141)
- docs(specs): v141 complete and archived, v128 at 16 of 18 (manual verification and the issue close remain), v130 tasks unblocked

#### v0.117.0 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `/sdd-spec` resolves each overlap or contradiction it finds one question at a time (extend the existing spec, create anyway, or drop; keep the existing or the new requirement for a contradiction), records overrides in the new spec and the report, and runs the same check in the `-p` flow; no findings means no prompt (v128)

#### v0.116.3 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- docs(specs): decision recorded 2026-11-28 (v136): the installer does not add the destructive-command guard hook; users who want it add the settings entry by hand (see `docs/destructive-command-guard.md`). An existing toolkit guard entry is left alone by `/aid-update` and removed only by uninstall

#### v0.116.2 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- docs(specs): v133 (statusline lock-free git, guard heredoc fix) verified on the installed copy; issue #34 closes with the post-push step

#### v0.116.1 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- feat(commit-push): after the post-push step closes a finished spec's issue, it also archives completed specs in the same pass and commits the result (v140)

#### v0.116.0 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- docs(sdd): `docs/leftover-walk-snippet.md` is a reusable block for any command that ends with open items, with the audit of every toolkit command (only `/sdd-code`, `/sdd-spec-loop` and `/sdd-spec` qualify; the first two already comply) (v121)

#### v0.115.3 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- docs(specs): v140 (the issue-close step) complete after its first live run and archived

#### v0.115.2 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- docs(specs): the new issue-close step closed issues #27 and #25 on its first live run (repeat run changed nothing); v120 and v124 archived

#### v0.115.1 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- docs(specs): v120 and v124 are finished except closing their GitHub issues (#27, #25), which the new post-push step closes; v121's test run and install check are confirmed

#### v0.115.0 (2026-11-28) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): a finished spec closes its linked GitHub issue: `/sdd-code` runs `close-spec-issues.sh --apply` after the archive step and `/commit-push` runs it again after the push; it closes only when every task is checked, the work is committed and pushed and the issue is open, is idempotent, writes an audit line, and `--no-close` opts out (v140)
- docs(specs): v140 added; manual verification of a real close remains

#### v0.114.2 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- docs(specs): v129 (global guidance) complete, 10 of 10: the manual `/aid-update` check passed and issue #33 is closed

#### v0.114.1 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- fix(guidance): `offer-global-guidance.sh --pending` exits 1 when there is nothing to offer (no `CLAUDE.md`, rule already present, or already asked), so `/aid-update` never asks a pointless question (v129)

#### v0.114.0 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- feat(guidance): existing `~/.claude/CLAUDE.md` files are offered the blockers-to-paths rule once and never overwritten; `/aid-update` asks through `AskUserQuestion`, `offer-global-guidance.sh --append` adds it any time, and appends are audited (v129)
- docs(specs): v129 wording reviewed (8/10); the manual `/aid-update` check and closing issue #33 remain

#### v0.113.3 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- docs(specs): archive completed v137 spec-loop spec to `specs/completed/` and fix its README link; add session handoffs

#### v0.113.2 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `/sdd-code` archives completed specs to `specs/completed/` automatically once the spec is complete and its tests pass (it calls `archive-complete-specs.sh --apply`); `--no-archive` opts out; the spec loop inherits it

#### v0.113.1 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- docs(specs): v137 (spec loop) complete: 11 of 11 tasks, after the first real run in grostak-v2

#### v0.113.0 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `/sdd-spec-loop --commit` and `--no-commit` choose per run whether a passing pass is committed through `/commit-push` (default: `allow_commit` in config); the categories file created by the roi analysis is committed with the pass and reported in one line (v137, v139)
- fix(sdd): the spec-loop gate classifier no longer gates build tasks that merely say "confirm" ("Confirm gate", "confirm it passes"); manual verification and `/aid-update` still gate; "restructure" is a build verb
- feat(sdd): `/sdd-code` walks leftover open items one per turn after its summary, with a plain-language message and a recommended option first (v121)
- feat(auth): `/aid-login` prints a private-beta notice with the request-access link before the browser opens; installer hints, skill and docs say access is allowlisted (v120)
- feat(continue): `/continue` states it is a sanctioned continuation, shows its plan and waits for confirmation before acting (v124)
- feat(guidance): the global template tells Claude to follow every list of blockers with the paths that reach the goal (v129; delivery to existing `CLAUDE.md` files is decided: offer to append, not yet built)

#### v0.112.5 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- docs(specs): v139 complete and archived; `specs/spec-categories.md` now covers all 139 specs in 12 product-manager categories (reviewed); v14's example link no longer fails link verification, so `archive-complete-specs.sh --apply` exits 0

#### v0.112.4 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): the `/sdd-spec-loop` category analysis calls shipped scripts: `spec-digest.py` (one line per spec) and `spec-categories-render.py` (renders `specs/spec-categories.md` from a grouping JSON, keeps existing Values, refuses to write unless every spec is listed exactly once) (v139)
- test(sdd): `tests/test-spec-loop-categories.sh` grows to 44 checks

#### v0.112.3 (2026-11-27) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `spec-loop-queue.py --check-categories` reports `missing`, `fresh` or `stale` for `specs/spec-categories.md` (unlisted and dangling specs, completed specs included); `/sdd-spec-loop --priority roi` re-analyzes all specs as a product manager when it is not fresh, keeping edited Values (v139)
- test(sdd): `tests/test-spec-loop-categories.sh` with committed fixtures (23 checks)

#### v0.112.2 (2026-11-26) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `spec-loop-queue.py` prints each spec's roi as value (source) over cost (buildable plus gated tasks) with gate kinds; JSON adds `cost`, `buildable`, `gate_kinds`, `value_source` (v137)
- docs(specs): new draft v139 (product-manager category analysis kept current in `specs/spec-categories.md`); v137 dry runs recorded as reviewed

#### v0.112.1 (2026-11-26) — author: robert.w.seaton.jr@gmail.com

- chore(specs): archived v118, v122 and v138 with `archive-complete-specs.sh`; repaired 89 dead spec links in `specs/README.md` (86 rewritten to `completed/`, 3 repointed to renamed `hsl-*` files); one pre-existing dead link in archived v14 left reported [`8f5e3ed`]

#### v0.112.0 (2026-11-26) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `specs-parse.sh` supports layer-suffix spec versions (`## v68-api` / `## v68-ui`): suffix-aware headers, file lookup and `UNLINKED_SPECS`; ambiguous matches error instead of a silent first pick; unsuffixed output unchanged (v118, dist issue #20)
- feat(sdd): `/sdd-specs-archive` calls the new `archive-complete-specs.sh` (list, move, link repair) instead of re-deriving the steps each run; the installer marks it executable and allow-lists it; "deterministic steps ship as scripts" convention added (v138)
- docs(specs): v118, v122 and v138 marked complete; parked-question decisions recorded

#### v0.111.0 (2026-11-26) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `/sdd-specs-archive` rewrites and verifies markdown links to moved specs via new `fix-spec-links.sh` (fix/verify, anchors kept, idempotent, root-escape guard); v122, dist issue #28 [`1c77ee9`]
- fix(sdd): `/sdd-spec-loop` classifier no longer gates code tasks containing "when present" and recognizes extract/build/generate/compute/convert/split/merge/validate/check as build verbs [`bc569c3`]
- chore: project `.aid/config.yaml` sets the loop's `test_command` to clear `GH_TOKEN` for the test run only [`9f9552e`]

#### v0.110.1 (2026-11-26) — author: robert.w.seaton.jr@gmail.com

- chore(sdd): `/sdd-spec-loop` run data goes to gitignored `.claude/tmp/spec-loop/`; parked answers are recorded in the spec; disposable-output convention added to CLAUDE.md [`39e0106`]

#### v0.110.0 (2026-11-26) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `/sdd-spec` checks drafted criteria for overlap and contradiction against open and completed specs; new `specs-parse.sh requirements` index (v128; interactive resolution still parked) [`e2477be`]
- fix(sdd): `/sdd-spec-loop --priority roi` weighs gated tasks heavily (`gated_cost`, default 2.0) so gate-heavy specs no longer rank first [`fdc31be`]

#### v0.109.1 (2026-11-26) — author: robert.w.seaton.jr@gmail.com

- docs(sdd): show `--priority` in the `/sdd-spec-loop` argument hint and help [`c83919b`]

#### v0.109.0 (2026-11-25) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): add priority strategies to `/sdd-spec-loop` (`--priority` oldest, newest, fewest-gated, roi, work-order; roi values specs by `value:` or category in `specs/spec-categories.md`) [`2feb564`]

#### v0.108.0 (2026-11-25) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): `/sdd-spec-loop` — build eligible specs until the queue, pass limit or token budget runs out; queue, budget meter and gate classifier scripts; v137 phases 0-4 (first real runs pending)

#### v0.107.2 (2026-11-23) — author: robert.w.seaton.jr@gmail.com

- fix(uninstall): remove toolkit guard hook entry from settings.json; answer v136 open questions [`6d66523`]
- chore(specs): archive completed spec v103 to specs/completed/ [`084c0e3`]

#### v0.107.1 (2026-11-17) — author: robert.w.seaton.jr@gmail.com

- docs: add safety-rules-most-restrictive-wins principle to philosophy [`08da9b5`]
- chore: add session handoffs [`d7367e0`]

#### v0.107.0 (2026-11-17) — author: robert.w.seaton.jr@gmail.com

- fix(statusline,guard): v133 lock-free status line + heredoc text; v136 stop installing guard hook [`4162d76`]

#### v0.106.6 (2026-11-17) — author: robert.w.seaton.jr@gmail.com

- docs: add repo-holds-whole-story and connected-sources principles to philosophy [`8e6618e`]

#### v0.106.5 (2026-11-16) — author: robert.w.seaton.jr@gmail.com

- docs: add aidev-toolkit philosophy draft (stable-but-evolving, tool-enforced principles) [`2dc9c49`]

#### v0.106.4 (2026-11-16) — author: robert.w.seaton.jr@gmail.com

- docs: move AI-dev patterns starting-point doc to data/ and update references [`cd0d480`]
- docs: add AI-dev patterns session deck and generator script [`69784aa`]

#### v0.106.3 (2026-11-11) — author: robert.w.seaton.jr@gmail.com

- docs(specs): add specs v131-v135 (handoff auto-offer, browser-harness paste, guard fixes, AI-dev patterns) [`c04a196`]
- chore: add guard heredoc repro, feedback data and handoff [`f26a75d`]

#### v0.106.2 (2026-11-09) — author: robert.w.seaton.jr@gmail.com

- docs: add specs v125-v130 and update v121 for project-local commands [`12968d6`]
- chore: add feedback-ingest data/scripts, arch-review output and handoffs [`f727f6a`]

#### v0.106.1 (2026-10-19) — author: robert.w.seaton.jr@gmail.com

- docs: mark spec v103 (sdd-spec vertical slicing) complete, 13/13 [`9962ad6`]
- test: add v103 slicing-check verification fixtures [`80db646`]

#### v0.106.0 (2026-10-19) — author: robert.w.seaton.jr@gmail.com

- feat: /aid-update shows a readable what's-new changelog (date, version, change summaries) instead of `chore: publish` commits [`19252ca`]

#### v0.105.4 (2026-10-19) — author: robert.w.seaton.jr@gmail.com

- fix: sdd-code checks task boxes immediately so progress survives restarts [`5b840d3`]
- docs: add specs v120-v124 to README and spec files [`0194c94`]

#### v0.105.3 (2026-10-18) — author: robert.w.seaton.jr@gmail.com

- chore: untrack gchat `__pycache__` bytecode (already gitignored)

#### v0.105.2 (2026-10-18) — author: robert.w.seaton.jr@gmail.com

- fix(publish-dist): clear stale files from the dist clone before copying, so leftovers from old publishes (e.g. nested `architecture-principles/architecture-principles/`) no longer persist
- chore: ignore `.claude/settings.local.json`

#### v0.105.1 (2026-10-15) — author: robert.w.seaton.jr@gmail.com

- feat(statusline): upstream update check refreshes every 5 minutes instead of hourly
- docs(aid-update): recent-changes log hides `chore: bump version` commits

#### v0.105.0 (2026-10-13) — author: robert.w.seaton.jr@gmail.com

- feat(statusline): ctx bar and percentage blend smoothly from green (0%) through yellow (20%) to red (40%+) instead of stepping; the percentage is colored from actual usage

#### v0.104.2 (2026-10-13) — author: robert.w.seaton.jr@gmail.com

- test(statusline): `test-statusline-aid-version.sh` drops the stale 10s pulse checks (the up-to-date state is plain gray) and checks the color directly before `aid:`

#### v0.104.1 (2026-10-13) — author: robert.w.seaton.jr@gmail.com

- feat(statusline): when an update is available, the current `aid:` version stays white, `⬆` is cyan, and the new version pulses gold

#### v0.104.0 (2026-10-12) — author: robert.w.seaton.jr@gmail.com

- feat(guard): `scripts/guard-destructive-commands.py` is installed as a `PreToolUse` Bash hook and blocks `rm` (every spelling), `find -delete`, `shred`, `git clean -f`, `git reset --hard`, `git push --force`, `dd of=`, and scripted deletes. A blocked `rm` lists the files it would have removed. `AIDEV_DESTRUCTIVE_GUARD=off` in the environment Claude Code starts with turns it off. See [docs/destructive-command-guard.md](docs/destructive-command-guard.md)
- feat(rm-review): optional `modules/rm-review/` mod shows the files from a blocked `rm` in a side panel with Move to Trash buttons (macOS)
- feat(backbone): standalone agent message bus with no sibling repo (`modules/backbone/`)
- feat(sdd): vertical-slicing check for `/sdd-spec` (`modules/sdd/scripts/slicing-check.sh`)

#### v0.103.1 (2026-10-12) — author: robert.w.seaton.jr@gmail.com

- fix(statusline): the ctx percentage now takes the hue of the last lit bar cell, so the bar and the number always agree (previously the number used the old green/yellow/red bands)

#### v0.103.0 (2026-10-12) — author: robert.w.seaton.jr@gmail.com

- feat(statusline): ctx shows a 10-cell green→yellow→red bar plus the percentage; `aid:` pulses gold with a `⬆<latest>` marker when a newer toolkit version is upstream (hourly background `git fetch`, cached in `~/.claude/.aid-latest-version`, never blocks a redraw)
- feat(statusline): add `scripts/preview-statusline.sh` (previews the bar and the pulse without touching `~/.claude`) and `tests/test-statusline-bar-and-update.sh`

#### v0.102.1 (2026-10-08) — author: robert.w.seaton.jr@gmail.com

- docs: add `/aid gchat` help with one-time setup, the `confirm` setting and backbone notifier wiring; document `--skip-questions`, `--no-stats` and the Open Questions walkthrough under `/aid sdd-code`; add `/gchat` and `/sdd-code` rows to the README; add `modules/gchat/README.md`

#### v0.102.0 (2026-10-08) — author: robert.w.seaton.jr@gmail.com

- feat(gchat): add `modules/gchat/` — `/gchat` skill (list, read, send, setup) ported from a project-local skill and made generic: per-user OAuth credentials/token in `~/.config/aidev/gchat/` (`GCHAT_CONFIG_DIR` overrides), run through `gchat.sh` (uv or python3), no project or org wording. Sends ask for confirmation by default; `gchat.sh confirm auto` opts out (per user, `confirm=` in `~/.config/aidev/gchat/config`).
- feat(gchat): `gchat-notify.sh` is a backbone notifier — set `notify_command=` in the machine-local `backbone.config` and use `spaces/...` roster notify targets (target validated before sending)
- test(gchat): add `tests/test-gchat.sh` (wrapper, notifier validation, backbone-notify integration; live Chat calls blocked without OAuth)

#### v0.101.0 (2026-10-08) — author: robert.w.seaton.jr@gmail.com

- feat(backbone): add `modules/backbone/` — a standalone message bus for agents on different machines (or other LLM tools): 15 scripts, 5 skills, message types, docs and templates, installed once by `install.sh` and called by absolute path under `~/.claude/aidev-toolkit/modules/backbone/`; nothing is copied into projects and no sibling repo is needed. The state directory (messages, presence, roster) is found via `$BACKBONE_DIR`, `~/.config/aidev-backbone/dir`, or `~/.config/aidev-backbone/bus`; `/backbone-setup` creates it, clones a team remote into it, or imports an older checkout. Commands are now `/backbone-setup`, `/backbone-send`, `/backbone-inbox`, `/backbone-done` and `/backbone` (status, join, leave, subscribe, unsubscribe, name, update); the old per-project command names (`/backbone-publish`, `-complete`, `-join`, `-leave`, `-roster`, `-subscribe`, `-unsubscribe`, `-update`) are not ported. `backbone-setup` moved from `skills/` into the module and no longer copies files. Session hooks are added per project with `backbone-install-hooks.sh` (asks first). State (messages, presence, roster) stays in the agent-backbone repo.
- test(backbone): add `tests/test-backbone-{git-transport,presence,commands,standalone}.sh` (real git, no mocks), including a scratch-`HOME` install check and two machines exchanging a message through a shared remote

#### v0.100.0 (2026-10-07) — author: robert.w.seaton.jr@gmail.com

- feat(sdd-code): walk through spec open questions one at a time before coding [`73b0882`]
- docs(specs): archive completed v119 [`4f6eb6e`]

#### v0.99.1 (2026-10-07) — author: robert.w.seaton.jr@gmail.com

- docs: mark v119 complete (12/12) [`6bfe521`]
- chore: add chrome-history-search script [`e4a2806`]

#### v0.99.0 (2026-10-07) — author: robert.w.seaton.jr@gmail.com

- feat: /sdd-spec-prioritize ranks by ROI by default [`b62206f`]
- feat: /browser-harness reuses a matching open tab before opening a new one [`c2bfc95`]
- docs: v119 progress 10/12; archive completed v30 and v102 [`db1fd8f`]

#### v0.98.3 (2026-10-07) — author: robert.w.seaton.jr@gmail.com

- fix: specs-parse.sh counts only top-level checkboxes [`489678c`]
- docs: mark v102 complete, add v119 browser-harness tab reuse [`99abe57`]

#### v0.98.2 (2026-10-01) — author: robert.w.seaton.jr@gmail.com

- docs: v30 fathom — close out last task, mark complete [`150b51a`]

#### v0.98.1 (2026-10-01) — author: robert.w.seaton.jr@gmail.com

- docs: v30 fathom — mark deploy and validation tasks complete [`32086f5`]
- docs: archive v114 and v115 to specs/completed/ [`cc90fe3`]
- docs: mark v115 complete — issue #23 auto-closed on push [`696767c`]
- feat: make /handoff --save the default, invert to --no-save [`f77c8ad`]
- fix: remove colon from handoff.md frontmatter description [`195347d`]

#### v0.98.0 (2026-09-30) — author: robert.w.seaton.jr@gmail.com

- feat(skills): add `/continue` skill (spec v115) — resumes work from the most recent (or explicitly named) `/handoff --save` briefing in `.claude/handoffs/` or `~/.claude/handoffs/`, validating any filename argument against real candidates to reject path traversal; wired into `install.sh`, `docs/aid-help.md`, and `skills/handoff.md`; covered by `tests/test-continue.sh`

#### v0.97.0 (2026-09-18) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): wire architecture principles into `/sdd-spec` and `/sdd-code` — both load `architecture-principles/*.md` (local project dir, falling back to the globally-installed toolkit) alongside `coding-rules.md`; `/sdd-spec` checks drafted tasks against required principles and patches gaps before writing the spec, ties the Security section explicitly to AP-005; `/sdd-code` applies principles per-task during implementation and points to `/arch-review` for a full audit after the spec completes

#### v0.96.0 (2026-09-18) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): add `--config` switch to `/sdd-spec` for spec-guard visibility — `/sdd-spec --config` shows current status (default vs. set), `/sdd-spec --config spec-guard=true|false` sets it via new `aid-config.sh set` command (creates `.aid/config.yaml` seeded from the `.example` if needed); spec-creation reports now surface current spec-guard state

#### v0.95.0 (2026-09-18) — author: robert.w.seaton.jr@gmail.com

- feat(sdd): add spec-guard mode — opt-in via `.aid/config.yaml` (`spec-guard: true`), `/sdd-spec` reserves spec numbers (including decimal `-p`/`--prioritize` versions) through an atomic git-ref reservation on the remote so concurrent contributors never collide; new `modules/sdd/scripts/aid-config.sh` and `modules/sdd/scripts/spec-guard.sh` (`next-number`/`reserve`/`release`/`claim`), fails loudly with no local-numbering fallback if the remote is unreachable (spec-v114)

#### v0.94.1 (2026-09-17) — author: robert.w.seaton.jr@gmail.com

- docs(specs): draft spec-v114 — spec-guard remote-arbitrated numbering for `/sdd-spec` in multi-dev repos, opt-in via `.aid/config.yaml`

#### v0.94.0 (2026-09-02) — author: robert.w.seaton.jr@gmail.com

- feat(version-bump): attribute CHANGELOG release headers with the triggering author's email — resolves via `user-email.sh get`, falls back to `git config user.email`, omits the suffix when neither is available; older entries left untouched (spec-v112)

#### v0.93.0 (2026-09-02)

- feat(sdd): add `creator`/`owner`/`developer` frontmatter fields to spec files — `creator`/`owner` set at creation, `developer` set at claim time via `/sdd-spec` checkout; new `specs-parse.sh spec-roles <version>` subcommand; `/sdd-specs --deep` surfaces role divergence (spec-v111)

#### v0.92.2 (2026-08-26)

- chore(specs): archive 7 completed specs (v84, v89, v98, v99, v107, v108, v109) to `specs/completed/`

#### v0.92.1 (2026-08-26)

- fix(token-tracker): detect byte-identical before/after snapshots in `token-tracker.sh delta` and signal a `STALE` sentinel with nonzero exit instead of a fabricated `0 0 0`; `/sdd-code` now skips `task-meta` insertion on that signal instead of writing false zero metrics (spec-v109)

#### v0.92.0 (2026-08-26)

- feat(sdd-spec-prioritize): weight milestone/critical-path progress over raw feasibility — opt-in `## Milestones` section, on-path/off-path ranking, and blocker-detection surfacing (spec-v107)

#### v0.91.1 (2026-08-26)

- perf: reduce mechanical overhead across 6 high-frequency commands (spec-v108) [`07d7f1d`]

#### v0.91.0 (2026-08-26)

- feat(fathom): package `/fathom` skill into the toolkit [`1b205e6`]
- fix(publish-dist): stop doubling `-dist` suffix in generated README URLs [`a54930d`]
- docs: add spec v108 — Command Performance Optimization [`2ca150d`]

#### v0.90.0 (2026-08-15)

- feat(sdd): document separate Claude Code vs. runtime keys in `modules/sdd/templates/ONBOARDING-TEMPLATE.md`
- chore: add nexAir onboarding docx generation/patch scripts (`.claude/scripts/gen-nexair-onboarding-docx.js`, `.claude/scripts/nexair-docx-add-claude-keys-section.py`)

#### v0.89.0 (2026-08-14)

- feat(sdd-init): scaffold `docs/ONBOARDING.md` from a new generic onboarding runbook template (`modules/sdd/templates/ONBOARDING-TEMPLATE.md`), with skip/`--force` semantics matching `specs/TEMPLATE.md`
- test: add `tests/test-sdd-init-onboarding.sh`
- completes spec-v100 (Onboarding Runbook Template); closes jerichoBob/aidev-toolkit-dist#8

#### v0.88.0 (2026-08-11)

- feat(arch-review): add AP-006 (Supply Chain Integrity) and AP-007 (Runtime-Adjustable Observability) checks — closes the gap where both existed as principle documents but were never loaded or checked by `/arch-review`
- docs: list AP-006 and AP-007 in `docs/aid-help.md` architecture principles reference
- test: add `tests/test-ap007-arch-review.sh`
- completes spec-v84 (AP-007: Runtime-Adjustable Observability Principle)

#### v0.87.1 (2026-07-31)

- fix(sdd-spec): prefer local `specs/TEMPLATE.md` over global fallback [`980d0dc`]
- docs: add spec v100 (onboarding runbook) and v101 (skill folder migration) [`c2d0684`]

#### v0.87.0 (2026-07-26)

- feat(installer): copy skill files instead of symlinks — fixes Ollama and other tools that reject symlinked entries [`328c7cc`]
- feat(gmail-digest): switch to OAuth Gmail API instead of browser scraping [`80d97c8`]
- docs: mark v99 spec complete and add spec document [`4049229`]

#### v0.86.0 (2026-07-23)

- feat: /gmail-digest — switch to OAuth Gmail API instead of browser-harness/Chrome CDP scraping; now cross-platform (spec v98)

#### v0.85.4 (2026-07-23)

- chore: archive completed specs v95-v97 to specs/completed/ [`198bbe4`]

#### v0.85.3 (2026-07-23)

- fix: /aid-login — scripts/auth.sh now explains access-list-style rejections as a private-beta entitlement gate with a link to request access, instead of a bare passthrough error (spec v97)

#### v0.85.2 (2026-07-23)

- fix: /status-footer — hard-requires jq with a fail-fast, actionable install-hint error (brew/winget/apt); statusline-config.json is now actually created with defaults on first run (spec v96)

#### v0.85.1 (2026-07-23)

- fix: /aid-feedback — new issues now filed to jerichoBob/aidev-toolkit-dist (public) instead of the private jerichoBob/aidev-toolkit-dist repo, so dist-only users can submit feedback (spec v95)

#### v0.85.0 (2026-07-22)

- fix: auth.sh — unbound variable/arithmetic crash on Windows/Git Bash (spec v91)
- fix: dist repo README — nonexistent aidev-toolkit-dist-dist repo reference (spec v92)
- fix: install.sh configure_* functions now propagate python3 failures instead of reporting false success (spec v93)
- feat: /screenshots — configurable source directory/pattern via AIDEV_SCREENSHOTS_DIR/AIDEV_SCREENSHOTS_PATTERN (spec v94)

#### v0.84.3 (2026-07-22)

- feat: /aid-feedback ingest now queries both jerichoBob/aidev-toolkit-dist and jerichoBob/aidev-toolkit-dist (v90)

#### v0.84.2 (2026-07-15)

- chore: add doctor-scan.py transcript scanner [`dbda682`]
- docs: trim derivable/stale content from CLAUDE.md [`f21d3df`]

#### v0.84.1 (2026-07-14)

- fix: remove stale sdd-code-phase/sdd-next test checks and dead PRD.md reference [`0dac072`]
- docs: sweep remaining /sdd-code-spec references to /sdd-code [`25d90cc`]

#### v0.84.0 (2026-07-14)

- feat: rename /sdd-code-spec to /sdd-code with deprecation wrapper (spec v88)

#### v0.83.0 (2026-07-14)

- feat: pulse aid_version between dim-gray and bright-white every ~10s [`e7282ad`]

#### v0.82.1 (2026-07-14)

- fix: lower ctx% color thresholds for 1M context window [`865254f`]

#### v0.82.0 (2026-07-14)

- feat: add aid_version statusline component (spec v74) [`2e10e79`]

#### v0.81.0 (2026-07-08)

- feat: add /handoff skill for conversation-to-briefing handoffs [`a2bc3ef`]

#### v0.80.0 (2026-06-11)

- feat: implement markdown lint-on-write (spec v87) [`ea209f3`]
- docs: track spec v87 completion in README [`88d4b10`]

#### v0.79.3 (2026-06-09)

- style: fix MD040 fenced code block language specifiers [`526cc9b`]

#### v0.79.2 (2026-06-09)

- chore: deprecate and remove sdd-code, sdd-code-phase, sdd-next, sdd-next-phase skills [`74cb64f`]

#### v0.79.1 (2026-06-06)

- fix: add backbone-setup to install.sh SKILLS array and aid-help docs [`7259440`]

#### v0.79.0 (2026-06-06)

- feat: add /backbone-setup skill for agent-backbone coordination layer [`41a96a8`]

#### v0.78.1 (2026-06-03)

- fix: /lint now scans .claude/**/*.md (fixes issue #22) [`7d13d96`]
- fix: markdown auto-fixes surfaced by new .claude/ lint coverage [`07c35e8`]

#### v0.78.0 (2026-06-03)

- feat: wire github issue tracking into /aid-feedback ingestion [`9064e90`]
- feat: add v86 spec for /lint .claude/ coverage bug with repro script [`ca47978`]

#### v0.77.0 (2026-06-03)

- feat: add /aid bedrock help topic — Bedrock/AWS routing via settings.json [`v82`]
- feat: add tests/test-aid-bedrock-topic.sh — 10 assertions for Bedrock config fields

#### v0.76.1 (2026-06-03)

- feat: add --detail flag to /sdd-specs for task-level breakdown of open specs [`cbc0c38`]

#### v0.76.0 (2026-06-03)

- feat: enhance /lint with MD040 fix-pattern guidance and self-verification loop (v85) [`9557bb1`]

#### v0.75.0 (2026-05-30)

- fix: quote all YAML-reserved argument-hint values in 15 skill frontmatter files (v77)
- fix: sdlc-plan.md @ character causing strict YAML parser failure in pi
- fix: argument-hint `[...]` values parsed as arrays instead of strings in strict parsers
- feat: add tests/test-yaml-frontmatter.sh — 42 assertions, all skill frontmatter validated
- feat: add AP-007 Runtime-Adjustable Observability architecture principle
- feat: add spec v84 — AP-007 principle + arch-review integration

#### v0.74.0 (2026-05-28)

- feat: add specs v77-v83 — feedback ingestion batch (yaml fix, ac stubs, ready-state, combine-threads, gateway discovery, bedrock docs, architect skill) [`f6fa749`]
- docs: update specs/README.md — add v77-v83 quick status rows and task checklists [`a0e5a03`]

#### v0.73.1 (2026-05-28)

- fix(screenshots): quote path via shell variable in skill instructions to prevent word-splitting on macOS space-named screenshot files [`spec-v76`]
- test: add `tests/test-screenshots-spaces.sh` — spaced paths, missing-file error, multi-space edge case

#### v0.73.0 (2026-05-13)

- feat(arch): add AP-006 supply chain integrity and clarify security principle titles [`354bcb2`]

#### v0.72.1 (2026-05-13)

- feat(specs): add spec-v74 (statusline version) and spec-v75 (toolkit explainer content) [`85e6f9f`]

#### v0.72.0 (2026-05-13)

- feat(telemetry): implement v73 usage telemetry — local log + GitHub issue rollup [`ff11104`]

#### v0.71.6 (2026-05-12)

- fix(gmail-digest): suppress chrome://inspect tab in non-interactive mode; clean traceback from error messages [`53e005f`]

#### v0.71.5 (2026-05-12)

- fix(aid-feedback): exclude already-processed issues from ingestion [`89ed4fb`]
- feat(specs): add spec-v73 for usage telemetry [`d1ffed0`]

#### v0.71.4 (2026-05-12)

- chore(commit-push): remove dist publish step — superseded by GitHub Actions CI [`ef74b76`]

#### v0.71.3 (2026-05-12)

- chore(specs): archive 29 completed spec files to specs/completed/ [`8a5fe8e`]
- fix(ci): add gh auth setup-git for HTTPS push; track .markdownlint.json [`0c0e010`]

#### v0.71.2 (2026-05-12)

- fix(ci): rewrite publish-dist workflow to use PAT + existing publish-dist.sh [`bf59e5f`]
- docs(specs): close v52 and v53 — add external test plan to v52, checkboxes to v53 [`358adb8`]

#### v0.71.1 (2026-05-12)

- fix(install): configure statusLine to point at statusline.sh on install [`a724a05`]
- chore(specs): sync task counts and statuses in README [`1e956b2`]

#### v0.71.0 (2026-05-12)

- feat(v68): arch-review cleanup — security sections for all active specs, integration tests for statusline.sh and uninstall.sh [`9d64461`]
- fix(uninstall): add skills/ symlink cleanup and `return 0` to prevent set-e trap on quiet mode [`9d64461`]
- fix(statusline): correct jq false-handling bug in enabled check [`9d64461`]

#### v0.70.0 (2026-05-12)

- feat(status-footer): add health check, ctx% color legend, fix threshold doc (v71) [`a71c79f`]
- feat(claudemd): add NO EPHEMERAL SCRIPTS rule distribution via install.sh (v70) [`cf89f71`]
- feat(claudemd): add Surface Uncertainty principle to global template (v72) [`c517c60`]
- feat(specs): add spec-v68 — Arch Review Cleanup [`08463b6`]
- fix(sdd-specs-archive): resolve archive/display status mismatch (v69) [`72628e7`]
- fix(tile-image): sanitize tile dir name to remove spaces for Read tool compatibility [`a9101e9`]
- feat(screenshots): dynamic image tiling based on model resolution limits [`69a2d8f`]

#### v0.69.0 (2026-04-29)

- feat(windows-support): implement v63 — cross-platform install, macOS guards, Windows docs [`488b0ad`]
- docs(claude): promote user-level rules into project CLAUDE.md [`c9e1f09`]

#### v0.68.0 (2026-04-29)

- feat(skill-tiers): implement v65 — tier field, /aid core/extended view, README restructure [`e290773`]

#### v0.67.2 (2026-04-29)

- fix(gmail-digest): complete v58 — fix stale daemon, correct arch docs [`4679105`]

#### v0.67.1 (2026-04-29)

- docs(specs): add v66 /miro — CRUD Miro diagrams from Claude Code [`b683a81`]
- feat(gmail-digest): use dedicated Chrome on port 19512 for CDP [`9b2d6fd`]

#### v0.67.0 (2026-04-26)

- feat(specs): add v64 Developer Amplifier and v65 Skill Tiers specs [`55f91f2`]
- docs(specs): add v64 and v65 entries and task checklists to specs/README.md [`877a3de`]
- chore: add VS Code multi-root workspace file [`af7c815`]
- docs(readme): update tagline to mention skills alongside slash commands [`338d81e`]
- fix(readme): add language specifiers to fenced code blocks (MD040) [`96cec79`]

#### v0.66.0 (2026-04-26)

- feat(install): add markdownlint auto-fix PostToolUse hook for all users [`c5c6285`]

#### v0.65.2 (2026-04-26)

- fix(sdd-specs): replace misleading completion % with actionable spec/task counts [`6f6fe12`]

#### v0.65.1 (2026-04-26)

- docs(v62): rewrite README with value-first structure and workflow examples [`de9d08a`]
- docs(specs): add v62 readme-overhaul (complete) and v63 windows-support specs [`14a9597`]

#### v0.65.0 (2026-04-24)

- feat(status-footer): add interactive numbered menu for toggling components [`fdb95ae`]

#### v0.64.0 (2026-04-24)

- feat: add /status-footer skill and statusline.sh script [`7ceded9`]
- feat(commit-push): auto-run tests and dist-publish after push [`394d206`]

#### v0.63.1 (2026-04-24)

- fix(gmail-digest): auto-open Chrome inspect page when CDP not reachable [`c47b080`]

#### v0.63.0 (2026-04-24)

- feat: promote gmail-digest, test-run, test-status to toolkit skills [`61177e3`]

#### v0.62.3 (2026-04-24)

- test(v58): remove vestigial ANTHROPIC_API_KEY test — script has no API dependency [`5c4ea6e`]

#### v0.62.2 (2026-04-24)

- fix(v58): gmail-digest — normalize dedup keys to catch whitespace-variant duplicates [`701512f`]

#### v0.62.1 (2026-04-24)

- fix(v58): gmail-digest — post-scrape date filter and deduplication [`0c7121f`]

#### v0.62.0 (2026-04-24)

- feat(v58): gmail-digest --account email@domain — launch dedicated Chrome per profile [`7059dd2`]

#### v0.61.2 (2026-04-24)

- fix(v58): account list reads Chrome Preferences files — shows all profiles instantly [`63acd78`]

#### v0.61.1 (2026-04-24)

- fix(v58): account list stops on first non-inbox page — no email in title = break [`52b6a5c`]

#### v0.61.0 (2026-04-24)

- feat(v58): gmail-digest — --days/--weeks range, --all read+unread, --account N/list [`fc1ed68`]

#### v0.60.3 (2026-04-24)

- refactor(v58): gmail-digest pure scraper — remove anthropic dep, enrich skill output, clean tests [`1eb55dc`]

#### v0.60.2 (2026-04-24)

- fix(v58): /gmail-digest skill needs no API key — scrape via dry-run, categorize inline [`e365525`]

#### v0.60.1 (2026-04-23)

- test(v58): add gmail-digest integration test suite and update spec progress [`72ff9dc`]

#### v0.60.0 (2026-04-23)

- feat(v58): add gmail-digest.py — daily inbox triage via Claude [`a9c3c68`]

#### v0.59.0 (2026-04-23)

- feat(v61): split /test-run and /test-status — persistent timestamped reports [`efaeccc`]

#### v0.58.0 (2026-04-23)

- feat(v60): complete test coverage phase 2 — all remaining scripts [`ec44623`]

#### v0.57.0 (2026-04-23)

- feat(v32): add Xcode Info.plist validation tests; mark spec complete [`cb732b4`]
- feat(specs): add v60 — test coverage phase 2, remaining script tests [`3e43b68`]
- feat(test-status): add Coverage column sourced from test file comments [`963c4b1`]
- feat: add /test-status project skill to run test suite and display results [`cbb9393`]

#### v0.56.0 (2026-04-23)

- feat(v59): integrate test coverage requirement into development methodology [`fda95f8`]
- feat(v59): add complete test suite with full coverage [`272bfee`]

#### v0.55.0 (2026-04-23)

- feat: add /aid-login skill for GitHub OAuth authentication [`b950dff`]

#### v0.54.2 (2026-04-23)

- feat(v52): mark GitHub OAuth auth spec complete [`58dc8ef`]

#### v0.54.1 (2026-04-23)

- docs: fix markdown formatting in docs-update skill [`109df9d`]

#### v0.54.0 (2026-04-22)

- feat(lint): support directory arguments with recursive glob expansion [`e1bd62f`]

#### v0.53.3 (2026-04-22)

- fix(clean-install): require gh CLI, skip auth if already logged in [`94f1ff9`]

#### v0.53.2 (2026-04-22)

- fix(install): require gh CLI, skip auth if already logged in [`6651cce`]
- fix(uninstall): remove invalid stderr redirect in for loop glob [`246d273`]

#### v0.53.1 (2026-04-22)

- fix(install): prevent credential prompts on new install clone [`0caac95`]

#### v0.53.0 (2026-04-22)

- feat(install): add browser-harness skill to install and fix lint [`9d489fd`]
- feat(specs): add v58 Gmail Morning Digest spec [`54fb15c`]

#### v0.52.4 (2026-04-22)

- fix(publish-dist): prevent docs/docs/ duplication when copying directories [`357c2f8`]
- docs(statusline): update ctx:53% screenshot [`7bdd834`]

#### v0.52.3 (2026-04-22)

- chore(lint): simplify markdownlint config and remove prettier pass [`1a45eda`]
- docs(statusline): replace screenshot with cleaner ctx:53% capture [`d11ea40`]
- docs(statusline): add context window impact explanation and color [`b0ad325`]
- docs(statusline): expand doc — config structure, JSON payload, full command breakdown [`79d6bee`]
- docs(sdd): add Validation Needed status — code done, tests blocked [`5b8431f`]

#### v0.52.2 (2026-04-22)

- chore(specs): sync v52 OAuth auth spec — mark complete, README tasks in sync

#### v0.52.1 (2026-04-21)

- chore(specs): complete v57 install.sh email prompt spec verification

#### v0.52.0 (2026-04-21)

- feat(version-bump): add Xcode Info.plist variable detection and fix [`0c4b9bc`]
- feat(install): interactive email prompt for spec ownership [`dc337a4`]
- docs(sdd-template): add two-file model checkbox convention note [`e8fc2ac`]

#### v0.51.1 (2026-04-21)

- fix(aid-feedback): use GitHub user identity for ingestion gate [`051aad1`]

#### v0.51.0 (2026-04-21)

- feat(v55): security-first SDD — mandatory AuthZ/N and audit logging in every spec [`34744ba`]
- feat(v55): add Security-First SDD spec — AuthZ/N and audit logging baked into every spec [`3506632`]

#### v0.50.1 (2026-04-21)

- feat: add /dist-publish project command for aidev-toolkit-dist publishing [`86f6a6d`]

#### v0.50.0 (2026-04-21)

- feat(auth): complete v52 Phase 4–5 — install hint, aid-help auth docs, logout verified [`0e611a1`]

#### v0.49.5 (2026-04-20)

- fix(specs-parse): sort status output numerically instead of lexicographically [`40f7a5b`]

#### v0.49.4 (2026-04-20)

- docs(specs): mark v54 complete — numeric version sort verified [`4f695d3`]

#### v0.49.3 (2026-04-20)

- fix(sdd-code-spec): remove disable-model-invocation to allow skill chaining [`8e8b37f`]

#### v0.49.2 (2026-04-20)

- fix(sdd): use sort -V in specs-parse.sh for correct spec version ordering [`717c6bd`]
- fix(aid-feedback): bootstrap required labels before issue create or ingest [`d8ea5a5`]
- feat(specs): add v54 — specs-parse.sh numeric version sort [`d90924f`]

#### v0.49.1 (2026-04-19)

- docs: add AWS costs report for 2026-04-19 [`1f8c2c9`]

#### v0.49.0 (2026-04-19)

- feat: add /browser-harness skill for direct Chrome CDP control [`c30a5d3`]
- feat(aws-costs): enrich active resources with Project/Environment/Owner tags [`003aedc`]

#### v0.48.0 (2026-04-18)

- feat(v52): GitHub OAuth auth — Cloudflare Worker, auth.sh CLI, JWT identity in user-email.sh [`8342a82`]
- style: markdownlint/prettier bulk reformat across all docs and skills [`92ce955`]

#### v0.47.0 (2026-04-18)

- feat: add /aws-costs skill — spend by service, daily trend, active resources, multi-profile [`16e1bcd`]

#### v0.46.0 (2026-04-18)

- feat: repo cleanup — remove dead Slack pipeline, stale dist/, personal files, scrub HSL refs [`fd52ced`]
- feat: add /remember skill — register in installer, --user/--project flags, help entry [`99aaab5`]
- feat: enhance /docs-update --deep — spec cross-reference, tech stack & path verification [`b6de1dd`]

#### v0.45.4 (2026-04-18)

- feat: add pre-pull guard to /commit-push — silent skip on unstaged changes [`45b2996`]
- feat: add prettier prose-wrap pass and re-enable MD013 in /lint [`45b2996`]
- feat: scope Bash allowed-tools across 10 SDD skills; add allowed-tools-guide.md [`45b2996`]

#### v0.45.3 (2026-04-18)

- docs: mark specs v28 and v43 complete — sdd-spec-status and sdd-init validation done [`ac13786`]
- docs: add specs v49-v51 — monetization, memory confidence tags, memory relationship index [`8619789`]

### 0.5.0

- Initial project setup from PRD.md
- Add CLAUDE.md for Claude Code guidance

---

Copyright (c) 2025 Parallax Intelligence LLC. All rights reserved.
