# Documentation Rules (generic)

Documentation is part of the Definition of Done. Update in the same change (all in English):
- **README:** when a setup/run step changes.
- **Env example file:** for every new config/secret variable.
- **API docs:** for every new/changed endpoint (method, path, DTO, role).
- **Changelog:** one entry per feature (what/why, requirement IDs).
- **ADR (`docs/adr/NNNN-title.md`):** for non-trivial architecture decisions (context, decision, consequence, alternatives).
- **Assumptions log** (`docs/assumptions.md`: date, assumption, rationale, spec/requirement ID, status open/confirmed/rejected): when a new default assumption is made and not yet confirmed in the spec.
- **Code comments:** explain the *why*, not the *what*.

Checked by: `review-change` (Docs = Done) and, if the extended plugin is installed, the `documentation-writer` agent. Reference material, not loaded automatically — copy what you need into the project `CLAUDE.md`.
