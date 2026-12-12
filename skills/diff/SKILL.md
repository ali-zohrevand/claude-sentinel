---
name: diff
description: Security-review the latest changes — uncommitted (staged+unstaged) plus unpushed commits. White-box + OWASP + secrets + dependency scan on the changed code, blocking findings validated by a fresh reviewer, consolidated into one severity-ranked report. No network.
argument-hint: [base ref — defaults to the upstream/origin HEAD]
---

Security review of the **latest changes** (scope: **$ARGUMENTS** or auto-detected). Read-only, no network — this is a code review of what you're about to push.

Already read for you:
- Changed files: !`git diff --stat HEAD 2>/dev/null | tail -25 || true`
- Unpushed commits: !`git log --oneline @{upstream}..HEAD 2>/dev/null | head -10 || true`
- Manifests: !`ls package.json go.mod composer.json requirements.txt pyproject.toml 2>/dev/null | tr '\n' ' ' || true`

## 1. Build the diff scope (deterministic)

Load `sentinel:security-conventions`. Capture the diff once into `sentinel-diff.patch` in your scratchpad:
- Uncommitted: `git diff HEAD` (staged + unstaged) and `git status --porcelain`.
- Unpushed commits: `git diff @{u}..HEAD` if an upstream exists, else `git diff $ARGUMENTS..HEAD`, else fall back to `git diff origin/main...HEAD`.

Write `sentinel-brief.md` next to it: the stack, the changed files, which of them are security-sensitive (auth, data access, input handling, secrets, external or LLM calls), whether dependency manifests changed, and which scanners are installed. The review is scoped to the changed files and their immediate context, not the whole repo.

## 2. Cost gate

Follow the cost gate in the conventions (section 4):
- **No code changed** (docs, comments, formatting): dispatch no persona. Run the secrets scan on the changed files yourself, report it, and give the verdict.
- **Small diff:** **whitebox-checker** alone.
- **API surface or LLM code touched, or a large diff:** whitebox-checker and **owasp-reviewer** in ONE message (parallel, read-only).

Each persona gets the brief path, the diff path, and four lines: objective, output format, tools, boundary. Never paste the diff into a delegation. whitebox-checker also runs secrets (gitleaks/trufflehog) and the dependency audit if manifests changed.

## 3. Second gate

When a persona ran, also run the built-in **`/security-review`** (its native scope is the branch diff) and fold its findings in.

## 4. Validate the blockers

If any finding is Critical or High, dispatch ONE fresh **whitebox-checker** in validator mode with the brief, the diff path, and the list. Drop what it refutes; mark what it cannot prove as unconfirmed. No Critical or High findings: skip this step.

## 5. Consolidate

A tiny, clear result you can state yourself (clean, or one confirmed finding) needs no consolidator. Otherwise dispatch **security-advisor** with the validated findings to dedupe and produce ONE severity-ranked report (confidence ≥ High in the main list; rest in an appendix). End with **GO / NO-GO** for pushing; a NO-GO needs a confirmed blocker. Say which lane you took and which scanners ran or were skipped. If the `ReportFindings` tool is available, also report the findings through it. If `--json` was requested, also emit the JSON array.
