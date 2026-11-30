---
version: 1
name: csv-export
status: in-progress
---

# CSV export of classification results

## What (Requirements)

### User Stories

- **US-1**: As an analyst, I want to export classification results to a CSV file so that I can analyze them in a spreadsheet.

### Acceptance Criteria

- AC-1: Given a classification result set, when the analyst exports, then a CSV file with one row per classification is produced.
- AC-2: Given a result set above ten thousand rows, then the CSV export streams rows instead of loading them all.
