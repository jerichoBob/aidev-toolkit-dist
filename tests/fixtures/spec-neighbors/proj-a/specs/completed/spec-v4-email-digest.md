---
version: 4
name: email-digest
status: complete
---

# Morning email digest by urgency

## What (Requirements)

### User Stories

- **US-1**: As a manager, I want unread email grouped by urgency in one morning digest so that I answer the urgent messages first.

### Acceptance Criteria

- AC-1: Given unread email in the inbox, when the digest runs, then each message is placed in an urgency group.
- AC-2: Given no unread email, then the digest says the inbox is clear.
