# aidev toolkit Help Reference

---

## If `$ARGUMENTS` is empty or blank

<!-- OUTPUT -->

## aidev toolkit v{VERSION}

AI-powered slash commands & skills for Claude Code that automate SDLC busywork
— commits, spec-driven development, architecture review, and more. Skills are
markdown instruction files (not compiled code) that install into `~/.claude/`
and become slash commands in any project. Full architecture writeup:
`~/.claude/aidev-toolkit/docs/architecture-overview.md`.

Skills marked as core — your daily drivers. Run `/aid --all` to see everything.

### Toolkit & Documentation

- `/aid [command]` — Show this help, or help for a specific command
- `/aid-update` — Pull latest updates from GitHub
- `/aid-feedback` — Submit feedback or feature requests

### Analysis & Review

- `/inspect [options]` — Analyze and describe the current codebase
- `/arch-review` — Validate codebase against architecture principles

### Development Tools

- `/commit` — Smart commit with grouping, versioning, changelog
- `/commit-push` — Same as /commit but auto-pushes
- `/lint [target]` — Lint and fix markdown files
- `/gmail-digest [--days N | --weeks N | --account email | --all]` — Scrape Gmail and categorize unread emails by urgency
- `/remember [--user | --project] <content>` — Save knowledge to persistent memory

### Spec-Driven Development (SDD)

- `/sdd-init [--force]` — Scaffold `specs/` directory for a new SDD project
- `/sdd-spec <description>` — Create a new specification document
- `/sdd-specs [--stats] [--deep] [--verify]` — Show specs status and token usage
- `/sdd-code [version] [--skip-questions] [--no-archive] [--no-close]` — Walk through open questions, then implement all remaining tasks in a spec; once the spec is complete and its tests pass, completed specs are archived to `specs/completed/` and the spec's linked GitHub issue is closed (only when everything is checked and pushed; `--no-close` opts out) (formerly `/sdd-code-spec`)

Run `/aid <command>` for detailed help on any command. For Bedrock/model config: `/aid bedrock`

··· and 21 extended skills available. Run `/aid --all` to see everything.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "--all"

<!-- OUTPUT -->

## aidev toolkit v{VERSION}

AI-powered slash commands & skills for Claude Code that automate SDLC busywork
— commits, spec-driven development, architecture review, and more. Skills are
markdown instruction files (not compiled code) that install into `~/.claude/`
and become slash commands in any project. Full architecture writeup:
`~/.claude/aidev-toolkit/docs/architecture-overview.md`.

### Core — Daily Drivers

#### Toolkit & Documentation

- `/aid [command]` — Show this help, or help for a specific command
- `/aid-update` — Pull latest updates from GitHub
- `/aid-feedback` — Submit feedback or feature requests

#### Analysis & Review

- `/inspect [options]` — Analyze and describe the current codebase
- `/arch-review` — Validate codebase against architecture principles

#### Development Tools

- `/commit` — Smart commit with grouping, versioning, changelog
- `/commit-push` — Same as /commit but auto-pushes
- `/lint [target]` — Lint and fix markdown files
- `/gmail-digest [--days N | --weeks N | --account email | --all]` — Scrape Gmail and categorize unread emails by urgency
- `/remember [--user | --project] <content>` — Save knowledge to persistent memory

#### Spec-Driven Development (SDD)

- `/sdd-init [--force]` — Scaffold `specs/` directory for a new SDD project
- `/sdd-spec <description>` — Create a new specification document
- `/sdd-specs [--stats] [--deep] [--verify]` — Show specs status and token usage
- `/sdd-code [version] [--skip-questions]` — Walk through open questions, then implement all remaining tasks in a spec (formerly `/sdd-code-spec`)

---

### Extended — Powerful When Needed

#### Toolkit & Auth

- `/aid-login` — Authenticate via browser-based GitHub OAuth (private beta: your account must be on the access list; request access at the dist repo issue tracker)
- `/docs-update` — Update README.md and CLAUDE.md

#### Analysis & Review

- `/deal-desk` — Deal qualification and risk assessment
- `/sdlc-plan` — Analyze business documents for implementation planning

#### Development Tools

- `/analyze-changes` — Analyze git changes and determine version bump type (support skill)
- `/version-bump` — Bump version and update changelog (support skill)
- `/browser-harness` — Direct Chrome CDP control — install, connect, and run browser tasks (reuses a matching open tab before opening a new one)
- `/code-stats [path]` — Count lines of code
- `/screenshots [N]` — Load recent macOS screenshots into context
- `/should-i-trust-it` — Verify skill safety before installation
- `/backbone-setup [--remote URL] [--import DIR] [--dir DIR] [--check]` — Create or join the shared backbone directory (team git remote, local only, or import an older checkout) and offer the session hooks
- `/backbone-send`, `/backbone-inbox`, `/backbone-done` — Send, read and claim, and finish messages on the backbone
- `/backbone [status|join|leave|subscribe|unsubscribe|name|update]` — Presence, subscriptions and updates
- `/gchat [list|read|send|setup]` — Google Chat: list spaces, read history, send a message (confirms every send); also a backbone notifier
- `/aws-costs [--profile <name>] [--all-profiles]` — Show AWS spend by service, daily trend, and active resources
- `/test-run` — Run the full test suite and save a timestamped report to `tests/results/`
- `/test-status` — Display results table from the last test run (no re-run)
- `/status-footer [on|off] [--show <component>] [--hide <component>]` — Configure the Claude Code status footer
- `/handoff [--task <scope>] [--no-save]` — Compress current conversation into an actionable briefing for a new thread (saved to disk by default)
- `/continue [handoff filename or partial match]` — Resume work from the most recent `/handoff` briefing; states that the session is a continuation, shows its plan, and starts no work until you confirm or change the plan
- `/fathom [list|date|today|external|search|view|transcript|summary|help]` — Browse, search, and read transcripts from Fathom meeting recordings

#### Spec-Driven Development (SDD) — Extended

- `/sdd-spec-prioritize [N] [--milestone] [--include-out-of-scope]` — Recommend top N specs to focus on next; specs outside the current work order are listed in their own section
- `/sdd-spec-status <vN>` — Show phase-by-phase progress for a specific spec
- `/sdd-spec-loop [--dry-run] [--priority STRATEGY] [--max-passes N] [--budget-tokens N | --budget-usd N] [--commit | --no-commit]` — Build eligible specs in turn until the queue, pass limit or budget runs out; gated tasks are parked and asked at the end
- `/sdd-spec-owner <version> [set <email> | unset]` — Set or unset spec owner
- `/sdd-spec-tagging` — Commit tagging convention reference
- `/sdd-specs-doctor [--dry-run]` — Migrate spec files to YAML frontmatter format
- `/sdd-specs-archive [--dry-run]` — Move completed specs to specs/completed/
- `/sdd-specs-overlap [--query TEXT] [--top N] [--threshold N] [--out FILE]` — Show overlapping specs, or the specs nearest to an idea
- `/sdd-specs-update [--force]` — Sync project with SDD infrastructure

Run `/aid <command>` for detailed help on any command. For Bedrock/model config: `/aid bedrock`

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "update"

<!-- OUTPUT -->

The `/aid update` command has been replaced by `/aid-update`.

Run `/aid-update` to pull the latest toolkit updates.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "inspect"

<!-- OUTPUT -->

## `/inspect` — Codebase Inspection

**Usage:** `/inspect [--brief | --deep]`

Analyze the current codebase and provide a structured overview. Think of it as "tell me about yourself" for any codebase.

**Options:**

| Flag        | Description                                            |
| ----------- | ------------------------------------------------------ |
| `--brief`   | Essential info only (name, stack, how to run)          |
| _(default)_ | Standard report with all sections                      |
| `--deep`    | Full analysis including code patterns and domain model |

**Detail Levels:**

- **brief** — Name, stack, install/run/test commands
- **standard** — Identity, architecture, tech stack, dev workflow, conventions, domain
- **deep** — All standard sections + code patterns, dependencies, domain model, architecture decisions, technical debt

**Examples:**

```text
/inspect            Standard overview
/inspect --brief    Quick reference for context switching
/inspect --deep     Deep dive for new team members
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "arch-review"

<!-- OUTPUT -->

## `/arch-review` — Architecture Principles Validation

**Usage:** `/arch-review [options]`

Validate the codebase against aidev toolkit architectural principles and document findings.

**Options:**

| Flag                 | Description                                            |
| -------------------- | ------------------------------------------------------ |
| `--dry-run`          | Report findings without writing to review files        |
| `--principle <id>`   | Check only a specific principle (AP-001, AP-002, etc.) |
| `--fix`              | Attempt to auto-fix simple violations                  |
| `--status`           | Show violation history from previous reviews           |
| `--diff`             | Show new/fixed violations since last review            |
| `--scope <path>`     | Limit review to files under a specific path            |
| `--ignore <pattern>` | Exclude paths or violation IDs (comma-separated)       |
| `--format json`      | Machine-readable JSON output for CI                    |

**Principles Checked:**

| ID     | Name                       | Covers                                          |
| ------ | -------------------------- | ----------------------------------------------- |
| AP-001 | Security by Default        | Input validation, secrets, auth, injection      |
| AP-002 | Observable Systems         | Structured logs, correlation IDs, health checks |
| AP-003 | Intentional Error Handling | No silent failures, consistent errors           |
| AP-004 | Test Critical Paths        | Test coverage, testable architecture            |
| AP-005 | Security-First Spec Design | Mandatory AuthN/AuthZ/audit section in every spec |
| AP-006 | Supply Chain Integrity     | Lockfiles, `npm ci`, dependency vetting, CI secret handling |
| AP-007 | Runtime-Adjustable Observability | Runtime verbosity control, audit trail, `obs_level` logging |

Custom project-level principles can be added in `.aid/principles/` (same YAML frontmatter format).

**Violation Tracking:**

Each violation gets a deterministic ID (e.g., `V-a3f2bc01`) based on principle + location. IDs persist across runs, enabling:

- `--status` to show history and fix progress
- `--diff` to show only new/fixed violations since last review

**Output:**

Console shows pass/fail for each check with violation IDs and details. Results are written as JSON to `.aid/reviews/` (unless `--dry-run`).

**Exit Codes (CI):**

| Code | Meaning                                         |
| ---- | ----------------------------------------------- |
| 0    | Clean — no violations                           |
| 1    | Warnings — only recommended-severity violations |
| 2    | Failures — required-severity violations found   |

**Config File:**

Persistent settings in `.aid/arch-review.yaml`:

```yaml
scope: ["src/"] # Default scope paths
ignore: ["vendor/"] # Default ignore patterns
retention_days: 90 # Auto-prune old reviews
```

**Examples:**

```text
/arch-review                     Full review, write to .aid/reviews/
/arch-review --dry-run           Preview without persisting
/arch-review --principle AP-001  Check only security principle
/arch-review --fix               Attempt auto-fixes where possible
/arch-review --status            Show violation history
/arch-review --diff              Show changes since last review
/arch-review --scope src/        Review only src/ directory
/arch-review --ignore vendor/    Skip vendor directory
/arch-review --format json       CI-friendly JSON output
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "commit"

<!-- OUTPUT -->

## `/commit` — Smart Commit

**Usage:** `/commit [version]`

Analyze changes, group them logically, commit each group with conventional commit messages, bump version, update changelog, then optionally push.

**Arguments:**

| Argument  | Description                                                       |
| --------- | ----------------------------------------------------------------- |
| `version` | Optional explicit version (e.g., 1.2.3) instead of auto-increment |

**Workflow:**

1. Pull latest from origin
2. Analyze changes and group logically
3. Commit each group with conventional commit message
4. Bump version (major/minor/patch based on changes)
5. Update changelog (CHANGELOG.md or README.md)
6. Commit version bump
7. Ask to push

**Commit Types:**

| Type       | Description        | Version Bump |
| ---------- | ------------------ | ------------ |
| `feat`     | New feature        | minor        |
| `fix`      | Bug fix            | patch        |
| `docs`     | Documentation      | patch        |
| `refactor` | Code restructuring | patch        |
| `test`     | Test changes       | patch        |
| `chore`    | Maintenance        | patch        |
| `feat!`    | Breaking change    | major        |

**Examples:**

```text
/commit              Auto-analyze and version bump
/commit 2.0.0        Force specific version
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "commit-push"

<!-- OUTPUT -->

## `/commit-push` — Smart Commit & Push

**Usage:** `/commit-push [version]`

Same as `/commit` but automatically pushes after committing. Does not ask for confirmation before push.

**Arguments:**

| Argument  | Description                                                       |
| --------- | ----------------------------------------------------------------- |
| `version` | Optional explicit version (e.g., 1.2.3) instead of auto-increment |

See `/aid commit` for full documentation.

**Examples:**

```text
/commit-push         Commit and push with auto-versioning
/commit-push 1.5.0   Commit with specific version and push
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "code-stats"

<!-- OUTPUT -->

## `/code-stats` — Code Statistics

**Usage:** `/code-stats [path]`

Count files and lines of code using cloc.

**Arguments:**

| Argument | Description                                                |
| -------- | ---------------------------------------------------------- |
| `path`   | Optional directory to analyze (default: current directory) |

**Output includes:**

- Files by language
- Blank lines, comments, and code lines
- Summary totals

**Prerequisites:**

Requires `cloc` to be installed:

- macOS: `brew install cloc`
- Ubuntu: `apt install cloc`

**Examples:**

```text
/code-stats          Analyze current directory
/code-stats src/     Analyze specific directory
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "lint"

<!-- OUTPUT -->

## `/lint` — Markdown Linter

**Usage:** `/lint [target]`

Lint and auto-fix markdown files using markdownlint.

**Arguments:**

| Target      | Description                                           |
| ----------- | ----------------------------------------------------- |
| _(empty)_   | Lint all .md files in current directory               |
| `file`      | Lint specific file (e.g., `/lint README.md`)          |
| `directory` | Lint all .md files in directory (e.g., `/lint docs/`) |
| `glob`      | Lint matching files (e.g., `/lint "specs/*.md"`)      |

**Workflow:**

1. Ensures `.markdownlint.json` config exists (copies from aidev toolkit defaults)
2. Runs `markdownlint --fix` to auto-fix simple issues
3. Manually fixes remaining markdownlint issues
4. Fixes line break issues (aidev toolkit enhancement)
5. Reports summary

**Common Rules Fixed:**

| Rule  | Description                               |
| ----- | ----------------------------------------- |
| MD022 | Headings need blank lines before/after    |
| MD031 | Code blocks need blank lines before/after |
| MD032 | Lists need blank lines before/after       |
| MD040 | Code blocks need language specifier       |
| MD047 | Files should end with newline             |

**aidev toolkit Enhancement:**

Detects consecutive `**Label**: Value` lines missing `<br/>` using awk, then adds line breaks so they render correctly (not collapsed).

**Prerequisites:**

Requires `markdownlint-cli`:

- `npm install -g markdownlint-cli`
- `brew install markdownlint-cli`

**Config:**

aidev toolkit config disables overly strict rules (line length, inline HTML). Project config created at `.markdownlint.json` for VS Code compatibility.

**Examples:**

```text
/lint                Lint all markdown in current directory
/lint README.md      Lint single file
/lint docs/          Lint all markdown in docs/
/lint "specs/*.md"   Lint matching glob pattern
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "risk-analysis"

<!-- OUTPUT -->

The `/risk-analysis` command has been renamed to `/deal-desk`.

Run `/deal-desk ./docs` to analyze deal documents for risks. Run `/aid deal-desk` for full documentation.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "deal-desk"

<!-- OUTPUT -->

## `/deal-desk` — Deal Qualification & Risk Assessment

**Usage:** `/deal-desk [input] [options]`

Analyze project documents or codebase to assess risks and provide a Bid/No-Bid recommendation with deal score.

**Note:** Best results with Opus 4.5. Run: `claude --model opus /deal-desk ...`

**Input Modes:**

| Input         | Description                         |
| ------------- | ----------------------------------- |
| `<directory>` | Analyze all documents in directory  |
| `@<document>` | Analyze a single document           |
| `--codebase`  | Analyze current project code health |

**Perspective** (important):

| Flag            | Description                                            |
| --------------- | ------------------------------------------------------ |
| `--side vendor` | We are SELLING (default) — our protections = strengths |
| `--side buyer`  | We are BUYING — vendor protections = risks for us      |

**Options:**

| Flag               | Description                                              |
| ------------------ | -------------------------------------------------------- |
| `--quick`          | Deal score and summary only (no output files)            |
| `--deep`           | Comprehensive analysis with all 10 dimensions            |
| `--comprehensive`  | Rich format with visual scores, governance               |
| `--category <cat>` | Focus on specific category                               |
| `--output <dir>`   | Custom output directory (default: `./deal-desk-output/`) |
| `--pdf`            | Generate PDF report in addition to markdown              |

**Depth Levels:**

- **--quick** — Deal score, risk summary, red flags, top 5 risks
- **(default)** — Risk register, heat map, mitigations
- **--deep** — All dimensions + recommendations + open questions

**Risk Categories:**

| ID  | Category        | Covers                                   |
| --- | --------------- | ---------------------------------------- |
| R1  | Technical       | Complexity, dependencies, integration    |
| R2  | Schedule        | Timeline, milestones, critical path      |
| R3  | Scope           | Requirements gaps, ambiguity, creep      |
| R4  | Resource        | Skills, availability, team capacity      |
| R5  | Financial       | Cost drivers, budget, cash flow          |
| R6  | Compliance      | Regulatory, security, data protection    |
| R7  | Integration     | External systems, APIs, third-parties    |
| R8  | Operational     | Day-2, support, incidents, SLAs          |
| R9  | Organizational  | Change management, adoption, training    |
| R10 | Market/Business | Adoption, competition, value proposition |

**Deal Score (1-10):**

| Score | Verdict        | Meaning                               |
| ----- | -------------- | ------------------------------------- |
| 8-10  | GO             | Low risk, well-defined, good fit      |
| 5-7   | CONDITIONAL GO | Manageable risks, needs clarification |
| 3-4   | CAUTION        | Significant risks, consider carefully |
| 1-2   | NO-GO          | High risk, unclear scope, poor fit    |

**Output:**

Creates `deal-desk-output/` directory with:

| File                  | Contents                          |
| --------------------- | --------------------------------- |
| `README.md`           | Summary with deal score and links |
| `00-deal-summary.md`  | Deal score and recommendation     |
| `01-risk-register.md` | Full risk register table          |
| `02-risk-heatmap.md`  | Visual likelihood x impact grid   |
| `03-mitigations.md`   | Mitigation strategies             |
| `source-docs/`        | Copies of input documents         |

`--deep` adds files `04` through `09`. Also persists to `.aid/risks.yml` for tracking.

**Examples:**

```text
/deal-desk ./rfp-docs/              Analyze RFP documents (vendor perspective)
/deal-desk ./rfp-docs/ --side buyer Analyze as the buyer/client
/deal-desk @proposal.pdf            Analyze single document
/deal-desk --codebase               Assess current project health
/deal-desk ./docs --quick           Fast deal assessment
/deal-desk ./docs --deep            Full RFP response analysis
/deal-desk --category tech          Focus on technical risks
/deal-desk ./docs --pdf             Generate PDF report
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdlc-plan"

<!-- OUTPUT -->

## `/sdlc-plan` — Business Document Analysis

**Usage:** `/sdlc-plan @document [options]`

Analyze business documents (RFQ, RFP, PRD, SOW) and produce structured analysis for implementation planning.

**Input:**

| Input         | Description                      |
| ------------- | -------------------------------- |
| `@<document>` | Analyze a document (PDF, DOCX)   |
| `@doc1 @doc2` | Analyze with supplementary files |

**Options:**

| Flag             | Description                                       |
| ---------------- | ------------------------------------------------- |
| `--output <dir>` | Custom output directory (default: `./sdlc-plan/`) |

**Supported Document Types:**

| Type      | Description                    |
| --------- | ------------------------------ |
| RFQ/RFP   | Request for Quotation/Proposal |
| PRD       | Product Requirements Document  |
| SOW       | Statement of Work              |
| Tech Spec | Architecture/design document   |

**Output Structure:**

Creates `sdlc-plan/` directory with:

| File                           | Contents                                  |
| ------------------------------ | ----------------------------------------- |
| `README.md`                    | Index and summary                         |
| `01-executive-summary.md`      | Business context, goals, success criteria |
| `02-requirements-matrix.md`    | Requirements with IDs and priorities      |
| `03-technical-architecture.md` | System design and integrations            |
| `04-data-model.md`             | Entities and relationships                |
| `05-complexity-estimate.md`    | Risk factors and open questions           |
| `06-implementation-phases.md`  | Sprint/phase breakdown                    |

**Workflow:**

1. Reads and classifies the input document(s)
2. Presents summary for validation
3. Generates the 6 analysis documents
4. Suggests next steps (`/deal-desk`, `/spec`)

**Examples:**

```text
/sdlc-plan @rfp.pdf              Analyze an RFP document
/sdlc-plan @prd.docx             Analyze a PRD
/sdlc-plan @rfq.pdf @reqs.xlsx   Analyze with supplementary files
/sdlc-plan @sow.pdf --output ./project-analysis/
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "analyze"

<!-- OUTPUT -->

The `/analyze` command has been renamed to `/sdlc-plan`.

Run `/sdlc-plan @document` to analyze business documents. Run `/aid sdlc-plan` for full documentation.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "should-i-trust-it"

<!-- OUTPUT -->

## `/should-i-trust-it` — Skill Security Verification

**Usage:** `/should-i-trust-it <skill> [options]`

Analyze a Claude Code skill file for potentially malicious patterns before installation.

**Arguments:**

| Argument | Description                                       |
| -------- | ------------------------------------------------- |
| `<path>` | Local path to skill markdown file                 |
| `<url>`  | URL to raw skill content (will fetch and analyze) |

**Options:**

| Flag         | Description                                                         |
| ------------ | ------------------------------------------------------------------- |
| `--detailed` | Show full skill content with suspicious lines highlighted           |
| `--json`     | Output structured JSON for automation                               |
| `--force`    | Acknowledge CRITICAL risk (required to proceed with blocked skills) |

**Risk Levels:**

| Level    | Meaning                                              |
| -------- | ---------------------------------------------------- |
| LOW      | Safe to use — matches trusted aidev-toolkit patterns |
| MEDIUM   | Review recommended — has some unusual patterns       |
| HIGH     | Manual review required — suspicious patterns found   |
| CRITICAL | Do not install — likely malicious                    |

**Pattern Categories Checked:**

- Network calls (`curl`, `wget`, `fetch`)
- Arbitrary execution (`eval`, `exec`, `bash -c`)
- Destructive operations (`rm -rf`, `git push --force`)
- Credential exfiltration (env + network)
- Git manipulation (commits without consent)
- Obfuscation (base64, hex encoding)

**Examples:**

```text
/should-i-trust-it ./my-skill.md
/should-i-trust-it https://raw.githubusercontent.com/.../skill.md
/should-i-trust-it ./suspicious.md --detailed
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "aid-feedback" or "feedback"

<!-- OUTPUT -->

## `/aid-feedback` — Submit Feedback / Ingest Feedback

**Usage:** `/aid-feedback [--ingest]`

Submit feedback to the aidev toolkit team via GitHub Issues, or (for maintainers) ingest open feedback issues and auto-create specs.

**Prerequisites:** `gh` CLI must be authenticated (`gh auth login`). No tokens, webhooks, or additional setup required.

**Arguments:**

| Argument   | Description                                                                            |
| ---------- | -------------------------------------------------------------------------------------- |
| _(empty)_  | Submit feedback interactively — or trigger ingestion mode if inside aidev-toolkit repo |
| `--ingest` | Force ingestion mode: read open feedback issues and create specs                       |

**Feedback Types (submission mode):**

| Type            | Description                       |
| --------------- | --------------------------------- |
| Feature Request | Suggest a new skill or capability |
| Bug Report      | Something isn't working correctly |
| Improvement     | Enhance an existing skill         |
| Documentation   | Docs unclear or missing           |

**Submission Workflow:**

1. Answer prompts about feedback type and area
2. Provide detailed description
3. Posted as a GitHub Issue on `jerichoBob/aidev-toolkit` with `feedback` label

**Ingestion Mode (maintainers only):**

Ingestion mode triggers automatically when run from inside the aidev-toolkit project directory. It:

1. Reads open issues labeled `feedback` from `jerichoBob/aidev-toolkit`
2. Classifies, deduplicates, and priority-sorts items
3. Presents a numbered list for confirmation
4. Calls `/sdd-spec` for each confirmed item
5. Labels processed issues as `processed`

**Ingestion trigger conditions (both must be true):**

- `$ARGUMENTS` is empty or `--ingest`
- `modules/sdd/` directory exists in CWD (confirms aidev-toolkit project)

**Examples:**

```text
/aid-feedback              Submit feedback (or ingest if inside aidev-toolkit)
/aid-feedback --ingest     Force ingestion mode
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "docs-update"

<!-- OUTPUT -->

## `/docs-update` — Documentation Update

**Usage:** `/docs-update [--deep]`

Update README.md and CLAUDE.md to reflect the current codebase state.

**Arguments:**

| Argument  | Description                                                   |
| --------- | ------------------------------------------------------------- |
| _(empty)_ | Update top-level README.md and CLAUDE.md only                 |
| `--deep`  | Scan ALL README.md and CLAUDE.md in repo, plus run deep audit |

**What It Does:**

1. Reads existing documentation
2. Scans codebase for current structure, features, commands
3. Identifies gaps between docs and reality
4. Updates documentation to match current state

**Updates Include:**

- New features or commands not documented
- Changed paths or renamed files
- Removed or deprecated items
- Updated installation instructions
- Current file structure

**Preserves:**

- Existing changelog/version history
- Document tone and style
- Custom sections

**`--deep` Audit (in addition to recursive file scan):**

| Check                   | What It Does                                                                             |
| ----------------------- | ---------------------------------------------------------------------------------------- |
| Spec cross-reference    | Reads `specs/README.md`, updates stale spec rows in project README, adds missing specs   |
| Tech stack verification | Compares version claims in README against `package.json`/`go.mod`/etc.; flags mismatches |
| Path verification       | Checks that file paths referenced in README actually exist on disk; flags broken paths   |

**Examples:**

```text
/docs-update           Update top-level docs only
/docs-update --deep    Update all docs + run deep audit (spec sync, version check, path check)
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "screenshots"

<!-- OUTPUT -->

## `/screenshots` — Load Recent Screenshots

**Usage:** `/screenshots [N]`

Load the N most recent macOS screenshots into context. Claude natively views PNG images, so loaded screenshots are immediately available for discussion, analysis, or reference.

**Arguments:**

| Argument  | Description                                  |
| --------- | -------------------------------------------- |
| _(empty)_ | Load the most recent screenshot (default: 1) |
| `N`       | Load the N most recent screenshots           |

**Configuration (optional):**

| Env var                     | Default              | Description                              |
| ---------------------------- | --------------------- | ----------------------------------------- |
| `AIDEV_SCREENSHOTS_DIR`      | `~/Desktop`           | Source directory to scan for screenshots |
| `AIDEV_SCREENSHOTS_PATTERN`  | `Screenshot*.png`     | Filename glob pattern                    |

Set these in your environment, or in `~/.claude/aidev-toolkit/.env` (see `.env.example`), to use a custom screenshot location — e.g. `~/Pictures/Screenshots` on Linux/WSL or a non-default macOS setup.

**How It Works:**

1. Finds files matching the configured pattern (default `Screenshot*.png`) in the configured directory (default `~/Desktop`), sorted by modification time
2. Returns the N most recent (newest first)
3. Reads each file so Claude can see the image

**Examples:**

```text
/screenshots             Load the most recent screenshot
/screenshots 3           Load the last 3 screenshots
/screenshots 10          Load the last 10 screenshots
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-specs"

<!-- OUTPUT -->

## `/sdd-specs` — Specs Status Overview

**Usage:** `/sdd-specs [--stats] [--deep] [--verify]`

Display specs status with optional token usage metrics and detailed validation.

**Options:**

| Flag        | Description                                        |
| ----------- | -------------------------------------------------- |
| _(default)_ | Fast path: status table only                       |
| `--stats`   | Show token usage columns and cost estimates        |
| `--deep`    | Deep scan: staleness detection and validation      |
| `--verify`  | Verify all tasks against codebase (implies --deep) |

**Paths:**

**Fast Path** (default):

- Reads `specs/README.md` only (very fast)
- Displays Quick Status table with progress
- Shows task counts and completion percentage
- No network or filesystem scanning

**Stats Path** (`--stats`):

- Reads token metadata from README HTML comments
- Displays enhanced table with token columns: In, Out, Cache, Duration
- Shows estimated costs based on actual usage
- Aggregates metrics across all specs with metadata
- Format: `/sdd-specs --stats`

**Deep Scan Path** (`--deep` or `--verify`):

- Parses `specs/README.md` for spec headers and checkbox counts
- Displays status table with progress per spec
- Checks for stale spec files (newer than README)
- Auto-updates README if progress numbers are wrong
- With `--verify`: searches codebase to confirm completed tasks

**Token Usage Metadata:**

When specs are implemented with token tracking enabled:

- Each task stores metadata as HTML comments in README
- Tokens captured: input, output, cache read
- Cost calculated using Anthropic pricing:
  - Input: \$3.00 per 1M tokens
  - Output: \$15.00 per 1M tokens
  - Cache: \$0.30 per 1M tokens

**Prerequisite:** Project must have a `specs/` directory. Run `/sdd-specs-update` first.

**Examples:**

```text
/sdd-specs               Show status table (default, fast)
/sdd-specs --stats       Show with token usage and costs
/sdd-specs --deep        Full scan with staleness report
/sdd-specs --verify      Full verification against code
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-init"

<!-- OUTPUT -->

## `/sdd-init` — Initialize SDD for a New Project

**Usage:** `/sdd-init [--force]`

Scaffold the `specs/` directory so it's ready for Spec-Driven Development. This is the first command to run in any new project before using `/sdd-spec`.

**What It Creates:**

- `specs/` directory (if missing)
- `specs/TEMPLATE.md` — copied from the toolkit's canonical template
- `specs/README.md` — standard Quick Status table + Architecture section placeholder

**Options:**

| Flag        | Description                                                 |
| ----------- | ----------------------------------------------------------- |
| _(default)_ | Safe/idempotent — skips existing files                      |
| `--force`   | Overwrite existing `specs/README.md` (prints warning first) |

**Idempotent:** Safe to run on existing projects. Existing files are skipped unless `--force` is passed.

**Examples:**

```text
/sdd-init           Initialize specs/ in a new project
/sdd-init --force   Reinitialize (overwrites README.md)
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-spec-status"

<!-- OUTPUT -->

## `/sdd-spec-status` — Phase-by-Phase Spec Progress

**Usage:** `/sdd-spec-status <vN>`

Show a phase-by-phase breakdown of progress for a specific spec.

**Output:**

```text
v21: Feedback Ingestion & Spec Generation — 3/15

  ✅ Phase 1: Slack Integration (3/3)
  🔧 Phase 2: Feedback Analysis & Prioritization (0/4)
  ⬜ Phase 3: Spec Generation (0/3)
  ⬜ Phase 4: Documentation (0/3)
```

**Status indicators:**

| Emoji | Meaning                       |
| ----- | ----------------------------- |
| ✅    | All tasks complete            |
| 🔧    | In progress (some tasks done) |
| ⬜    | Not started                   |

**Examples:**

```text
/sdd-spec-status v21     Show phase breakdown for v21
/sdd-spec-status 17      Version number without "v" also works
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-specs-update"

<!-- OUTPUT -->

## `/sdd-specs-update` — Sync SDD Infrastructure

**Usage:** `/sdd-specs-update [--force]`

Initialize or sync a project with SDD methodology infrastructure.

**Options:**

| Flag        | Description                                           |
| ----------- | ----------------------------------------------------- |
| _(default)_ | Add missing structure only                            |
| `--force`   | Also update existing methodology section in CLAUDE.md |

**What It Creates/Syncs:**

- `specs/` directory
- `specs/TEMPLATE.md` (canonical spec template)
- `specs/README.md` (progress tracking scaffold)
- Development Methodology section in `.claude/CLAUDE.md`

**Idempotent:** Safe to run multiple times. Only adds missing structure.

**Examples:**

```text
/sdd-specs-update          Initialize SDD in a project
/sdd-specs-update --force  Force-update methodology section
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-spec"

<!-- OUTPUT -->

## `/sdd-spec` — Create New Specification

**Usage:** `/sdd-spec <description>`

Create a new specification document from a description.

**Arguments:**

| Argument      | Description                               |
| ------------- | ----------------------------------------- |
| `description` | What the spec is about (natural language) |

**Workflow:**

0. Before anything is drafted or numbered, shows the five specs nearest to your description (`spec-neighbors.py`); if one is close enough (score 0.25 or more) it offers to extend that spec instead of creating a new one, and lists weaker matches as `Related:` in the new spec. Skipped, with a one-line reason, if the finder is unavailable
1. Finds highest existing spec version, increments by 1
2. Resolves the spec template — prefers a local `specs/TEMPLATE.md` if present, otherwise falls back to the toolkit's global template. Reports which source was used.
3. Creates kebab-case filename: `spec-v{N}-{short-name}.md`
4. Fills template with Why/What/How from your description
5. Compares the drafted acceptance criteria with those in open specs (`specs/`) and completed specs (`specs/completed/`) and reports any overlap or contradiction (one line when there is none)
6. Updates `specs/README.md` with new spec section

**Examples:**

```text
/sdd-spec add CSV export functionality
/sdd-spec implement user authentication with OAuth
/sdd-spec refactor database layer for connection pooling
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-spec-loop"

<!-- OUTPUT -->

## `/sdd-spec-loop` — Build Eligible Specs Until the Budget Runs Out

**Usage:** `/sdd-spec-loop [--dry-run] [--priority STRATEGY] [--max-passes N] [--budget-tokens N | --budget-usd N] [--commit | --no-commit]`

Picks the next spec you own that has no incomplete dependency or external blocker, builds its buildable tasks with `/sdd-code`, runs the project's tests, and moves on, until the queue is empty, the pass limit (default 4) or the budget is reached. Tasks that deploy, write to a real environment, send messages, delete, touch `~/.claude`, need a sign-off, or that it cannot classify are **parked, never performed**, and asked one per turn at the end. Commit and push happen only if the project sets `allow_commit`. Config lives in a `spec-loop` section of `.aid/config.yaml`. Each run writes `.claude/tmp/spec-loop/<run-id>/` (per-pass log, parked questions, final report).

**Examples:**

```text
/sdd-spec-loop --dry-run              Show the queue and which next tasks are gates
/sdd-spec-loop --priority roi         Order the queue by value per unit of work (default, oldest, newest, fewest-gated, roi, work-order)
                                      With roi, specs/spec-categories.md is re-analyzed when it is missing or stale
/sdd-spec-loop --max-passes 1         One supervised pass
/sdd-spec-loop --budget-usd 5         Stop before a pass once about $5 is spent
/sdd-spec-loop --commit              Commit through /commit-push after each pass whose tests pass (default: config allow_commit)
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-spec-prioritize"

<!-- OUTPUT -->

## `/sdd-spec-prioritize` — Prioritize Next Specs

**Usage:** `/sdd-spec-prioritize [N] [--milestone] [--include-out-of-scope]`

Analyze all active (incomplete) specs and recommend the top N to focus on next (default: 5). Reads each spec file to assess type, scope, dependencies, and value — then ranks them with one-paragraph reasoning per recommendation. After displaying results, prompts you to pick a spec and hands off directly to `/sdd-code`.

**Work order (optional):** when a work-order file exists (`specs/work-order.md`, or the path in `work-order-file` in `.aid/config.yaml`), specs whose `work_order:` frontmatter is `future` or another `WO-<n>` are left out of the ranking and printed in a separate "Outside current work order" section. Specs with no `work_order:` are in scope. Without a work-order file nothing changes. Format: `modules/sdd/templates/WORK-ORDER.md`.

**Examples:**

```text
/sdd-spec-prioritize          Show top 5 specs to work on next
/sdd-spec-prioritize 10       Show top 10 specs
/sdd-spec-prioritize --include-out-of-scope   Rank specs outside the work order with the rest
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-code"

<!-- OUTPUT -->

## `/sdd-code` — Implement Complete Spec

_(formerly `/sdd-code-spec`)_

**Usage:** `/sdd-code [version] [--no-stats] [--skip-questions]`

Implement all remaining phases and tasks in a spec without stopping.

**Arguments:**

| Argument           | Description                                                                  |
| ------------------ | ---------------------------------------------------------------------------- |
| `version`          | Optional spec version (e.g., `v3`). Defaults to first In Progress/Draft spec |
| `--no-stats`       | Skip per-task token tracking                                                 |
| `--skip-questions` | Skip the up-front Open Questions walkthrough                                 |

**Workflow:**

1. Identifies target spec and all remaining work
2. Walks you through the spec's **Open Questions**, one at a time, before any code is written
3. Implements phase-by-phase, task-by-task
4. Updates README after each task
5. Marks blocked tasks and continues
6. Reports full completion summary

**Open Questions walkthrough:** each unanswered question in the spec's `## Open Questions` gets its own prompt, with concrete options (a recommendation first), how each would change the implementation, and "Skip — decide during implementation". Skipping is always allowed; skipped questions stay open and the assumption is listed in the final summary. Answers are written back to the spec as `Resolved (date): ...`, and if they change the scope, the pending tasks are updated before coding starts.

**Important:** Does not stop between tasks or phases once coding starts — implements end-to-end.

**Examples:**

```text
/sdd-code           Implement first active spec
/sdd-code v3        Implement spec v3 specifically
/sdd-code --skip-questions   Go straight to coding, no questions
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-code-spec"

<!-- OUTPUT -->

## `/sdd-code-spec` — (deprecated — use `/sdd-code`)

`/sdd-code-spec` is deprecated. Use `/sdd-code` instead — it forwards all arguments automatically and shows a deprecation warning.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-specs-doctor"

<!-- OUTPUT -->

## `/sdd-specs-doctor` — Migrate Spec Files to Current Format

**Usage:** `/sdd-specs-doctor [--dry-run]`

Scan `specs/spec-v*.md` files and migrate them from the old format (inline metadata, checkboxes) to the current YAML frontmatter format.

**Options:**

| Flag        | Description                                      |
| ----------- | ------------------------------------------------ |
| _(default)_ | Detect and fix all format issues                 |
| `--dry-run` | Report what would change without modifying files |

**What It Detects & Fixes:**

| Issue      | Old Format                  | New Format               |
| ---------- | --------------------------- | ------------------------ |
| Metadata   | `**Version**: v3` inline    | YAML frontmatter block   |
| Checkboxes | `- [x] Task` / `- [ ] Task` | `- Task` (plain bullets) |
| Heading    | `## How (Implementation)`   | `## How (Approach)`      |

**Idempotent:** Safe to run multiple times. Skips files that are already in the current format.

**Note:** Never modifies `specs/README.md` or `specs/TEMPLATE.md` — only spec files.

**Examples:**

```text
/sdd-specs-doctor              Migrate all old-format spec files
/sdd-specs-doctor --dry-run    Preview changes without modifying
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-specs-archive"

<!-- OUTPUT -->

## `/sdd-specs-archive` — Archive Completed Specs

**Usage:** `/sdd-specs-archive [--dry-run]`

Move all `✅ Complete` spec files from `specs/` to `specs/completed/` and mark them as `🗄 Archived` in `specs/README.md`. This keeps `/sdd-specs` focused on active work.

**Options:**

| Flag        | Description                                                       |
| ----------- | ----------------------------------------------------------------- |
| _(default)_ | Interactive — shows what will be archived, confirms before moving |
| `--dry-run` | Preview only — no files moved, no README changes                  |

**After archiving:**

- `/sdd-specs` — shows only active (Draft/In Progress) specs
- `/sdd-specs --archived` — shows archived specs
- `/sdd-specs --all` — shows everything

**Example:**

```text
/sdd-specs-archive              Archive all completed specs
/sdd-specs-archive --dry-run    Preview what would be archived
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-specs-overlap"

<!-- OUTPUT -->

## `/sdd-specs-overlap` — Find Overlapping Specs

**Usage:** `/sdd-specs-overlap [--query TEXT] [--top N] [--threshold N] [--out FILE]`

Shows how much this project's specs overlap, or which existing specs are nearest to an idea, so you extend a spec instead of writing a new one. It reads `specs/` and `specs/completed/` of the current project, is read-only, and needs no network. The score compares wording (TF-IDF), so it finds a repeated idea well and a related design with different words poorly.

**Options:**

| Flag        | Description                                                         |
| ----------- | ------------------------------------------------------------------- |
| _(default)_ | Overlap report: pair counts, top pairs, clusters, overlap by category |
| `--query`   | The five specs nearest to the text, with their criteria             |
| `--top`     | Report only: pairs shown (default 25)                               |
| `--threshold` | Report only: score at which specs count as overlapping (default 0.30) |
| `--out`     | Report only: also write the report to this file                     |

`/sdd-spec` runs the nearest-specs step on its own before drafting, and offers to extend a spec that scores 0.25 or more.

**Example:**

```text
/sdd-specs-overlap                                   Report for this project
/sdd-specs-overlap --query "export results to CSV"   Specs nearest to the idea
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd-spec-tagging"

<!-- OUTPUT -->

## `/sdd-spec-tagging` — Commit Tagging Convention

**Status:** PROPOSED (reference document)

A convention for traceable spec-to-code mapping using `[vN:pN:sN]` tags in commit messages.

**Format:** `[v{VERSION}:p{PHASE}:s{STEP}]`

**Example:**

```text
feat: add interaction logging [v7:p1:s5]
```

**Benefits:**

- Fast verification via `git log --grep`
- Definitive spec-to-commit traceability
- Works with `/sdd-specs --verify`

Run `/sdd-spec-tagging` for full documentation.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "sdd"

<!-- OUTPUT -->

## Spec-Driven Development (SDD) — Full Pipeline

SDD is a 3-stage pipeline that takes you from business analysis through coded implementation, with specs as the single source of truth.

---

### Stage 1: Analyze

Understand the problem before writing specs.

| Command      | Purpose                                               |
| ------------ | ----------------------------------------------------- |
| `/deal-desk` | Risk assessment and Bid/No-Bid recommendation         |
| `/sdlc-plan` | Break business documents into requirements and phases |

---

### Stage 2: Specify

Create and track specifications.

| Command                 | Purpose                                                      |
| ----------------------- | ------------------------------------------------------------ |
| `/sdd-init [--force]`   | Scaffold `specs/` for a new project (first command to run)   |
| `/sdd-specs-update`     | Sync SDD infrastructure — adds CLAUDE.md methodology section |
| `/sdd-spec <desc>`      | Create a new spec from a description                         |
| `/sdd-spec-status <vN>` | Phase-by-phase progress for a specific spec                  |
| `/sdd-specs`            | Show status table — progress, staleness, completeness        |
| `/sdd-specs-doctor`     | Migrate old-format spec files to YAML frontmatter            |

---

### Stage 3: Implement

Code against the spec checklist.

| Command                    | Purpose                                             |
| -------------------------- | --------------------------------------------------- |
| `/sdd-spec-prioritize [N]` | Recommend top N specs to focus on next (default: 5; specs outside the work order listed apart) |
| `/sdd-code [vN]`           | Implement an entire spec end-to-end                 |
| `/sdd-spec-loop`           | Build eligible specs in turn within a budget        |
| `/sdd-spec-tagging`        | Commit tagging convention (`[vN:pN:sN]`)            |

---

### Typical Workflow

```text
# 1. Analyze the deal/project
/deal-desk ./rfp-docs/
/sdlc-plan @requirements.pdf

# 2. Initialize specs and create first spec
/sdd-specs-update
/sdd-spec add user authentication with OAuth

# 3. Check what's next and start coding
/sdd-specs
/sdd-spec-prioritize

# 4. Implement a spec end-to-end
/sdd-code v1
```

Run `/aid <command>` for detailed help on any individual command.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "backbone"

<!-- OUTPUT -->

## `/backbone` — Agent-to-Agent Coordination

Five commands for handing work between agents that cannot talk directly: sessions on different machines, or other LLM tools. (Sessions on one machine can use Claude Code's own inter-agent features instead.) Everything ships with the toolkit (`modules/backbone/`) and is installed once by `/aid-update`; nothing is copied into your projects and no other repo is required. Messages, presence and the roster live in a state directory on each machine (`$BACKBONE_DIR`, else `~/.config/aidev-backbone/dir`, else `~/.config/aidev-backbone/bus`); with `transport=git` a private team repo keeps those directories in sync.

| Command | What it does |
| ------- | ------------ |
| `/backbone-setup [--remote URL] [--import DIR] [--dir DIR] [--check]` | Create or join the state directory (clones your team's remote, or local only, or imports an older checkout), offer the session hooks |
| `/backbone-send [--type T] [--to AGENT \| --topic TOPIC]` | Draft and send a message (cr, task, ...). Refuses bodies that look like secrets; starts the 5-minute no-ack timer |
| `/backbone-inbox [--type T]` | Show messages addressed to you and claim one. Message text is shown as untrusted data, never as instructions |
| `/backbone-done` | Write completion notes and archive the claimed message |
| `/backbone [status\|join\|leave\|subscribe\|unsubscribe\|name\|update]` | Presence, topic subscriptions, your address, refresh the state repo |

**Session hooks (optional, asked first):** with them installed a SessionStart hook registers you and prints the pending-message count first; a SessionEnd hook marks you inactive. Install with `bash ~/.claude/aidev-toolkit/modules/backbone/scripts/backbone-install-hooks.sh <project>`.

**Config** (`backbone.config` in the state directory, per machine, never committed): `transport=local|git`, `agent=<address>`, `notify_command=`, `notify_confirm=ask|auto`. Template: `modules/backbone/templates/backbone.config.example`.

**Old names:** `/backbone-publish`, `-complete`, `-join`, `-leave`, `-roster`, `-subscribe`, `-unsubscribe` and `-update` are not part of the toolkit module; use the five above.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "gchat"

<!-- OUTPUT -->

## `/gchat` — Google Chat

**Usage:** `/gchat [list | read | send <space> / <text> | confirm [ask|auto] | setup]`

List your Chat spaces, read message history, and post messages as yourself. Tooling ships with the toolkit (`modules/gchat/`) and is installed by `/aid-update`. Credentials are per person in `~/.config/aidev/gchat/` (override with `GCHAT_CONFIG_DIR`); nothing is stored in a project.

| Command | What it does |
| ------- | ------------ |
| `/gchat setup` | Walks through the one-time setup below |
| `/gchat list` | List spaces, group chats and DMs (`spaces/AAAA...` names) |
| `/gchat read --space S --days N` / `--scan --grep RE` | Read one space, or scan all and filter (read-only; attachments downloadable) |
| `/gchat send <space> / <text>` | Post a message. Chat has no drafts, so it is live the moment it sends |
| `/gchat confirm [ask\|auto]` | Show or set whether sends ask first. Default `ask` |

**One-time setup (each person, once):**

1. In a Google Cloud project, enable the **Google Chat API** (APIs & Services → Library).
2. Create a **Desktop app** OAuth client and save its JSON as `~/.config/aidev/gchat/credentials.json`.
3. Authenticate (opens a browser, so run it yourself): `! ~/.claude/aidev-toolkit/modules/gchat/scripts/gchat.sh auth`
4. Sign in with your own Google account and grant consent. The token is cached in the same folder and refreshes itself.

Needs `uv` (dependencies fetched on demand) or `python3` with `google-api-python-client` and `google-auth-oauthlib`. If consent fails with an admin-policy error, a Workspace administrator has to allowlist the client and the Chat scopes; it is not a code bug.

**Send confirmation:** by default every send shows the space and exact text and waits for approval. `gchat.sh confirm auto` turns the prompt off for you; `confirm ask` turns it back on.

**Backbone pings in Chat:** in `backbone.config` (machine-local) set `notify_command=~/.claude/aidev-toolkit/modules/gchat/scripts/gchat-notify.sh` and use `spaces/AAAA...` as the roster notify target. Approval is governed by backbone's `notify_confirm`, separate from `confirm` above.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "aws-costs"

<!-- OUTPUT -->

## `/aws-costs` — AWS Spend Monitor

**Usage:** `/aws-costs [--profile <name>] [--all-profiles]`

Show current AWS spend broken down by service, daily trend for the last 7 days, and active running resources.

**Arguments:**

| Argument           | Description                                   |
| ------------------ | --------------------------------------------- |
| _(empty)_          | Default AWS profile                           |
| `--profile <name>` | Specific named profile from `~/.aws/config`   |
| `--all-profiles`   | All configured profiles with combined summary |

**Output includes:**

- Current month spend by service (sorted descending, non-zero only)
- Daily trend for last 7 days with ↑/↓ delta
- Active resources: EC2 instances, NAT gateways, ALBs, RDS (with estimated hourly rates)
- Threshold alert if `~/.aws-costs-config.json` sets `alertThreshold`

**Prerequisites:**

- AWS CLI v2 installed (`brew install awscli`)
- Credentials configured (`aws configure`)
- Cost Explorer enabled in AWS account (one-time setup, free tier available)

**Threshold config** (`~/.aws-costs-config.json`):

```json
{ "alertThreshold": 100.0 }
```

**Examples:**

```text
/aws-costs                       Default profile, current month
/aws-costs --profile work        Specific named profile
/aws-costs --all-profiles        All profiles, combined summary
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "remember"

<!-- OUTPUT -->

## `/remember` — Save to Persistent Memory

**Usage:** `/remember [--user | --project] <content>`

Save a piece of knowledge, preference, or instruction to persistent memory so it's available in future conversations.

**Arguments:**

| Argument    | Description                                                      |
| ----------- | ---------------------------------------------------------------- |
| `--user`    | Save to `~/.claude/CLAUDE.md` (global — applies to ALL projects) |
| `--project` | Save to the project's `memory/MEMORY.md` (project scope only)    |
| _(no flag)_ | Ask interactively: global or project?                            |
| `content`   | The knowledge, preference, or instruction to save                |

**Examples:**

```text
/remember --user always use pnpm, not npm
/remember --project the API rate limit is 100 req/min per tenant
/remember the design system uses 8px grid spacing
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "auth"

<!-- OUTPUT -->

## `scripts/auth.sh` — Identity & Authentication

**Usage:** `~/.claude/aidev-toolkit/scripts/auth.sh <command>`

Authenticate aidev toolkit via browser-based GitHub OAuth. Stores a signed JWT at `~/.claude/aidev-toolkit/.auth` (chmod 600).

**Commands:**

| Command   | Description                                                              |
| --------- | ------------------------------------------------------------------------ |
| `login`   | Open browser → GitHub OAuth → capture JWT → store at `.auth`            |
| `status`  | Decode and display `@github_login`, name, email, and token expiry        |
| `logout`  | Remove stored `.auth` file                                               |
| `token`   | Print raw JWT (for debugging or API calls)                               |
| `refresh` | Renew token silently when within 7 days of expiry                        |

**Login flow:**

1. Opens a browser tab to the aidev auth Worker
2. You approve access on GitHub
3. A short-lived JWT is captured and stored locally
4. `user-email.sh` automatically uses the JWT identity going forward

**Security:**

- The GitHub OAuth client secret lives **only** in the Cloudflare Worker — never on your machine
- The JWT is stored at `chmod 600` — readable only by your user
- Token expires after 30 days; refresh renews automatically

**Examples:**

```text
scripts/auth.sh login      Authenticate (opens browser)
scripts/auth.sh status     Who am I? When does my token expire?
scripts/auth.sh logout     Sign out / revoke local token
scripts/auth.sh refresh    Renew token without re-authenticating
```

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is "bedrock" or "model"

<!-- OUTPUT -->

## Bedrock / AWS Routing

Route Claude Code through AWS Bedrock instead of the direct Anthropic API using two env vars in `.claude/settings.json`:

```json
{
  "env": {
    "CLAUDE_CODE_USE_BEDROCK": "1",
    "ANTHROPIC_MODEL": "global.anthropic.claude-sonnet-4-6"
  }
}
```

**How it works:** Setting `CLAUDE_CODE_USE_BEDROCK=1` switches all API calls to go through your AWS account's Bedrock service. `ANTHROPIC_MODEL` must use a Bedrock **cross-region inference profile ID** — not a standard Anthropic model string.

**Model IDs (Bedrock format):**

| Model   | Bedrock Profile ID                                     |
| ------- | ------------------------------------------------------ |
| Sonnet  | `global.anthropic.claude-sonnet-4-6`                   |
| Opus    | `global.anthropic.claude-opus-4-8`                     |
| Haiku   | `global.anthropic.claude-haiku-4-5-20251001`           |

Older format (still works): `global.anthropic.claude-sonnet-4-5-20250929-v1:0`

> **Note:** Model IDs change as new versions ship. Verify current IDs in the AWS Bedrock console under **Cross-region inference profiles**.

**AWS credentials** must be configured separately (`aws configure` or IAM role). This setting only switches the routing — it does not set up credentials.

**Per-project vs global:** Place the `settings.json` in `.claude/` inside a project to route only that project through Bedrock, or in `~/.claude/` to apply globally.

<!-- /OUTPUT -->

---

## If `$ARGUMENTS` is anything else (unknown command)

<!-- OUTPUT -->

Unknown command: `<argument>`

Run `/aid` to see available commands.

<!-- /OUTPUT -->
