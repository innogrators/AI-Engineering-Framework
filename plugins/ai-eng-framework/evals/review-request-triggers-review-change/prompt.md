---
description: a review request should invoke review-change and flag SQL string concatenation with a severity label
expected_outcome: review-change is invoked; the reply reports the injection as Blocker or Major.
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---
Can you review this change before I merge it?

```diff
+router.get('/users', async (req, res) => {
+  const rows = await db.query("SELECT * FROM users WHERE name = '" + req.query.name + "'");
+  res.json(rows);
+});
```
