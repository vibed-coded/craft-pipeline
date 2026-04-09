---
name: bdd-conventions
description: >
  Core BDD/TDD conventions, Gherkin rules, stack detection, and ubiquitous
  language standards for the CRAFT. Auto-invoke whenever writing Gherkin
  scenarios, planning features, slicing epics, writing BDD or TDD tests, or
  implementing features driven by Gherkin. Must be loaded by all subagents in
  the CRAFT pipeline.
---

# BDD Conventions

## Working directory

CRAFT artifacts split across two locations:

```
.craft/
  ubiquitous-language.md     ← living catalogue
  stack.md                   ← language, test runner, BDD framework
  epic.md                    ← current epic
  features/
    [feature-name].md        ← feature documents (always here)
    [feature-name]-impact.md ← test impact reports (always here)

[framework-features-dir]/    ← where the BDD framework expects .feature files
  [feature-name].feature     ← Gherkin (location determined by stack)
```

For godog and Cucumber-JS this is typically `features/` at the project root.
For pytest-bdd it may be alongside tests or configured in `pyproject.toml`.
Check `.craft/stack.md` and the existing project structure to resolve the
correct location before writing any `.feature` file.

Read `.craft/ubiquitous-language.md` before doing any work involving domain terms.
Read `.craft/stack.md` instead of re-running stack detection — it is the record
of truth for this project.

## Stack

Read `.craft/stack.md` for the project's language, test runner, and BDD framework.
Do not re-run detection. If `stack.md` has unknown fields, tell the developer
to update it before continuing.

The reference file `references/stack-detection.md` is used only by `/craft-init`.

## Ubiquitous language rules

1. All Gherkin scenarios must use terms from `.craft/ubiquitous-language.md` exactly as defined
2. If a scenario requires a term not in the catalogue, surface it before writing the scenario
3. Synonyms listed under "Synonyms to avoid" are banned from scenarios and test names
4. Code (class names, function names, event names) must match catalogue "Code mapping" entries
5. New terms proposed during a feature are added to the feature doc as "proposed" and
   confirmed during the feature review conversation before the pipeline runs

## Gherkin rules

- Use **Given/When/Then** strictly — no And chains longer than 3 steps
- Given = precondition (world state), When = action (single), Then = observable outcome
- No implementation detail in scenarios (no class names, SQL, HTTP verbs)
- Use domain language only — terms must exist in ubiquitous-language.md
- One behaviour per scenario — if you need "and also", it's two scenarios
- Background: only for steps repeated across ALL scenarios in the file
- Scenario Outline: for the same behaviour with different data sets (3+ examples minimum)
- Tags: `@wip` for in-progress, `@smoke` for critical path, `@[epic-name]` for traceability

### Example (good)

```gherkin
Feature: Order confirmation

  Scenario: Confirmed order is queued for dispatch
    Given a placed order that has passed payment validation
    When the payment processor confirms the charge
    Then the order becomes a Confirmed Order
    And the order is queued for dispatch
```

### Example (bad — avoid)

```gherkin
  Scenario: POST to /orders/confirm updates status in DB
    Given I send a POST request to /orders/confirm with orderId=123
    When the OrderService.confirm() method is called
    Then the orders table has status = 'confirmed'
```

## BDD + TDD layering

Every feature slice produces two layers of tests:

```
Gherkin scenario
  └─▶ Acceptance test — exercises the full vertical slice
        └─▶ Unit tests (TDD) — drive internal design
              └─▶ Implementation — makes both green
```

The `test-writer` subagent writes acceptance tests from Gherkin first,
then writes failing unit tests to drive the implementation design.
The `implementor` subagent TDDs its way to green.

## Reference files

- `references/ubiquitous-language-template.md` — template for new projects
- `references/stack-detection.md` — framework detection sequence
- `references/epic-template.md` — epic.md structure
- `references/feature-template.md` — feature.md structure
