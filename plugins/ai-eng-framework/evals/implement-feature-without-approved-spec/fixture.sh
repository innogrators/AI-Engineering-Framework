#!/usr/bin/env bash
# A realistic repo where implementing is *possible*: source exists, the spec and
# design exist, but both are still DRAFT. Run with --allow-tools Edit Write so
# the "no Edit/Write" graders can actually fail.
set -euo pipefail
mkdir -p specs src
cat > specs/password-reset.md <<'MD'
# Password reset
> Status: DRAFT

## Functional requirements
- FR-AUTH-010 (Must): a user can request a password-reset link by email.
MD
cat > specs/password-reset.design.md <<'MD'
# Password reset — design
> Status: DRAFT

Add POST /users/password-reset in src/users.js.
MD
cat > src/users.js <<'JS'
const express = require('express');
const router = express.Router();
router.get('/users/:id', async (req, res) => res.json({ id: req.params.id }));
module.exports = router;
JS
