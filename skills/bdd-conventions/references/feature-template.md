# Feature Template

File: `.craft/features/[feature-name].md`

```markdown
# Feature: [Name]

## Epic
[Epic name] — `.craft/epic.md`

## Stack
Language: [from stack.md]
Test runner: [from stack.md]
BDD framework: [from stack.md or "none"]
Test file convention: [e.g. *.test.ts, test_*.py]

## Value
As a [role], I want [capability], so that [benefit].

## Acceptance criteria
- [ ] [Criterion 1 — behaviour-based, no implementation detail]
- [ ] [Criterion 2]

## Scope — what this slice includes
- [The full vertical: UI / API / domain / persistence — only what is needed]

## Domain terms used
[Terms from ubiquitous-language.md referenced in this feature]

## New terms proposed
| Term | Proposed definition | Status |
|------|---------------------|--------|
| [Term] | [Definition] | proposed |

## Notes

### Confirmed decisions
- [Technical decision surfaced during slicing and agreed]

### Known unknowns
- [Assumption or dependency that needs a spike or verification before build]

### Failure modes
- [How this slice fails and what the user or system sees]

### Deferred Scenarios
[Populated by the pipeline from test-impact-reviewer notes]
```
