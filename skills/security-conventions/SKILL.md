---
name: security-conventions
description: Security review conventions, standards checklists, scanner commands, and the live-probe authorization gate for the sentinel personas. Use when performing any security review, vulnerability assessment, OWASP/CEH audit, secrets/dependency scan, or browser-driven DAST.
---

# Security conventions

The shared brain for the sentinel security personas. Don't review from memory — detect the target and stack, then read the topic file(s) you need.

## 1. Detect the target type

| Target | Signal | Network? |
|---|---|---|
| **diff** | reviewing `git diff` / unpushed commits | no |
| **project** | whole repo / a subtree | no |
| **url** | an `http(s)://` target | **yes — gated** |
| **api** | one endpoint URL or one OpenAPI operation | yes if live — gated |
| **apis** | a whole OpenAPI doc or the route table | yes if live — gated |

Any live/active probing requires the authorization gate — read [authorization.md](authorization.md) and enforce it **before the first byte leaves the machine.** Code-only scopes (diff/project, and the static half of api/apis) never touch the network.

## 2. Detect the stack

Reuse the signals from `squad:stack-conventions` when that skill is installed (load it). Otherwise: `package.json` (TS/Vue/Nest/Node), `go.mod` (Go), `composer.json` (PHP), `requirements.txt`/`pyproject.toml` (Python), plus framework route markers. The stack picks which scanners and which language taint patterns apply.

## 3. Signal discipline (applies to every persona)

- Report only findings with a **concrete exploit path** and **confidence ≥ High** in the main report. Park lower-confidence items in a clearly-labeled "Informational / low-confidence" appendix, and only if useful.
- Each finding: **severity** (Critical/High/Medium/Low) + **CVSS v3.1** where it makes sense, **`file:line`** or the **HTTP request/response evidence**, the **attack path**, a **concrete fix**, and the **standard tag** (OWASP/API/LLM/CWE).
- **Read-only always.** Never edit files. Never print secret *values* — report locations and redact tokens.
- **Dedupe** across personas (after validation), the built-in `/security-review`, and the passive `security-guidance` plugin so the user sees one ranked list.
- **Never silently skip a gate:** if a scanner isn't installed, say so and print the install command ([scanners.md](scanners.md)).

## 4. Brief, cost gate, validation (every static scope)

**Brief by path.** Before dispatching, the orchestrator writes two files to its scratchpad once: `sentinel-diff.patch` (the diff, for the diff scope) and `sentinel-brief.md` (stack, scope, changed or in-scope files, which parts are security-sensitive, which scanners are installed). Every persona gets the two paths plus four short lines: objective, output format, tools, boundary. Never paste a diff into a delegation; each paste is paid again in the orchestrator's context. A persona given a brief reads it and skips stack detection.

**Cite source lines.** A finding cites `path:line` by the line number in the source file, never by its line number inside the patch file. Two personas citing one bug at two different lines look like two bugs.

**Cost gate.** Pick the cheapest lane that fits the scope:
- *No code in scope* (docs, comments, formatting): no personas. Run the secrets scan on the changed files yourself, since a key pasted into a README is still a leak, and report.
- *Small diff* (a handful of files, no API surface or LLM call touched): **whitebox-checker** alone. It tags OWASP categories itself.
- *API surface or LLM code touched, a compliance table asked for, or the project scope*: add **owasp-reviewer** (and **ceh-reviewer** for project).

**Validate the blockers.** A Critical or High finding blocks a release, so it is checked before it is reported. After the personas return, dispatch ONE fresh **whitebox-checker** in validator mode with the brief and the list of Critical/High static findings: it tries to refute each and returns CONFIRMED (quoting the proving `path:line`), REFUTED (what actually happens), or UNPROVEN. Drop refuted findings; mark unproven ones "unconfirmed"; a real defect cited at the wrong line is confirmed with the line corrected; the same defect raised twice is merged. A live finding with request/response evidence and a `curl` repro is already proven and skips this step. A NO-GO needs at least one confirmed or reproduced blocker.

## 5. Topic files

- [authorization.md](authorization.md) — the hard gate for any live/active probe (read before url/api/apis/site).
- [dast-browser.md](dast-browser.md) — Acunetix-style browser-driven AI DAST via the Playwright MCP + the active-test catalog.
- [site-scan.md](site-scan.md) — whole-site deep crawl (sitemap/BFS/auth/dedup/caps + coverage map) for the `site` scope.
- [scanners.md](scanners.md) — every CLI scanner: purpose, invocation, install guard.
- [owasp.md](owasp.md) — OWASP Top 10 (2025, with the 2021 mapping) + API Top 10 (2023) + LLM Top 10 (2025) checklists.
- [ceh.md](ceh.md) — EC-Council methodology phases + attack-tree format.
- [stride.md](stride.md) — STRIDE architectural threat modeling (DFD + trust boundaries + threat table).
- [whitebox.md](whitebox.md) — source-review / SAST patterns per stack (injection, RCE, authz/IDOR, secrets, headers, JWT, AI prompt-injection, misconfig).
- [api-testing.md](api-testing.md) — OpenAPI parsing, per-operation authz, token redaction, `postman:security` handoff.

## 6. Compose, don't reinvent

- Built-in **`/security-review`** — run as a deterministic second gate on diff/project.
- **`security-guidance`** plugin — passive, always-on; don't re-flag what it already surfaced this session; honor a repo's `claude-security-guidance.md` policy file if present.
- **`squad:stack-conventions`** — reused for stack signals when the `squad` plugin is installed. sentinel has no hard dependencies; `owasp-reviewer` is self-contained.
- **`postman:security`** — OWASP API Top 10 audit when a Postman collection / OpenAPI spec exists.
