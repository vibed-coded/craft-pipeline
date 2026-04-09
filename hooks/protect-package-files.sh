#!/usr/bin/env bash
# protect-package-files.sh
#
# Blocks any Write, Edit, or Bash tool use that would modify dependency
# manifests or run package manager commands that alter dependencies.
#
# Exit 2 = block the action (stderr is shown to Claude as the reason)
# Exit 0 = allow

set -euo pipefail

# Read tool input JSON from stdin
INPUT=$(cat)

TOOL_NAME=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool_name',''))" 2>/dev/null || echo "")

# ─── Package manifest files ───────────────────────────────────────────────────
# These files must never be written or edited by an agent.
PACKAGE_FILES=(
  "package.json"
  "package-lock.json"
  "yarn.lock"
  "pnpm-lock.yaml"
  "go.mod"
  "go.sum"
  "Cargo.toml"
  "Cargo.lock"
  "pyproject.toml"
  "requirements.txt"
  "Pipfile"
  "Pipfile.lock"
  "pom.xml"
  "build.gradle"
  "build.gradle.kts"
  "settings.gradle"
  "settings.gradle.kts"
  "*.csproj"
  "*.sln"
  "composer.json"
  "composer.lock"
  "Gemfile"
  "Gemfile.lock"
  "mix.exs"
  "mix.lock"
)

# ─── Package manager commands that alter dependencies ─────────────────────────
BLOCKED_COMMANDS=(
  "npm install"
  "npm i "
  "npm add"
  "npm remove"
  "npm uninstall"
  "yarn add"
  "yarn remove"
  "pnpm add"
  "pnpm remove"
  "pnpm install"
  "go get"
  "go mod tidy"
  "go mod download"
  "cargo add"
  "cargo remove"
  "pip install"
  "pip uninstall"
  "pipenv install"
  "pipenv uninstall"
  "poetry add"
  "poetry remove"
  "mvn install"
  "gradle dependencies"
  "dotnet add package"
  "dotnet remove package"
  "composer require"
  "composer remove"
  "bundle add"
  "bundle remove"
  "mix deps.get"
)

block() {
  local reason="$1"
  echo "" >&2
  echo "╔══════════════════════════════════════════════════════════════╗" >&2
  echo "║          ⛔  DEPENDENCY CHANGE BLOCKED BY HOOK  ⛔           ║" >&2
  echo "╠══════════════════════════════════════════════════════════════╣" >&2
  echo "║                                                              ║" >&2
  printf  "║  %-60s║\n" "$reason" >&2
  echo "║                                                              ║" >&2
  echo "║  Dependency changes require developer approval.              ║" >&2
  echo "║  Document what change is needed and why in your report,      ║" >&2
  echo "║  then stop. The developer will handle this manually.         ║" >&2
  echo "║                                                              ║" >&2
  echo "╚══════════════════════════════════════════════════════════════╝" >&2
  echo "" >&2
  exit 2
}

# ─── Check Write and Edit: inspect file path ──────────────────────────────────
if [[ "$TOOL_NAME" == "Write" || "$TOOL_NAME" == "Edit" ]]; then
  FILE_PATH=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
ti = d.get('tool_input', {})
print(ti.get('file_path', ti.get('path', '')))
" 2>/dev/null || echo "")

  BASENAME=$(basename "$FILE_PATH")

  for pattern in "${PACKAGE_FILES[@]}"; do
    # Handle glob patterns like *.csproj
    if [[ "$pattern" == *"*"* ]]; then
      if [[ "$BASENAME" == ${pattern} ]]; then
        block "Attempted to $TOOL_NAME: $FILE_PATH"
      fi
    else
      if [[ "$BASENAME" == "$pattern" ]]; then
        block "Attempted to $TOOL_NAME: $FILE_PATH"
      fi
    fi
  done
fi

# ─── Check Bash: inspect command string ───────────────────────────────────────
if [[ "$TOOL_NAME" == "Bash" ]]; then
  COMMAND=$(echo "$INPUT" | python3 -c "
import sys, json
d = json.load(sys.stdin)
ti = d.get('tool_input', {})
print(ti.get('command', ''))
" 2>/dev/null || echo "")

  for blocked in "${BLOCKED_COMMANDS[@]}"; do
    if echo "$COMMAND" | grep -qF "$blocked"; then
      block "Attempted package manager command: $blocked"
    fi
  done
fi

# All clear
exit 0
