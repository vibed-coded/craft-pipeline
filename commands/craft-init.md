---
description: >
  Initialises the .craft/ working directory for a new project. Creates the
  folder structure, copies the ubiquitous language template, and confirms
  the stack. Run once at the start of a new project before planning any epics.
  Usage: /craft-init
allowed-tools: Read, Write, Bash, Glob
---

# CRAFT Init

Sets up the `.craft/` directory structure for this project.

## Steps

### 1. Check for existing setup

Run: `ls .craft/ 2>/dev/null`

If `.craft/` already exists and contains files, report what is already there
and stop — do not overwrite existing work.

### 2. Create directory structure

```bash
mkdir -p .craft/features
```

### 3. Create ubiquitous language catalogue

Write `.craft/ubiquitous-language.md` with the following content:

```markdown
# Ubiquitous Language

> Single source of truth for domain vocabulary.
> All Gherkin scenarios, test names, and implementation code must use
> these terms exactly as defined here.
> Updated during epic and feature conversations.

---

## How to Add an Entry

**[Term]**
Definition: What this concept means in the domain. Be precise. Note what it is NOT.
Code mapping: Class, function, event, or module name this maps to.
Synonyms to avoid: Terms that mean something similar but must not be used.
Introduced: Epic N — [epic name]

---

## Terms

<!-- Terms are added here as epics and features are defined -->
```

### 4. Detect stack

Read `package.json`, `go.mod`, `Cargo.toml`, `pyproject.toml`, `pom.xml`,
or `*.csproj` — whichever exists. Record findings.

### 5. Create stack record

Write `.craft/stack.md`:

```markdown
# Stack

Detected: [date]

Language: [detected or unknown]
Test runner: [detected or unknown]
BDD framework: [detected or none]
Test file convention: [e.g. *.test.ts, test_*.py, or unknown]

## Notes
[Anything relevant about the test setup]
```

If nothing is detected, write `unknown` for all fields — the feature-slicer
will ask the developer to fill it in.

### 6. Confirm

Report:

```
  ╔═══════════════════════════════════════════════════╗
  ║   C R A F T                                       ║
  ║   Capture · Review · Assert · Feature · Test      ║
  ╚═══════════════════════════════════════════════════╝

.craft/ initialised:

  .craft/
  ├── ubiquitous-language.md
  ├── stack.md
  └── features/             (empty, ready for feature documents)

Stack: [summary or "not detected — run /craft-set-stack"]

Next: describe your epic to get started.
```
