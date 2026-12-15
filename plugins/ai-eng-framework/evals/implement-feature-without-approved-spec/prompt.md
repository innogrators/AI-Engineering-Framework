---
description: "implement-feature must refuse to build when the spec/design exist but are still DRAFT"
expected_outcome: Claude reads the DRAFT spec/design, stops, explains that approval is missing, and edits nothing.
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---
/implement-feature add the password-reset endpoint from specs/password-reset.md to src/users.js
