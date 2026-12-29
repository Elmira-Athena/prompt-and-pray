---
name: security-audit
description: Use before shipping or merging changes touching auth, permissions, payments, public APIs, user input, file uploads, database queries, or secrets — or when the user asks for a security review or OWASP check.
---

# Security Audit

Evidence-first security review of a diff, PR, or target module before shipping.

**Core principle:** Every finding must cite `file:line` and a concrete exploit
path. Never claim code is "secure" without explicitly listing every attack
surface checked. Always redact any real secret or token as `<REDACTED>`.

## Scope First

1. Pin what is being audited:
   - **Branch / PR:** `git diff --merge-base <base>` + untracked files.
   - **Module / Repo:** the files named by the user (trace entrypoints → handlers → data layer).
2. Identify the trust boundaries crossed (unauthenticated user, authenticated
   tenant/user, webhook caller, third-party API, filesystem/DB).

## High-Signal Checklist

Check every applicable surface — skip surfaces not present in the scope and
note them as N/A:

### 1. AuthN, AuthZ & IDOR
- Every sensitive route/action enforces authentication AND object-level
  authorization (never trust client-supplied `userId`, `orgId`, `role`, or
  `isAdmin` without verifying ownership on the server).
- JWT/session checks verify signature, algorithm (no `none`), expiration, and
  audience/issuer; password/token comparisons use constant-time equality.
- Admin/internal endpoints are not reachable through missing middleware or
  route-ordering bugs.

### 2. Injection & Traversal
- **SQL / NoSQL:** Parameterized queries only — flag any string interpolation
  into SQL or unvalidated objects passed directly into Mongo/ORM filters
  (`$ne`, `$where`, mass assignment).
- **Command / Code:** No unsanitized user input in `exec`, `eval`, `spawn`
  with `shell: true`, or dynamic template rendering (SSTI).
- **Path Traversal:** User-controlled filenames/paths are normalized and
  verified to stay inside the intended base directory (`..` blocked).

### 3. XSS, CSRF & CORS
- No unescaped user input in `dangerouslySetInnerHTML`, `innerHTML`, `v-html`,
  raw HTML templates, or `href`/`src` (`javascript:` / `data:` URLs).
- Cookie-authenticated state-changing endpoints enforce CSRF protection and
  `HttpOnly`, `Secure`, `SameSite` cookie flags.
- CORS never combines wildcard/reflected arbitrary `Origin` with
  `Access-Control-Allow-Credentials: true`.

### 4. SSRF & Open Redirect
- Server-side `fetch`/HTTP calls using user-supplied URLs enforce scheme/host
  allowlists and block loopback/private/metadata IP ranges
  (`127.0.0.1`, `10.0.0.0/8`, `169.254.169.254`, `::1`).
- Redirect targets (`next`, `redirect_uri`, `returnTo`) are validated against
  an allowlist or relative-path-only check (blocking `//evil.com`).

### 5. Secrets & Sensitive Data Exposure
- No hardcoded API keys, private keys, signing secrets, or credentials in code,
  tests, or committed `.env` files.
- Logs, error responses, and stack traces never leak secrets, tokens, or PII.
- API/DB queries project only required fields (no returning password hashes,
  reset tokens, or internal fields).

### 6. Abuse, File Uploads & Dependencies
- Auth, OTP, password reset, webhook, and expensive endpoints have rate
  limiting / idempotency / signature verification (e.g., Stripe/GitHub HMAC).
- File uploads enforce size limits, server-side content/extension validation,
  safe storage outside webroot, and non-executable serving.
- If lockfiles changed, run the ecosystem audit command (`npm audit`,
  `pip-audit`, `cargo audit`, etc.) and report High/Critical CVEs.

## Output Format

Present findings cleanly in three sections — never bury a confirmed
vulnerability inside generic hardening advice:

```markdown
## Confirmed Vulnerabilities
- **[Critical|High|Medium|Low]** `path/to/file:line` — <vulnerability name>
  - **Exploit path:** <concrete step-by-step how an attacker abuses it>
  - **Minimal fix:** <exact targeted remediation>

## Hardening Recommendations
- *(Defense-in-depth improvements that are not directly exploitable today)*

## Surfaces Checked & Clean
- <explicit list of checked surfaces with no issues found, or N/A>
```

## Rules
- **No fabricated findings:** Only report vulnerabilities you directly verified
  in the code.
- **No speculative rewrites:** Recommend the smallest targeted fix that closes
  the vulnerability.
- **Zero silent omissions:** Account for every applicable surface in the
  checklist.
