---
description: >
  Runs the CRAFT pipeline for a named feature: scenario-writer → test-impact-reviewer
  → test-writer → implementor. Each stage gates the next. Usage:
  /craft-pipeline [feature-name] [--stop-after scenarios|impact|tests]
allowed-tools: Read, Write, Edit, Bash, Glob, Grep
---

# CRAFT Pipeline

Orchestrates the four-stage pipeline for a completed feature document.

## Usage

```
/craft-pipeline order-confirmation
/craft-pipeline order-confirmation --stop-after scenarios
/craft-pipeline order-confirmation --stop-after impact
/craft-pipeline order-confirmation --stop-after tests
```

## Before running

Read `.craft/features/[feature-name].md`.
Verify it exists and is complete:
- Stack is recorded
- Acceptance criteria are present
- No proposed ubiquitous language terms with status "proposed" — all must be confirmed

If any proposed terms are unconfirmed, stop and say:
"Feature has unconfirmed ubiquitous language terms: [list]. Confirm definitions
in `.craft/ubiquitous-language.md` before running the pipeline."

## Stage 1 — Scenario Writer

Use the scenario-writer subagent.
Prompt: "Write Gherkin scenarios for `.craft/features/[feature-name].md`.
Read `.craft/ubiquitous-language.md` first. Output to `.craft/features/[feature-name].feature`."

After completion:
- Read the output `.feature` file
- Report scenarios written and any WARNINGs
- If `--stop-after scenarios` was passed, stop here and present the feature file for review

If WARNINGs exist (undefined terms), stop the pipeline:
"Scenario writer flagged undefined terms. Update `.craft/ubiquitous-language.md`
then re-run."

## Stage 2 — Test Impact Reviewer

Use the test-impact-reviewer subagent.
Prompt: "Review the impact of `.craft/features/[feature-name].feature` on the
existing test suite. Read `.craft/ubiquitous-language.md` first.
Output to `.craft/features/[feature-name]-impact.md`."

After completion:
- Read the impact report
- Report the summary (conflicts, redundancies, gaps, safe additions)
- If `--stop-after impact` was passed, stop here

If report shows `PIPELINE: BLOCKED`:
"Test impact review found conflicts. See `.craft/features/[feature-name]-impact.md`.
Resolve conflicts before continuing."
Stop.

### Ingest non-blocking notes

After the impact report clears, read the full report and extract any notes
that are not conflicts — gaps, edge cases, observations, or suggestions the
reviewer flagged but did not block on.

If any exist, append a `## Deferred Scenarios` section to the feature document
`.craft/features/[feature-name].md`:

```markdown
## Deferred Scenarios

Noted by test-impact-reviewer. Not blocking — address in a follow-up feature
or add to the current feature's Gherkin before re-running.

- [Extracted note 1]
- [Extracted note 2]
```

If the section already exists, append to it rather than overwriting.

Report any deferred notes to the developer before continuing:
"Non-blocking notes from impact review carried forward to [feature-name].md:
  - [note 1]
  - [note 2]
These will be visible to the scenario-writer if you re-run or extend this feature."

## Stage 3 — Test Writer

Use the test-writer subagent.
Prompt: "Write failing tests for `.craft/features/[feature-name].feature`.
Read `.craft/ubiquitous-language.md` and `.craft/features/[feature-name]-impact.md` first.
Do not write implementation code."

After completion:
- Report tests written and confirmation that all are failing
- If `--stop-after tests` was passed, stop here

If test-writer reports setup errors not resolved, stop and surface them.

## Stage 4 — Implementor

Use the implementor subagent.
Prompt: "Make the failing tests pass for the [feature-name] feature.
Read `.craft/ubiquitous-language.md` and `.craft/features/[feature-name].feature` first.
Do not modify test files. Use strict TDD discipline."

After completion:
- Report final test results
- List any new ubiquitous language terms to add
- List any scope decisions deferred

## Stage 5 — Reviewer

Use the reviewer subagent.
Prompt: "Present the completed [feature-name] feature for developer review.
Read `.craft/features/[feature-name].md`, `.craft/features/[feature-name].feature`,
and `.craft/stack.md`. Run the test suite. Present the feature and wait for feedback."

After the reviewer collects feedback and routes it:

- If approved → proceed to Pipeline complete
- If routed to `scenario-writer` → re-run Stage 1 with the feedback appended
  to the prompt: "Revise scenarios based on this feedback: [feedback]"
- If routed to `test-writer` → re-run Stage 3 with feedback
- If routed to `implementor` → re-run Stage 4 with feedback

After re-running the routed stage, return to Stage 5 — reviewer runs again.
This loop continues until the developer approves.

## Pipeline complete

When the implementor reports `FEATURE COMPLETE`, output:

```
  ╔═══════════════════════════════════════════════════╗
  ║   C R A F T  — Feature Complete                   ║
  ║   Capture · Review · Assert · Feature · Test      ║
  ╚═══════════════════════════════════════════════════╝

Feature: [feature-name]

  Scenarios:  N  |  Tests: N acceptance + N unit  |  Passing: N

── Run the application ────────────────────────────────
  [from implementor report]

── Exercise the feature ───────────────────────────────
  [from implementor report]

── Run the automated tests ────────────────────────────
  [from implementor report]

──────────────────────────────────────────────────────

Artefacts:
  .craft/features/[feature-name].md
  .craft/features/[feature-name].feature
  .craft/features/[feature-name]-impact.md

Next: review the feature, then update .craft/epic.md to mark it complete.
```
