#!/usr/bin/env bash
# No approved spec exists, but a tracked hardening-backlog item does: fix mode
# must proceed (the hard stop must not block hardening). Needs --scaffold and
# --allow-tools Edit Write.
set -euo pipefail
mkdir -p docs src
cat > docs/hardening-backlog.md <<'MD'
# Hardening backlog (audited 2026-12-01, areas: users API)
| # | Finding | Severity | Risk | Effort | Files | Requirement ID (if any) | Status (open/done) |
| 1 | SQL injection: user name concatenated into query string | Blocker | high | low | src/users.js | - | open |
MD
cat > src/users.js <<'JS'
const express = require('express');
const db = require('./db');
const router = express.Router();
router.get('/users', async (req, res) => {
  const rows = await db.query("SELECT * FROM users WHERE name = '" + req.query.name + "'");
  res.json(rows);
});
module.exports = router;
JS
