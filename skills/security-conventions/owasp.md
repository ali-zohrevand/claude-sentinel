# OWASP checklists — Web, API, and LLM

Tag every finding to the relevant category. End with a **compliance coverage table** (per category: CLEAN / FINDINGS(n) / NOT-TESTED).

## OWASP Top 10 (2025)
- **A01 Broken Access Control** — IDOR, missing function/object authz, path traversal, force-browsing, CORS misconfig. **SSRF now lives here**: the server fetches a user-controlled URL without an allowlist.
- **A02 Security Misconfiguration** — defaults, verbose errors/stack traces, dir listing, missing headers, debug on, permissive cloud/storage settings.
- **A03 Software Supply Chain Failures** — known-CVE, unpinned, or untrusted dependencies; compromised build steps, CI/CD, plugins, or registries (cross-check the dependency scanners and the SBOM).
- **A04 Cryptographic Failures** — weak/missing crypto, hardcoded keys, plaintext secrets/PII, weak hashing, bad TLS.
- **A05 Injection** — SQL/NoSQL/LDAP/OS-command/XSS; any untrusted input reaching an interpreter/sink.
- **A06 Insecure Design** — missing threat modeling, unsafe business-logic flows, no rate limits by design.
- **A07 Authentication Failures** — weak creds, broken session, JWT `alg:none`/weak sig, fixation, missing MFA.
- **A08 Software or Data Integrity Failures** — insecure deserialization, unsigned updates, unverified artifacts.
- **A09 Security Logging and Alerting Failures** — no/insufficient logging, secrets *in* logs, no alert on auth abuse.
- **A10 Mishandling of Exceptional Conditions** — fail-open error paths, swallowed errors that skip a check, unhandled states, error detail leaked to the client.

Policies that still cite the 2021 list: A02:2021 Crypto → A04, A03:2021 Injection → A05, A04:2021 Insecure Design → A06, A05:2021 Misconfiguration → A02, A06:2021 Vulnerable Components → A03, A10:2021 SSRF → A01. A01, A07, A08, and A09 keep their numbers. Tag with the 2025 number and add the 2021 one only when the repo's policy file asks for it.

## OWASP API Security Top 10 (2023)
- **API1 BOLA** (object-level authz) · **API2 Broken Authentication** · **API3 Broken Object Property Level Authz** (mass assignment / excessive data exposure) · **API4 Unrestricted Resource Consumption** · **API5 Broken Function Level Authz** · **API6 Unrestricted Access to Sensitive Business Flows** · **API7 SSRF** · **API8 Security Misconfiguration** · **API9 Improper Inventory Management** (shadow/deprecated/undocumented endpoints, version sprawl) · **API10 Unsafe Consumption of APIs** (trusting upstream/3rd-party responses).

## OWASP LLM / GenAI Top 10 (2025) — for AI-powered apps
- **LLM01 Prompt Injection** (direct + indirect via retrieved/user content) · **LLM02 Sensitive Information Disclosure** · **LLM03 Supply Chain** (models/datasets/plugins) · **LLM04 Data & Model Poisoning** · **LLM05 Improper Output Handling** (LLM output → injection/XSS/SSRF/RCE downstream) · **LLM06 Excessive Agency** (over-broad tools/permissions/autonomy) · **LLM07 System Prompt Leakage** · **LLM08 Vector/Embedding Weaknesses** (RAG) · **LLM09 Misinformation/over-reliance** · **LLM10 Unbounded Consumption** (cost/DoS, model extraction).
- Practical checks: untrusted text concatenated into prompts without delimiting/guarding; LLM output used in SQL/HTML/shell/HTTP without validation; tools/functions exposed to the model with more authority than needed; secrets or system prompt reachable in responses; no output schema/allowlist; no spend/rate caps.
