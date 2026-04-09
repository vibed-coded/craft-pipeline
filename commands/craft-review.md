---
description: >
  Opens a review session for any existing feature — including previously
  completed ones. Presents the feature, runs the tests, and collects
  feedback. Routes feedback back into the pipeline from the correct stage.
  Usage: /craft-review [feature-name]
allowed-tools: Read, Write, Bash, Glob, Grep
---

# CRAFT Review

Opens a review session for an existing feature at any point in its lifecycle.

## Steps

### 1. Verify the feature exists

If no feature name is provided, list available features from
`.craft/features/*.md` and ask which to review.

If the named feature document does not exist in `.craft/features/`, stop:
"Feature '[name]' not found. Run /craft-status to see available features."

### 2. Check minimum requirements

The feature must have at least a `.feature` file to be reviewable — there
must be something to review. If only the `.md` exists, stop:
"[feature-name] has no scenarios yet. Run /craft-pipeline [feature-name] first."

### 3. Invoke the reviewer subagent

Use the reviewer subagent.
Prompt: "Present [feature-name] for developer review. Read
`.craft/features/[feature-name].md`, `.craft/features/[feature-name].feature`,
and `.craft/stack.md`. Run the test suite if tests exist. Present the feature
and wait for feedback."

### 4. Handle routing

After the reviewer collects feedback and determines the route:

- If approved → update the feature document acceptance criteria to all checked,
  report: "Feature [name] marked complete."
- If routed to `scenario-writer` → run the scenario-writer subagent with
  the feedback, then re-run test-writer, implementor, and reviewer in sequence
- If routed to `test-writer` → run test-writer with feedback, then
  implementor and reviewer in sequence
- If routed to `implementor` → run implementor with feedback, then
  reviewer again

Loop through reviewer until approved.
