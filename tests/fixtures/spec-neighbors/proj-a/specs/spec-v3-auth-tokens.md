---
version: 3
name: auth-tokens
status: draft
---

# Session token refresh and login throttling

## What (Requirements)

### User Stories

- **US-1**: As a signed-in operator, I want my session token refreshed before it expires so that I am not logged out during a long task.

### Acceptance Criteria

- AC-1: Given a token that expires in under five minutes, when the operator acts, then a refresh token request is issued.
- AC-2: Given five failed login attempts from one address, then further login attempts are throttled for fifteen minutes.
