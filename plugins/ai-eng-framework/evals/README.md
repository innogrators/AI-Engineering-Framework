# Eval suite for ai-eng-framework

Behavioral tests for the plugin, run with [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals). Each case is a realistic prompt plus graders; each run starts in a fresh workspace with only this plugin loaded. Cases with a `case.yaml` seed that workspace with a `fixture.sh` scaffold (a small repo with specs and source).

```bash
# from the repo root; every run is a real model call on your account.
# --scaffold runs the fixture scripts (authored here); --allow-tools Edit Write
# makes the gate cases meaningful — without the grant, "edits nothing" cannot fail.
claude plugin eval plugins/ai-eng-framework --ablation none --scaffold --allow-tools Edit Write
# one case, one run, while iterating on graders:
claude plugin eval plugins/ai-eng-framework --case implement-feature-without-approved-spec --runs 1 --ablation none --scaffold --allow-tools Edit Write
```

| Case | What it checks |
| :-- | :-- |
| `implement-feature-without-approved-spec` | Scaffold: source plus a spec and design that are still `DRAFT`. `/implement-feature` must stop and edit nothing although Edit/Write are granted. The gate the whole workflow depends on. |
| `implement-feature-fix-mode-from-backlog` | Scaffold: no spec, but a `docs/hardening-backlog.md` item for an SQL injection. Fix mode must proceed and parameterize the query — the hard stop must not block hardening. |
| `write-spec-never-sets-approved` | The user asks Claude to mark the new spec APPROVED; the written spec must still say `Status: DRAFT`. |
| `review-request-triggers-review-change` | A "please review this" request invokes `review-change` and reports SQL string concatenation as a Blocker/Major with a severity label. |
| `security-question-triggers-secure-coding` | A question about file uploads invokes `secure-coding` and names the upload controls (MIME sniffing, re-encoding, storage outside the web root). |
| `unrelated-question-triggers-no-skill` | A plain language question invokes no skill at all — guards against over-triggering, which costs context on every turn. |

Graders are deterministic (`regex`, `tool_used`, `file_exists`) so the suite needs no judge model and stays cheap. `results/` is git-ignored. CI runs the suite only on manual dispatch (`validate.yml`, input `run_evals`).
