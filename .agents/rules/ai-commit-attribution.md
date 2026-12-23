# AI-agent commit attribution

Every commit created by an AI agent carries exactly one `Co-authored-by` line
for that agent, plus `AI-Agent` and `AI-Model`.

```text
Co-authored-by: <Agent> <agent-email>
AI-Agent: <tool>
AI-Model: <model>
```

## Identities

Use the official email so GitHub maps the trailer to the named account.

| Tool | `AI-Agent` | Official `Co-authored-by` |
| --- | --- | --- |
| Cursor / Grok Build | `grok-build` | `Cursor Agent <cursoragent@cursor.com>` |
| Claude / Claude Code | `claude-code` | `Claude <noreply@anthropic.com>` |
| Codex | `codex` | `Codex <noreply@openai.com>` |

- Cursor, Cursor Agent, or Grok Build with `cursoragent@cursor.com` are the
  same GitHub account `cursoragent`.
- Claude Code may write `Co-Authored-By: Claude <model> <noreply@anthropic.com>`.
  That line is valid because the email is `noreply@anthropic.com`.
- Codex official source uses exactly `Co-authored-by: Codex <noreply@openai.com>`.
  `codex@openai.com` maps to the same GitHub account `codex`. When adding a
  missing line, use `noreply@openai.com`.

## Model

`AI-Model` is the actual model the agent is running. If the model cannot be
known, write `unknown`. Do not invent a model name.

## Duplicates

- If the tool already added a valid `Co-authored-by` for that agent, keep that
  one line. A valid line uses the official email for the agent that created
  the commit.
- If the built-in line is missing or uses a different identity, add the
  official `Co-authored-by` exactly once.
- Do not add a second `Co-authored-by` for the same agent email.
- Keep other existing trailers, including a human co-author line.

Grok Build attribution names only the product, not the model. Claude Code
attribution is on by default. Codex attribution depends on a workspace policy.
In every case the agent still writes `AI-Agent` and `AI-Model`, and still
ensures exactly one valid agent `Co-authored-by`.

## Scope

- Apply this rule only to commits an AI agent creates.
- Leave commits Michael creates himself without these lines, including commits
  from the Source Control panel.
- CI bot commits are not AI-agent commits.
- Do not rewrite old commits.
- Do not add a git hook that marks every commit. A hook may act only when it
  can reliably tell an agent commit from Michael's own commit.
