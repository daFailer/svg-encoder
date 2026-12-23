# SVG Encoder agent guide

## AI-agent commit attribution

Before creating a Git commit, follow `.agents/rules/ai-commit-attribution.md`.

@.agents/rules/ai-commit-attribution.md

## Side branch names

- Branch from up-to-date `main` unless the user explicitly names another base.
  Never commit directly on `main`; merge changes through a reviewed PR.
- After any required tool prefix, use `#<issue-number>_<english-kebab-case-summary>`
  for work tied to a known GitHub issue (for example `#123_fix-preview-build`).
  Otherwise use today's date: `YYYY-MM-DD_<english-kebab-case-summary>`
  (for example `2026-12-09_fix-preview-build`). Do not guess an issue number
  or append an agent run ID such as `-099a`. A tool prefix is not a waiver
  for the rest of the name.
- Before a push or opening or updating a PR, run `git branch --show-current`
  and verify the actual remote destination and PR head match the convention.
  An API-only workflow must check its actual branch/ref instead. Do not push
  or open a PR on a noncompliant branch.
- If a cloud tool already created a noncompliant branch, start on a correctly
  named working branch from the verified base, keeping any existing work
  intact. Do not rename or delete a published branch. If the tool cannot use
  the correct working branch, stop before push or PR and report the constraint.
- When exact names are required for cloud runs, create the compliant branch
  before launch and choose it as the working branch, not just the base.
