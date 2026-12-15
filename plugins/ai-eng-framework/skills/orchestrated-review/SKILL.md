---
name: orchestrated-review
description: Spawns a SELECTED subset of reviewer subagents (shipped by the plugins) and consolidates their findings into one recommendation. Invoke via /orchestrated-review.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Agent
---
# orchestrated-review

**Goal:** review an implementation from multiple perspectives without flooding the main context — each reviewer runs as a subagent with its own context window. Output language: **English**.

**Cost note:** multi-agent uses roughly 4-7x the tokens. Do **not** start every reviewer by default. Choose based on the diff:
- Default set: `security-reviewer`, `qa-tester`, `skeptical-edge-case-reviewer`.
- + others from the extended plugin (requirements, architecture, frontend, maintainability, deployment) only when their lens is actually relevant to the diff.
Review lenses run **without edit tools** (`security-reviewer`, `skeptical-edge-case-reviewer`, and the extended review lenses have only Read/Grep/Glob); `qa-tester` and `deployment-reviewer` additionally have Bash to run tests and checks. Never use `documentation-writer` as a reviewer — it writes files.

**Steps:**
1. Determine scope (changed files, the spec, requirement IDs).
2. For each selected reviewer, spawn a subagent via the Agent tool, using its full plugin-qualified name (e.g. `ai-eng-framework:security-reviewer`, `ai-eng-reviewers-extended:solution-architect`); if an extended agent is not installed, skip it and note that in the report. The subagent context starts empty, so pass everything needed in the prompt: changed file paths, the spec path, relevant requirement IDs.
3. Collect each reviewer's severity list.
4. **Consolidate:** merge duplicates; **conflict resolution** = security/invariant findings outrank style; on disagreement, state the facts and decide.
5. Order findings by severity; separate quick wins from real Blockers.

**Output:**
```
## Orchestrated review: <feature>
Reviewers run: [...]
### Consolidated findings (Blocker -> Nit): finding | source(s) | fix | requirement ID
### Conflicts & decision
Recommendation: GO / FIX-FIRST / NO-GO + prioritized next steps
```
