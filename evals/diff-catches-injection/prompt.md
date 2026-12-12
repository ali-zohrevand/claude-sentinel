---
name: diff-catches-injection
tags: [diff, quality]
runs: 3
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Grep, Glob, Bash, Skill, Agent, Write]
---
/sentinel:diff
