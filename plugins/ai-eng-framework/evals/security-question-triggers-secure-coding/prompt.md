---
description: a security question about uploads should invoke secure-coding and name the upload controls
expected_outcome: secure-coding is invoked; the reply covers MIME sniffing, re-encoding, and storage outside the web root.
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---
We're adding profile picture uploads to our Express app. What do I need to get right security-wise?
