# Work Order: WO-1

<!--
Work-order file format (spec v126). Copy this file to `specs/work-order.md`
(the default path) or to the path set by `work-order-file` in `.aid/config.yaml`.

Rules the skills rely on:
- The first heading is `# Work Order: <id>`. `<id>` is the current work order, for example `WO-3`.
- `## In scope` lists the capabilities the current work order covers, one plain bullet each.
- `## Not in scope` is optional and lists things that are explicitly outside it.
- A spec's `work_order:` frontmatter field is optional. Accepted values: `future` or `WO-<n>`.
  - Absent: the spec is in scope (existing specs are never retagged).
  - Equal to `<id>` above: in scope.
  - Anything else (`future`, or another `WO-<n>`): outside the current work order.
- When no work-order file exists, every spec is treated as in scope and the skills behave as before.
-->

## In scope

- A capability the current work order covers
- Another capability

## Not in scope

- Something that is explicitly deferred
