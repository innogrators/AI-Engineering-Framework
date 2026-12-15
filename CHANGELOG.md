# Changelog

All notable changes to the plugins in this marketplace. Format loosely follows
[Keep a Changelog](https://keepachangelog.com); versions are the marketplace's.

## [1.5.0] - 2026-12-10
Versions: core 1.5.0, extended 1.5.0, hardening 1.2.0. Driven by a critical review of 1.4.0.

### Upgrade notes (action required)
- **Re-copy your templates.** Copied files do not update with the plugin. Projects that copied `templates/ci/quality-gates.yml` must take the new version: the old `spec-approval-guard` could pass silently (SIGPIPE under `pipefail`). Projects using the spec-gate hook must replace `.claude/hooks/spec-gate.sh` and the hook entry in `.claude/settings.json` (the old setup failed open). Brownfield projects using `quality-gates-ratchet.yml` should re-copy it too. `/setup-project` shows a diff for every existing file.
- **More permission prompts.** `/implement-feature`, `/qa-review`, `/deployment-prep` and `/characterization-tests` no longer pre-approve `Bash`/`Edit`/`Write`. Allow the commands your project needs in its own `.claude/settings.json`.
- **Hook needs Claude Code 2.1.295+** for `onFailure: block`.

### Added
- `implement-feature` **fix mode**: a numbered `docs/hardening-backlog.md` item, or a finding against an already approved spec, is a valid entry condition for a bounded fix that restores intended behavior. Before, the hardening workflow and phase 10 ("fix findings") sent work through a hard stop that required an approved spec and design, so they could not proceed as documented.
- `/setup-project` skill: copies the project templates from the installed plugin (`${CLAUDE_PLUGIN_ROOT}/templates/`) into the project, never overwrites, and lists the placeholders left to fill. The README pointed at `plugins/ai-eng-framework/templates/`, which exists only in a clone of this repo.
- `ai-eng-hardening` declares `ai-eng-framework` as a plugin dependency.
- Phase 10a `/qa-review` in the feature workflow; phase 12 now requires its GO.
- Eval cases: the spec gate now runs against a scaffolded repo with DRAFT spec/design and source, with Edit/Write granted (before, the "edits nothing" graders could not fail); new cases for fix mode from a backlog item and for `write-spec` never setting APPROVED.
- Assumptions log defined (`docs/assumptions.md`); `review-change` checks Docs = Done.

### Changed
- Skills no longer pre-approve `Bash`, `Edit` or `Write` through `allowed-tools` (the field pre-approves, it does not restrict). Edits and commands go through the user's permission settings.
- Template references in skills use `${CLAUDE_PLUGIN_ROOT}/templates/...`; `write-spec` now uses `spec.template.md`.
- Reviewer and orchestrator texts state accurately which agents have Bash (`qa-tester`, `deployment-reviewer`) and that `documentation-writer` writes; agents are spawned by plugin-qualified name.
- `maintainability-reviewer` moved from `haiku`/`low` to `sonnet`/`medium`; `deployment-reviewer` gives a Go/No-Go recommendation, the decision stays in `/deployment-prep`; `security-reviewer` no longer claims to run a dependency audit it has no tool for.
- `secure-coding` `paths`: directory patterns (`**/auth/**` etc.) added; basename patterns tightened so `author.ts` or `tokenizer.py` no longer trigger it.
- `review-change` runs the project gates only when reviewing a repository change, not for a snippet pasted into the chat.
- `rules/*.md` say that they are reference material and are not loaded automatically.

### Fixed
- `spec-gate.sh` failed open: it resolved paths against the hook's cwd (an absolute path after a `cd`, or a symlinked project path, was allowed), the example config used a relative script path (exit 127 = non-blocking error), any prose mention of "Status: APPROVED" opened the gate, and `NotebookEdit` was not covered. It now resolves against `$CLAUDE_PROJECT_DIR`, anchors the status line, covers `NotebookEdit`, prefers `jq`, and the example config sets `onFailure: block` (Claude Code 2.1.295+). The header documents that Bash writes bypass it.
- Coverage ratchet compared strings (`80` vs `80.0` failed); it now compares numerically and reports a missing `.coverage-baseline`.
- CI templates: `cmd | grep -q` under the runner's `pipefail` could fail on SIGPIPE and silently skip the spec-approval guard; output is now captured first. `spec-approval-guard` matches an anchored status line. `github.base_ref` goes through `env:`. `permissions: contents: read`. `requirement-traceability` re-runs when the PR body is edited.
- Repo CI: marketplace validated with `--strict`; Claude Code CLI version pinned; the hook template is shellchecked; the version guard requires an *increased* version plus a CHANGELOG entry and ignores README/evals-only changes; unused `--judge-model` removed.
- README: outdated marketplace docs link, duplicate Subagents link.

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
