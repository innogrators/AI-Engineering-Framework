---
name: implement-feature
description: Implements a feature strictly from an approved spec and design, or a bounded fix for a tracked finding. Forbids implementing on guesswork. Invoke via /implement-feature.
disable-model-invocation: true
---
# implement-feature

Output language: **English** (code, comments, commit messages). Argument: `$ARGUMENTS`.

**Preconditions (hard stop) — exactly one entry path must hold:**

- **Feature mode:** `specs/<feature>.md` AND `specs/<feature>.design.md` exist, and **both contain a `Status: APPROVED` line** (check it — existence alone is not approval).
- **Fix mode:** the request names a tracked finding that already defines the correct behavior:
  - a numbered item in `docs/hardening-backlog.md` (from `/harden-audit`), or
  - a review/QA finding (Blocker/Major/Minor) against a feature whose spec is already `Status: APPROVED`, or
  - a bug where the intended behavior is stated by an APPROVED spec's requirement ID.

  Fix mode restores intended, secure, or spec-conformant behavior. It **must not add or change product behavior** beyond that. If the fix needs a new requirement, a changed requirement, or a design decision -> it is a feature: STOP and point to `/write-spec`.

If neither path holds -> **STOP** and point to `/write-spec` / `/design-architecture` or to the pending approval. Never implement on guesswork. An as-is spec (`Status: AS-IS`) never satisfies feature mode.

**Procedure:**
1. **Plan first** (plan-before-code): derive the concrete file-change list from the design (feature mode) or the finding (fix mode) and show it before editing.
2. **File analysis:** read affected files; capture existing functions/contracts before changing anything. In fix mode, check for characterization tests on the affected path; if none exist on a critical path, suggest `/characterization-tests` first.
3. **Change strategy:** smallest possible diffs; do not touch unrelated files; change public signatures only if the spec requires it.
4. **Honor domain invariants** from project `CLAUDE.md` (e.g. centralized state changes, audit on every write, deny-by-default authorization, input validation).
5. **Tests** alongside the code per the `unit-testing` skill, including negative cases. In fix mode, add a test that fails without the fix.
6. **Protect existing behavior:** run the project's test command before finishing; never turn green tests red. A failing characterization test is a STOP signal, not a test to adjust.
7. **Docs & commits in English:** Conventional Commits, imperative mood; update affected docs. In fix mode, mark the backlog item / finding as done and reference it in the commit.

**Final report (required):** entry path used (feature / fix + finding reference); changed files + purpose; requirement IDs or finding IDs covered; new tests; open items/assumptions; migration notes; next step (`/qa-review` for features; `qa-tester` for fixes).
