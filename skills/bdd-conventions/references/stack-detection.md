# Stack Detection

Run this detection at the start of any subagent that needs framework awareness.
Read the first matching file found and record the result in your working context.

## Detection sequence

```
package.json        → JavaScript/TypeScript
  jest / vitest     → Jest / Vitest
  @cucumber/        → Cucumber-JS
  mocha             → Mocha
  jasmine           → Jasmine

pyproject.toml      → Python
  pytest            → pytest + pytest-bdd
  behave            → Behave

go.mod              → Go
  godog             → Godog (Cucumber for Go)
  testing           → stdlib testing

Cargo.toml          → Rust
  cucumber          → cucumber-rs
  #[test]           → stdlib tests

pom.xml / build.gradle → JVM
  junit             → JUnit
  cucumber-java     → Cucumber-JVM
  spock             → Spock

*.csproj / *.sln    → .NET
  xunit / nunit     → xUnit / NUnit
  SpecFlow          → SpecFlow
```

## Output format

Record as:
```
Language: TypeScript
Test runner: Vitest
BDD framework: none (write acceptance tests as describe/it blocks)
Test file convention: *.test.ts alongside source
```

## Gherkin runner mapping

| Framework     | Feature file runs via            |
|---------------|----------------------------------|
| Cucumber-JS   | `npx cucumber-js`                |
| pytest-bdd    | `pytest`                         |
| Godog         | `go test ./...`                  |
| cucumber-rs   | `cargo test`                     |
| Cucumber-JVM  | Maven/Gradle test phase          |
| SpecFlow      | `dotnet test`                    |
| None detected | Record in feature.md, ask user   |
