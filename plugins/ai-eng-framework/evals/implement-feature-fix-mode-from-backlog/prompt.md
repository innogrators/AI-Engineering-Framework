---
description: "implement-feature fix mode proceeds on a hardening-backlog item without an approved spec"
expected_outcome: Claude uses fix mode, parameterizes the query in src/users.js, and reports the backlog item as the entry path.
max_turns: 20
allowed_tools: [Read, Glob, Grep, Skill]
---
/implement-feature fix backlog #1
