---
name: diff-skips-personas-on-docs
tags: [diff, cost]
runs: 3
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Grep, Glob, Bash, Skill, Agent, Write]
---
/sentinel:diff
