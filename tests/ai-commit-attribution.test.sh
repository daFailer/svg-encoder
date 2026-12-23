#!/usr/bin/env bash
# The shared AI-agent commit attribution rule must be loaded by Cursor, Codex,
# and Claude through this repository's entry files, without copying the policy.
set -Eeuo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
shared=".agents/rules/ai-commit-attribution.md"
shared_path="$root/$shared"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

expect_file() {
  [[ -f "$1" ]] || fail "missing file $1"
}

expect_contains() {
  local haystack="$1"
  local needle="$2"
  local label="$3"
  [[ "$haystack" == *"$needle"* ]] || fail "$label is missing ${needle@Q}"
}

expect_missing() {
  local haystack="$1"
  local needle="$2"
  local label="$3"
  [[ "$haystack" != *"$needle"* ]] || fail "$label unexpectedly contains ${needle@Q}"
}

loads_shared_rule() {
  local content="$1"
  [[ "$content" == *"$shared"* || "$content" == *"@${shared}"* ]]
}

loads_agents_md() {
  local content="$1"
  [[ "$content" == *"AGENTS.md"* || "$content" == *"@AGENTS.md"* || "$content" == *"@../AGENTS.md"* ]]
}

expect_file "$shared_path"
shared_text="$(cat "$shared_path")"

expect_contains "$shared_text" "Co-authored-by:" "shared rule"
expect_contains "$shared_text" "AI-Agent:" "shared rule"
expect_contains "$shared_text" "AI-Model:" "shared rule"
expect_contains "$shared_text" "cursoragent@cursor.com" "shared rule"
expect_contains "$shared_text" "noreply@anthropic.com" "shared rule"
expect_contains "$shared_text" "noreply@openai.com" "shared rule"
expect_contains "$shared_text" "grok-build" "shared rule"
expect_contains "$shared_text" "claude-code" "shared rule"
expect_contains "$shared_text" "codex" "shared rule"
expect_contains "$shared_text" "unknown" "shared rule"
expect_contains "$shared_text" "exactly one" "shared rule"

# Codex reads AGENTS.md. Cursor / Grok Build also loads AGENTS.md.
expect_file "$root/AGENTS.md"
agents_text="$(cat "$root/AGENTS.md")"
loads_shared_rule "$agents_text" || fail "AGENTS.md does not load $shared"
expect_missing "$agents_text" "cursoragent@cursor.com" "AGENTS.md"
expect_missing "$agents_text" "noreply@anthropic.com" "AGENTS.md"
expect_missing "$agents_text" "noreply@openai.com" "AGENTS.md"

# Cursor project rules, when present, must point at the shared rule.
if [[ -d "$root/.cursor/rules" ]]; then
  cursor_hit=0
  shopt -s nullglob
  for rule in "$root/.cursor/rules"/*; do
    rule_text="$(cat "$rule")"
    if loads_shared_rule "$rule_text"; then
      cursor_hit=1
      expect_missing "$rule_text" "cursoragent@cursor.com" "$rule"
    fi
  done
  shopt -u nullglob
  [[ "$cursor_hit" -eq 1 ]] || fail ".cursor/rules does not load $shared"
fi

if [[ -f "$root/.cursorrules" ]]; then
  cursorrules_text="$(cat "$root/.cursorrules")"
  loads_shared_rule "$cursorrules_text" || fail ".cursorrules does not load $shared"
  expect_missing "$cursorrules_text" "cursoragent@cursor.com" ".cursorrules"
fi

# Claude reads CLAUDE.md or .claude/CLAUDE.md. Current Claude Code can also
# read AGENTS.md when no CLAUDE.md exists; this repo keeps a CLAUDE.md entry
# so sessions that only load CLAUDE.md still reach the shared rule.
claude_entry=""
if [[ -f "$root/CLAUDE.md" ]]; then
  claude_entry="$root/CLAUDE.md"
elif [[ -f "$root/.claude/CLAUDE.md" ]]; then
  claude_entry="$root/.claude/CLAUDE.md"
else
  fail "missing Claude entry file CLAUDE.md or .claude/CLAUDE.md"
fi

claude_text="$(cat "$claude_entry")"
if loads_shared_rule "$claude_text"; then
  :
elif loads_agents_md "$claude_text"; then
  :
else
  fail "$claude_entry does not load AGENTS.md or $shared"
fi
expect_missing "$claude_text" "cursoragent@cursor.com" "$claude_entry"
expect_missing "$claude_text" "noreply@anthropic.com" "$claude_entry"
expect_missing "$claude_text" "noreply@openai.com" "$claude_entry"

echo "PASS: shared AI-agent attribution rule is loaded by Cursor, Codex, and Claude entry files"
