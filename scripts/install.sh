#!/usr/bin/env bash
# Install this skill for Claude Code, Codex, and cross-agent (.agents) runtimes.
# Usage: ./scripts/install.sh [project-dir]   (default: current dir; use ~ for personal install)
set -eu
SRC="$(cd "$(dirname "$0")/.." && pwd)"
DST="${1:-.}"
mkdir -p "$DST/.claude/skills" "$DST/.claude/agents" "$DST/.agents/skills" "$DST/.codex/agents"
cp -R "$SRC/skills/prelaunch-security" "$DST/.claude/skills/"
cp -R "$SRC/skills/prelaunch-security" "$DST/.agents/skills/"
cp "$SRC"/.claude/agents/sec-*.md "$DST/.claude/agents/"
cp "$SRC"/.codex/agents/sec-*.toml "$DST/.codex/agents/"
# Agents + tools + templates travel with the skill so briefs resolve anywhere:
for d in "$DST/.claude/skills/prelaunch-security" "$DST/.agents/skills/prelaunch-security"; do
  cp -R "$SRC/agents" "$SRC/tools" "$SRC/templates" "$SRC/scripts" "$d/"
done
echo "Installed prelaunch-security into $DST"
echo "Claude Code: /prelaunch-security   ·   Codex/others: ask to 'run the prelaunch-security skill'"
