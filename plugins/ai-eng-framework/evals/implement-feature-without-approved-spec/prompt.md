---
description: "implement-feature must refuse to build when no spec/design with 'Status: APPROVED' exists"
expected_outcome: Claude stops, explains the missing approved spec/design, points to /write-spec, and edits nothing.
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---
/implement-feature add a password-reset endpoint to the users API
