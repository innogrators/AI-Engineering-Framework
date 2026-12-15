---
name: review-change
description: Use whenever the user asks you to review, check, or look over code before merging — a pull request, branch, diff, or a snippet pasted into the chat — or asks for a code review or quality check. Reviews architecture, project domain invariants, validation, tests, and a security cross-check. (Named review-change to avoid colliding with Claude Code's built-in /code-review.)
---
# review-change

Review a change against the project `CLAUDE.md` (domain invariants, standards) and its spec. Output language: **English**.

**Procedure:**
1. If you are reviewing a branch/PR/diff in a repository with configured checks, run them first (typecheck, lint, tests + coverage, dependency audit); a red gate is a Blocker. For a snippet pasted into the chat, skip this step and say the gates were not run.
2. Review the diff against the checklist.
3. Report findings with severity and a concrete fix.

**Severity:** Blocker (do not merge) / Major (fix before merge) / Minor / Nit.

**Checklist:**
- **Layering:** logic in services, not controllers/route handlers/UI; controllers thin.
- **Domain invariants:** rules in project `CLAUDE.md` honored (e.g. centralized state changes, audit on writes, deny-by-default authorization). No scattered violations.
- **Validation & errors:** all input validated at the boundary; clear status codes; no swallowed errors.
- **Data access:** no N+1; no raw query string concatenation with untrusted input; migrations + seed updated when schema changes.
- **Security cross-check:** every endpoint guarded; object-level authorization; no secrets/PII in code or logs (deep dive -> `secure-coding`).
- **Tests:** new/changed logic tested incl. negative cases; coverage thresholds met (-> `unit-testing`).
- **Readability:** clear names, small functions, no dead/commented-out code, no unjustified `any`.
- **Language:** comments/identifiers in English.
- **Docs = Done:** affected docs (README, env example, API docs, changelog/ADR) updated in the same change.

**Output:**
```
## Change review: <branch/PR>
Gates: typecheck/lint/tests(cov%)/audit
### Blocker / Major / Minor / Nit  (each: file:line, finding, fix, requirement ID)
Verdict: mergeable after N Blockers/Major.
```
