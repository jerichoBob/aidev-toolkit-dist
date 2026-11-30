---
name: sdd-specs-overlap
tier: extended
description: Show which specs overlap, or the specs nearest to an idea, so you extend instead of duplicating.
argument-hint: "[--query TEXT] [--top N] [--threshold N] [--out FILE]"
allowed-tools: Read, Bash(~/.claude/aidev-toolkit/modules/sdd/scripts/spec-neighbors.py:*)
---

# SDD Specs Overlap

Find duplicated or closely related specs in this project, or the specs nearest to a new idea, before writing another spec. Read-only: it changes nothing unless `--out` names a file for the report.

## When to Use

- Before `/sdd-spec`, to see what already covers an idea (`/sdd-spec` also does this on its own before drafting)
- To see how much your specs overlap, and which small follow-up specs could have been amendments

## Arguments

- **(empty)**: the overlap report for this project's `specs/` and `specs/completed/`
- **--query TEXT**: the five specs nearest to TEXT, with their user stories and acceptance criteria
- **--top N** / **--threshold N**: report only. Pairs shown (default 25) and the score at which specs count as overlapping (default 0.30)
- **--out FILE**: report only. Also write the report to FILE

## Script

The scoring lives in one script. **Do not re-derive any of it inline**: no reading every spec, no hand-made comparisons. Call it.

```bash
N=~/.claude/aidev-toolkit/modules/sdd/scripts/spec-neighbors.py
```

It acts on the current project (`./specs`), so run it from the project root. It is lexical (TF-IDF over each spec's title, user stories and acceptance criteria), deterministic and needs no network.

## Instructions

### Report (no `--query`)

Run `python3 $N --report` (add `--top`, `--threshold` and `--out` only when given). Show the user:

- the counts of specs and of pairs at each score,
- the top pairs (score, the two specs, shared terms),
- the clusters.

Then say what the numbers mean: a pair at or above 0.30 is probably the same idea written twice or a follow-up that could have been an amendment; 0.15 to 0.30 is related. The score matches wording, so it misses sibling designs that use different words: say so, and do not call a low score proof of no overlap. Offer, without doing it, to read the specs of a cluster and suggest which one should absorb the others.

### Nearest specs (`--query`)

The text is user text: pass it on stdin with a quoted heredoc, never as a shell argument.

```bash
python3 $N --query - --criteria <<'REQUEST'
{the text after --query}
REQUEST
```

Show each neighbor (score, band, version, status, category, title) and its criteria. The band is the script's (`extend`, `related` or `weak`). For an `extend` neighbor, say that `/sdd-spec` would offer to extend it instead of creating a new spec.

### Failures

If the script exits non-zero, print its message and stop. If the project has no `specs/` it reports 0 specs: say so.

## Rules

- Read-only. Never edit a spec, never create one, never write a file except the report to `--out`.
- Never touch `~/.claude`.
