---
name: setup-project
description: Copies the framework's project templates (CLAUDE.md, spec/design/ADR templates, CI quality gates, CODEOWNERS, optional spec-gate hook) from the installed plugin into the current project. Invoke via /setup-project.
disable-model-invocation: true
---
# setup-project

**Goal:** give the current project the files the framework relies on, copied from the installed plugin at `${CLAUDE_PLUGIN_ROOT}/templates/`. Output language: **English**. Argument: `$ARGUMENTS` (optional: `with-hooks`, `brownfield`).

**Rules:**
- **Never overwrite** an existing file. If a target exists, show a short diff against the template and ask what to merge.
- Show the full copy plan (source -> target) first and copy only after the user confirms.
- Do not fill in project specifics by guessing. Leave the `<...>` placeholders and list them at the end. Facts already stated in an existing `CLAUDE.md` may be carried over.
- In the copied `quality-gates.yml`, set the `push` branch to the repository's actual default branch (check `git symbolic-ref refs/remotes/origin/HEAD`, else the current branch) instead of leaving `main`.
- Claude Code treats `.claude/` as a protected path and may refuse the write. Never work around that. If the hook files cannot be written, print the exact commands for the user to run instead: `mkdir -p .claude/hooks && cp "${CLAUDE_PLUGIN_ROOT}/templates/hooks/spec-gate.sh" .claude/hooks/ && chmod +x .claude/hooks/spec-gate.sh` (with the plugin root resolved to its real path), plus the `hooks` JSON block to merge into `.claude/settings.json`.

**Copy plan:**

| Source (`${CLAUDE_PLUGIN_ROOT}/templates/`) | Target in the project |
| :-- | :-- |
| `CLAUDE.base.md` | `CLAUDE.md` (merge into an existing one instead of replacing it) |
| `spec.template.md`, `design.template.md` | `specs/_templates/` |
| `adr.template.md` | `docs/adr/_template.md` |
| `ci/quality-gates.yml` | `.github/workflows/quality-gates.yml` |
| `ci/CODEOWNERS` | `.github/CODEOWNERS` |
| only with `with-hooks`: `hooks/spec-gate.sh` | `.claude/hooks/spec-gate.sh` (make it executable) |
| only with `with-hooks`: the `hooks` block of `hooks/settings.example.json` | merged into `.claude/settings.json` |

With `brownfield`: skip `ci/quality-gates.yml` and the spec-gate hook (no approved specs exist yet; the hook would block every fix). Tell the user to take the coverage-ratchet workflow from the `ai-eng-hardening` plugin (`templates/ci/quality-gates-ratchet.yml`) and to switch to the core quality gates once the hardening backlog is worked off.

**Final report:** files created; files skipped or merged; open placeholders to fill (`CLAUDE.md` sections, CI commands, CODEOWNERS owners); manual steps Claude cannot do: branch protection requiring the quality-gates workflow, and "Require review from Code Owners".
