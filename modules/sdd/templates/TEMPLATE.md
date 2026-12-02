---
version: X
name: short-name
display_name: "Human Readable Name"
status: draft  # draft | in-progress | validation-needed | complete
created: YYYY-MM-DD
creator: email@example.com   # spec author — set once at creation, never overwritten
owner: email@example.com    # accountable/prioritization party — set at creation, may change hands
developer: ""                # active implementer — set at claim/checkout time, empty until claimed
depends_on: []
tags: []
# work_order: future   # optional: future | WO-<n>; absent = in scope (format: modules/sdd/templates/WORK-ORDER.md)
---

<!--
Optional project-wide milestone tracking (not part of this spec's own frontmatter):
specs/README.md may declare a `## Milestones` section mapping a milestone name to the
list of spec versions that gate it, e.g.:

## Milestones

- **M2**: v6, v7, v8, v9.1, v9.3

This is user-authored, not auto-generated. When present, /sdd-spec-prioritize uses it
to rank specs on a milestone's critical path above off-path specs. Projects that don't
define a `## Milestones` section see unchanged (legacy) feasibility-only ranking.
-->

# {Display Name}

## Why (Problem Statement)

> As a {role}, I want to {goal} so that I can {benefit}.

### Context

- Background information
- Current pain points
- Business value

---

## What (Requirements)

### User Stories

- **US-1**: As a {role}, I want {feature} so that {benefit}
- **US-2**: ...

### Acceptance Criteria

- AC-1: Given {context}, when {action}, then {expected result}
- AC-2: ...

### Out of Scope

- Items explicitly not included in this version

---

## How (Approach)

> **Two-file model — no checkboxes here.** Tasks below are plain bullets. Checkboxes (`- [ ]` / `- [x]`) belong only in `specs/README.md`, which is the single source of truth for progress tracking. `specs-parse.sh` counts from README only.
>
> **Never nest checkboxes.** Indented checkboxes in `specs/README.md` are not counted by `specs-parse.sh`. Flatten split sub-parts into sibling top-level items with a suffix (e.g. `ITEM-a` / `ITEM-b`) instead.

> **Prefer vertical slicing.** Prefer vertical (outcome-based) phase slicing over horizontal (architecture-layer) slicing — a spec should be closeable when its own layer is independently verifiable. A UI/consumer phase that depends on infra owned by a different (or not-yet-existing) spec belongs to that other spec, not to this one.

### Phase 1: {Phase Name}

- Task 1
- Task 2

### Phase 2: {Phase Name}

- Task 1
- Task 2

### Phase N: Tests

- Add `tests/test-{name}.sh` covering all new scripts and entry points introduced by this spec
- Verify tests pass via `tests/run-all.sh`

---

## Technical Notes

### Architecture Decisions

- Decision 1: Rationale

### Dependencies

- External services
- Libraries

### Risks & Mitigations

| Risk | Mitigation |
| ---- | ---------- |
| ...  | ...        |

---

## Open Questions

1. Question 1?
2. Question 2?

---

## Changelog

| Date       | Change        |
| ---------- | ------------- |
| YYYY-MM-DD | Initial draft |
