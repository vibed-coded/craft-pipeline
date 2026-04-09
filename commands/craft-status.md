---
description: >
  Lists all features for the current epic with their pipeline status.
  Shows what has been sliced, what is ready to run, and what is complete.
  Usage: /craft-status
allowed-tools: Read, Glob, Bash
---

# CRAFT Status

Reports the current state of all features across all epics.

## Steps

### 1. Verify setup

If `.craft/` does not exist, stop:
"No CRAFT setup found. Run /craft-init first."

### 2. Find all epics

Glob `.craft/epics/*.md` and `.craft/epic.md` — support both single and
multi-epic layouts. Group features under their epic.

### 3. Assess each feature

For each epic, read its feature list from the `## Features` section.
These are the canonical list — including unsliced ones.

For each feature listed in the epic, determine status:

| Condition | Status | 
|-----------|--------|
| No `.md` in `.craft/features/` | `NOT SLICED` |
| `.md` exists, no `.feature` file | `READY` |
| `.feature` file exists | `SCENARIOS WRITTEN` |
| `-impact.md` with `PIPELINE: BLOCKED` | `BLOCKED` |
| `-impact.md` with `PIPELINE: CLEAR`, no test files | `IMPACT REVIEWED` |
| Test files referencing this feature exist | `TESTS WRITTEN` |
| `## Review Feedback` section exists in `.md`, no approval | `IN REVIEW` |
| All acceptance criteria checked `- [x]` in `.md` | `COMPLETE` |

Append `(deferred scenarios)` if `## Deferred Scenarios` section is non-empty.

### 4. Formatting rules

- Find the longest feature name across all features
- Pad all feature names to that length + 2 spaces
- Status column is left-aligned after the padding
- Group features under their epic name
- One blank line between epic groups

### 5. Output

```
  ╔═══════════════════════════════════════════════════╗
  ║   C R A F T  — Status                             ║
  ║   Capture · Review · Assert · Feature · Test      ║
  ╚═══════════════════════════════════════════════════╝

Epic: [epic name]

  [feature-name]        COMPLETE
  [feature-name]        TESTS WRITTEN
  [feature-name]        BLOCKED          ← conflicts to resolve
  [feature-name]        READY
  [feature-name]        NOT SLICED

Epic: [epic name]

  [feature-name]        READY
  [feature-name]        NOT SLICED

[N] features  ·  [N] complete  ·  [N] ready  ·  [N] not sliced  ·  [N] blocked
```

Column alignment must be consistent — every status starts at the same
character position. Use the longest feature name to calculate the pad width.
