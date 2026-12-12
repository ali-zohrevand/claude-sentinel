# Changelog

## 0.3.0

Requires Claude Code 2.1.323 or later.

### Added

- **Validated findings.** Every Critical/High finding from a static scope is checked by one fresh `whitebox-checker` in validator mode before it is reported. Refuted findings are dropped; a NO-GO needs a confirmed or reproduced blocker.
- **Cost gate.** No code changed → secrets scan only, no personas. A small diff → `whitebox-checker` alone. API or LLM code, or the project scope → the full fan-out.
- **Brief by path.** The diff and a brief are written to the scratchpad once and passed by path; findings cite source-file lines, not patch lines.
- **Eval suite.** An injectable diff is caught and blocks the push; a docs-only diff dispatches no persona; a live URL is not probed without the authorization phrase.
- Turn caps and a 1-hour prompt-cache TTL on every persona.

### Changed

- OWASP Top 10 moved from the 2021 list to the 2025 list everywhere, with a 2021 mapping for policies that still cite it.
- The eight scopes moved from `commands/` to `skills/<scope>/SKILL.md`. The slash names are unchanged.

### Fixed

- `owasp-reviewer` was told to delegate to `squad:security-owasp`, which a subagent cannot do. It is now self-contained.
