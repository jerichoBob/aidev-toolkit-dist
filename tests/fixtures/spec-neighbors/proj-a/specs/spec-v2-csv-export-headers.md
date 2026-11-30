---
version: 2
name: csv-export-headers
status: draft
---

# CSV export headers and quoting for classification results

## What (Requirements)

### User Stories

- **US-1**: As an analyst, I want the exported classification CSV to carry a header row and quote commas so that the spreadsheet opens it correctly.

### Acceptance Criteria

- AC-1: Given an exported classification CSV file, then the first row is a header naming each column.
- AC-2: Given a classification label that contains a comma, then the CSV export quotes that field.
