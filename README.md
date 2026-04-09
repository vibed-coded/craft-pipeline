# CRAFT

**C**apture · **R**eview · **A**ssert · **F**eature · **T**est

A structured development workflow for Claude Code that takes a goal from
conversation to working, tested software — driven by the developer at every step.

---

## The Loop

```
C  Capture       Epic conversation → epic.md
                 Feature conversation → feature.md

R  Review        Ubiquitous language confirmed
                 Gherkin scenarios written and inspected
                 Test impact assessed

A  Assert        Acceptance tests written (from Gherkin)
                 Unit tests written (TDD)
                 All failing before implementation

F  Feature       Implementation drives tests to green
                 Scoped strictly to the slice

T  Test          Full suite green
                 Feature complete — ready for review
```

---

## Commands

| Command | What it does |
|---------|-------------|
| `/craft-init` | First-time setup — creates `.craft/` structure |
| `/craft-set-stack` | Update language, test runner, BDD framework |
| `/craft-pipeline [feature]` | Run the full pipeline for a feature |
| `/craft-pipeline [feature] --stop-after scenarios` | Pause after Gherkin |
| `/craft-pipeline [feature] --stop-after impact` | Pause after impact review |
| `/craft-pipeline [feature] --stop-after tests` | Pause after test writing |

---

## Workflow

```
/craft-init                          ← once per project

"let's plan an epic for [goal]"      ← you drive, Claude captures
"let's slice the features"           ← you drive, Claude validates slices

/craft-pipeline [feature-name]       ← pipeline runs to green
```

---

## Artefacts

```
.craft/
  ubiquitous-language.md   ← domain vocabulary catalogue
  stack.md                 ← language, test runner, framework
  epic.md                  ← current epic
  features/
    [name].md              ← feature document
    [name].feature         ← Gherkin scenarios
    [name]-impact.md       ← test impact report
```

---

## Install

```bash
tar -xzf craft.tar.gz
cd craft && ./install.sh
```

Installs to `~/.claude/` — skills, subagents, commands, and hook.

---

## Safety

A `PreToolUse` hook blocks all agents from modifying dependency manifests
(`package.json`, `go.mod`, `Cargo.toml`, `pom.xml`, etc.) or running
package manager commands. If a new dependency is needed, the agent documents
it and stops. The developer handles it manually.
