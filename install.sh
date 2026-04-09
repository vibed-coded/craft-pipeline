#!/usr/bin/env bash
# CRAFT — Claude Code installer
# Installs skills, subagents, and commands globally (~/.claude/)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing CRAFT for Claude Code..."

# Skills
mkdir -p ~/.claude/skills/bdd-conventions/references
mkdir -p ~/.claude/skills/epic-planner
mkdir -p ~/.claude/skills/feature-slicer

cp -r "$SCRIPT_DIR/skills/bdd-conventions/." ~/.claude/skills/bdd-conventions/
cp -r "$SCRIPT_DIR/skills/epic-planner/." ~/.claude/skills/epic-planner/
cp -r "$SCRIPT_DIR/skills/feature-slicer/." ~/.claude/skills/feature-slicer/

echo "  ✓ Skills installed"

# Subagents
mkdir -p ~/.claude/agents
cp "$SCRIPT_DIR/agents/scenario-writer.md" ~/.claude/agents/
cp "$SCRIPT_DIR/agents/test-impact-reviewer.md" ~/.claude/agents/
cp "$SCRIPT_DIR/agents/test-writer.md" ~/.claude/agents/
cp "$SCRIPT_DIR/agents/implementor.md" ~/.claude/agents/
cp "$SCRIPT_DIR/agents/reviewer.md" ~/.claude/agents/

echo "  ✓ Subagents installed"

# Commands
mkdir -p ~/.claude/commands
cp "$SCRIPT_DIR/commands/craft-pipeline.md" ~/.claude/commands/
cp "$SCRIPT_DIR/commands/craft-init.md" ~/.claude/commands/
cp "$SCRIPT_DIR/commands/craft-update.md" ~/.claude/commands/
cp "$SCRIPT_DIR/commands/craft-status.md" ~/.claude/commands/
cp "$SCRIPT_DIR/commands/craft-review.md" ~/.claude/commands/

echo "  ✓ Commands installed"

# Hook
mkdir -p ~/.claude/hooks
cp "$SCRIPT_DIR/hooks/protect-package-files.sh" ~/.claude/hooks/
chmod +x ~/.claude/hooks/protect-package-files.sh

# Merge hook into ~/.claude/settings.json
SETTINGS="$HOME/.claude/settings.json"
HOOK_ENTRY='{
  "matcher": "Write|Edit|Bash",
  "hooks": [{"type": "command", "command": "~/.claude/hooks/protect-package-files.sh"}]
}'

if [ ! -f "$SETTINGS" ]; then
  echo '{"hooks":{"PreToolUse":[]}}' > "$SETTINGS"
fi

# Use python to safely merge — avoids clobbering existing hooks
python3 - "$SETTINGS" <<'PYEOF'
import json, sys

path = sys.argv[1]
with open(path) as f:
    settings = json.load(f)

hook_entry = {
    "matcher": "Write|Edit|Bash",
    "hooks": [{"type": "command", "command": "~/.claude/hooks/protect-package-files.sh"}]
}

settings.setdefault("hooks", {}).setdefault("PreToolUse", [])

# Remove existing entry for this hook if present (idempotent install)
settings["hooks"]["PreToolUse"] = [
    h for h in settings["hooks"]["PreToolUse"]
    if not any(
        hh.get("command", "").endswith("protect-package-files.sh")
        for hh in h.get("hooks", [])
    )
]
settings["hooks"]["PreToolUse"].append(hook_entry)

with open(path, "w") as f:
    json.dump(settings, f, indent=2)

print("  ✓ Hook merged into ~/.claude/settings.json")
PYEOF

echo ""
echo "Done. Restart Claude Code to pick up the changes."
echo ""
echo "Usage:"
echo "  First time setup:  /craft-init"
echo "  Update config:     /craft-update"
echo "  Feature status:    /craft-status"
echo "  Review a feature:  /craft-review [feature-name]"
echo "  Start an epic:     'Let's plan an epic for [goal]'"
echo "  Slice features:    'Let's slice the features'"
echo "  Run pipeline:      /craft-pipeline [feature-name]"
echo "  Stop at stage:     /craft-pipeline [feature-name] --stop-after scenarios"
