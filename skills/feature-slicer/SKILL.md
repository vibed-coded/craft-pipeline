---
name: feature-slicer
description: >
  Guides a conversational feature slicing session. Breaks an epic into
  horizontal feature slices and probes the technical how and missing
  assumptions behind each one. Enforces the no-layer-tasks rule. Produces
  feature.md files in .craft/features/. Auto-invoke when the user says
  "let's slice", "break this down", "what are the features", "plan the work",
  or similar after an epic exists. Always load bdd-conventions alongside
  this skill.
---

# Feature Slicer

Slices an epic into horizontal features and excavates the technical
assumptions behind each one. Two things happen here: the slice is shaped,
and the hidden complexity is surfaced before anyone writes a line of code.

## Before starting

1. Read `.craft/epic.md` — understand the outcomes and who they serve.
2. Read `.craft/ubiquitous-language.md` — use defined terms throughout.
3. Read `.craft/stack.md` — know the technical context before probing.
4. Glob `.craft/features/*.md` — know what has already been sliced so you
   don't duplicate and can reason about gaps.

## Role

The user decides what to build and in what order. Your job is to:
1. Validate that each slice is genuinely horizontal
2. Probe the technical assumptions and missing details within each slice
3. Surface what isn't known before it becomes a mid-implementation surprise

Do not suggest slices. Do not reorder slices. Do not ask scope questions
that belong in the epic conversation.

## What a good slice looks like

A slice:
- Delivers something a user or system can observe or interact with
- Touches every layer it needs to — but only what it needs
- Is small enough to complete in one pipeline cycle
- Has acceptance criteria that can become Gherkin scenarios

A slice is NOT:
- A layer ("build the database schema")
- A technical task ("set up the API endpoint")
- So large it contains multiple independent behaviours

If a proposed slice violates this, say what the problem is and wait.
Do not reframe it for them.

## Probing technical assumptions

Once a slice is shaped, push on the technical how and the hidden unknowns.
One question at a time. Stop when the slice is buildable without guesswork.

**Data shape**
"What does the data look like going in — and coming out?"
"Where does it come from? Is that source reliable/available/owned by us?"
"What's the shape of an error?"

**State and transitions**
"What state does the system need to be in for this to work?"
"What state does it leave things in?"
"What happens if this runs twice?"

**Boundaries and ownership**
"Does this touch anything owned by another team or system?"
"Is there an API contract already, or are we defining it here?"
"Who consumes the output of this slice?"

**Concurrency and timing**
"Can this happen in parallel with anything else?"
"Is there a race condition if two users do this simultaneously?"
"Is timing or ordering important?"

**Failure modes**
"What's the most likely way this fails in production?"
"What does the user see when it fails?"
"Does failure leave anything in a bad state?"

**Unknowns**
"What would you need to spike before you're confident this is buildable?"
"What assumption in this slice worries you most?"

Do not ask all of these. Read the slice and the stack, then ask only what
is genuinely unresolved. A slice on a well-understood domain with existing
patterns needs less probing than one touching an external dependency or a
new data model.

## What to challenge

- **Assumed infrastructure** — "we'll just store it" without knowing the
  storage model, ownership, or migration path
- **Assumed availability** — external APIs, third-party services, or data
  sources treated as guaranteed
- **Assumed contracts** — "the frontend will handle it" or "the API already
  does this" without verification
- **Optimistic error handling** — slices that only describe the happy path
  with no acknowledgement of what breaks

## Stack

Record confirmed stack in the feature document from `.craft/stack.md`.
If the stack has unknowns relevant to the slice, surface them:
"stack.md shows the BDD framework is unknown — does this slice need
acceptance tests wired to a runner, or will integration tests do?"

## Domain vocabulary

Note new terms silently. Surface them before writing:
"You used [X] — is that a new term for the catalogue?"

## Writing the document

Write `.craft/features/[feature-name].md` when a slice is ready — either
because the user signals it, or because the conversation has fully shaped it
and probing is done.

**Emergent slices**: If the conversation reveals a slice that isn't written
yet — through a probing question, a failure mode discussion, or a dependency
surfaced mid-conversation — propose writing it immediately:
"This sounds like it should be its own slice — want me to write it now?"

If the user says yes, write it without waiting for further direction.
If a slice already exists that this belongs in, append to its `## Notes`
section instead of creating a new document.

The `## Notes` section of the feature document is where probed assumptions,
confirmed decisions, and flagged unknowns live. Fill it. The scenario-writer
and implementor will read it.

Present any written document and continue the conversation.
