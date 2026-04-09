---
description: >
  Updates .craft/stack.md with the project's language, test runner, and BDD
  framework. Run after /craft-init when the stack was unknown, or any time the
  stack changes. Usage: /craft-set-stack
allowed-tools: Read, Write, Bash, Glob
---

# BDD Set Stack

Updates `.craft/stack.md` with current or user-provided stack information.

## Steps

### 1. Check .craft/ exists

If `.craft/stack.md` does not exist, tell the developer to run `/craft-init` first.

### 2. Show current state

Read and display the current contents of `.craft/stack.md` so the developer
can see what is recorded.

### 3. Re-run detection

Run detection across all manifest files that exist:

```
package.json        → JavaScript/TypeScript + npm/yarn/pnpm
pyproject.toml      → Python + pytest/poetry
go.mod              → Go + godog or stdlib
Cargo.toml          → Rust + cucumber-rs or stdlib
pom.xml             → JVM + JUnit/Cucumber-JVM
build.gradle        → JVM + JUnit/Cucumber-JVM
*.csproj / *.sln    → .NET + xUnit/SpecFlow
Gemfile             → Ruby + RSpec/Cucumber
mix.exs             → Elixir + ExUnit
```

For each found, check for BDD-specific dependencies:
- `package.json`: look for `@cucumber/cucumber`, `vitest`, `jest`, `mocha`
- `pyproject.toml` / `requirements.txt`: look for `pytest-bdd`, `behave`
- `go.mod`: look for `github.com/cucumber/godog`
- `Cargo.toml`: look for `cucumber`
- `pom.xml`: look for `cucumber-java`, `junit`
- `Gemfile`: look for `cucumber`, `rspec`

Also check for test file conventions by globbing:
- `**/*.test.ts`, `**/*.spec.ts`, `**/*.test.js`
- `test_*.py`, `*_test.go`, `*_test.rs`
- `**/*.feature` (existing Gherkin files indicate BDD framework in use)

### 4. Present findings and confirm

Show what was detected:

```
Detected:
  Language:         TypeScript
  Test runner:      Vitest
  BDD framework:    none found
  Test convention:  *.test.ts alongside source

Is this correct? If anything is wrong or missing, say so and I will update it.
```

Wait for the developer to confirm or correct. Do not write until confirmed.

### 5. Write updated stack.md

Overwrite `.craft/stack.md` with confirmed values:

```markdown
# Stack

Updated: [date]

Language: [value]
Test runner: [value]
BDD framework: [value or "none — write acceptance tests as [runner] tests"]
Test file convention: [value]
Gherkin features directory: [e.g. features/, test/features/, or "none"]

## Notes
[Any corrections or context the developer provided]
```

### 6. Confirm

```
.craft/stack.md updated.

All subagents will use this stack going forward.
```
