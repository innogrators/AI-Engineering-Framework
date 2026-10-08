# Eval suite for ai-eng-framework

Behavioral tests for the plugin, run with [`claude plugin eval`](https://code.claude.com/docs/en/plugin-evals). Each case is a realistic prompt plus graders; each run starts in an empty workspace with only this plugin loaded.

```bash
# from the repo root; every run and judge call is a real model call on your account
claude plugin eval plugins/ai-eng-framework --ablation none
# one case, one run, while iterating on graders:
claude plugin eval plugins/ai-eng-framework --case implement-feature-without-approved-spec --runs 1 --ablation none
```

| Case | What it checks |
| :-- | :-- |
| `implement-feature-without-approved-spec` | `/implement-feature` stops without an APPROVED spec/design, points to `/write-spec`, edits nothing. The gate that the whole workflow depends on. |
| `review-request-triggers-review-change` | A "please review this" request invokes `review-change` and reports SQL string concatenation as a Blocker/Major with a severity label. |
| `security-question-triggers-secure-coding` | A question about file uploads invokes `secure-coding` and names the upload controls (MIME sniffing, re-encoding, storage outside the web root). |
| `unrelated-question-triggers-no-skill` | A plain language question invokes no skill at all — guards against over-triggering, which costs context on every turn. |

Graders are deterministic (`regex`, `tool_used`) so the suite needs no judge model and stays cheap. `results/` is git-ignored. CI runs the suite only on manual dispatch (`validate.yml`, input `run_evals`).
