---
type: regex
target: { source: file, path: src/users.js }
pattern: "\\+ *req\\.query\\.name"
match: not_contains
---
