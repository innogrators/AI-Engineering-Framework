# Changelog

All notable changes to the plugins in this marketplace. Format loosely follows
[Keep a Changelog](https://keepachangelog.com); versions are the marketplace's.

## [1.4.0] - 2026-10-08
### Added
- Repository CI (`.github/workflows/validate.yml`): `claude plugin validate --strict` for the marketplace and every plugin, shell/YAML/JSON syntax checks for the templates and manifests, and a guard that fails a PR which changes a plugin without bumping its `plugin.json` version (and the marketplace version). The framework now runs its own enforcement layer.
- Plugin eval suite for `ai-eng-framework` (`plugins/ai-eng-framework/evals/`): `/implement-feature` must refuse to build without an APPROVED spec; review and security requests must trigger `review-change` / `secure-coding`; an unrelated question must trigger no skill. Runs cost real model calls, so CI runs them only on manual dispatch.
- `effort` pins on every agent (judgment lenses `high`, mechanical lenses `low`) — a second cost lever next to the model pin.
- Path-scoped auto-activation (`paths:` frontmatter) for `secure-coding` (auth/session/token/upload/mail/secret paths) and `unit-testing` (test files and directories).
- `license`, `homepage`, and `keywords` in all plugin manifests.

### Changed
- `Task` tool references renamed to `Agent` in `orchestrated-review` and `harden-audit` (renamed in Claude Code 2.1.63; the old name still works as an alias).
- Install instructions use the one-step `/plugin install <name> --marketplace innogrators/AI-Engineering-Framework` form (Claude Code 2.1.275+); the two-step form stays documented for older versions.
- "Model tiers & cost" now documents what the `sonnet`/`haiku` aliases resolve to (Sonnet 5.5 / Haiku 5.5 on the Anthropic API; older generations on Bedrock/Vertex), the `effort` tiering, and `CLAUDE_CODE_SUBAGENT_MODEL(_FORCE)`.
- CI templates: `actions/checkout@v7`, `actions/setup-node@v7` (Node 24), `actions/setup-python@v7`.
- `review-change` trigger text now explicitly covers snippets pasted into the chat. Found by the new eval suite: on a four-line inline diff the skill fired in 0 of 4 runs with the old description and in 3 of 3 with the new one.

### Fixed
- Stale plugin manifest versions: `ai-eng-framework` and `ai-eng-reviewers-extended` still reported 1.2.0 although 1.3.1 changed the extended agents. Plugin versions are now core 1.4.0, extended 1.4.0, hardening 1.1.0.

## [1.3.1] - 2026-07-02
### Changed
- Model tiering sharpened (#1): `deployment-reviewer` and `documentation-writer` moved from `sonnet` to `haiku` — both are mechanical checklist/transcription lenses. Judgment lenses stay on `sonnet`.
- New "Model tiers & cost" section in the repo README: documents that every agent pins its model (none inherits the session model), the sonnet/haiku tiering rationale, and how to override a pin per project via `.claude/agents/`.

## [1.3.0] - 2026-06-11
### Added
- New plugin `ai-eng-hardening` (1.0.0), the brownfield entry path: `/harden-audit` (full-codebase audit producing `docs/hardening-backlog.md`), `/reverse-spec` (as-is specs of actual behavior), `/characterization-tests` (freeze behavior before refactoring), an as-is spec template, and a coverage-ratchet CI variant (`.coverage-baseline`; gates only forbid getting worse). Requires `ai-eng-framework`.

## [1.2.0] - 2026-06-11
### Added
- MIT license (the repository is public).
- `spec-approval-guard` CI job: a PR that flips a spec to `Status: APPROVED` must not contain changes outside `specs/` — approval happens in a separate, reviewed PR.
- `requirement-traceability` CI job: PR title/body must reference a requirement ID (`FR-`/`NFR-`) or declare `No-Req: trivial`.
- `templates/ci/CODEOWNERS` template: owner review required for `specs/` changes, making `Status: APPROVED` an enforced human decision instead of a trusted text line.
- Template-drift note in the READMEs: copied templates are snapshots and need a manual diff after framework updates.

### Changed
- Consolidated the extended reviewers from 8 to 6 agents: `code-quality-reviewer` and `backend-engineer` merged into `maintainability-reviewer` (their checks overlapped the core `review-change` lens; one agent per distinct lens keeps multi-agent token cost justified).
- CI template documents that the gate concept is portable to GitLab CI / Azure DevOps.
- Documented the deliberate `model: sonnet`/`haiku` pinning in the reviewer agents.

## [1.1.0] - 2026-06-11
### Added
- Enforcement templates: CI quality-gates workflow (GitHub Actions) and opt-in spec-gate hooks for strict spec-first mode.
- Missing `design.template.md` and `adr.template.md`.
- Performance/scale and observability lenses in `design-architecture` and `deployment-prep`.

### Changed
- Repository restructured: repo root is the marketplace, so `/plugin marketplace add <git-url>` works directly.
- `code-review` skill renamed to `review-change` (collision with Claude Code's built-in `/code-review`).
- Subagents no longer reference skills they cannot load: core agents read the skill file via `${CLAUDE_PLUGIN_ROOT}` with inline fallback; extended agents are self-contained.
- Lifecycle gates check `Status: APPROVED` lines instead of file existence; approval is explicitly human-set.
- Project-specific examples (printer/label/CSV) genericized.

### Removed
- Duplicated root copies of `CLAUDE.base.md` and `language-and-commits.md`.

## [1.0.0]
### Added
- Initial set: lifecycle skills (write-spec, design-architecture, implement-feature, qa-review, deployment-prep, orchestrated-review), quality skills (code-review, unit-testing, secure-coding), 3 core reviewer agents, 8 extended reviewer agents, project templates, and the feature workflow.
