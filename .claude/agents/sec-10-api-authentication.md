---
name: sec-10-api-authentication
description: Security check 10/18 — API Authentication. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 10 — API Authentication
Group: API & Payments · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
Every API endpoint authenticates, and object-level access is checked per user/tenant (no IDOR/BOLA).

## Look at
- Route inventory vs auth middleware coverage (forgotten /admin, /internal, debug, GraphQL, websocket, file download endpoints), IDOR: change IDs in URL/body and access others' data, tenant isolation, API keys per client + rotation, rate limiting on auth + expensive endpoints, verbose errors / user enumeration.

## Grep for (adapt to your stack)
- `router\.(get|post|put|delete)`
- `app\.(get|post)`
- `@GetMapping`
- `authorize`
- `isAuthenticated`
- `req.user`
- `params.id`
- `findById\(req`

## Tools
- OWASP ZAP / Burp (staging, two test accounts)
- Semgrep (authz rules)
- nuclei (exposed panels/debug endpoints)
- Postman/Newman authz test collection

## Try this on staging
- Two-account test: as User B, request User A's resources by ID (read, update, delete, export, download) across REST + GraphQL + websockets.
- No-token / expired-token / other-tenant-token on every route from the inventory; confirm 401/403, including 'internal' and debug routes.
- Enumerate: password reset / signup responses must not reveal whether an email exists.

## Fix it with
- Deny-by-default auth middleware; explicit public-route allowlist reviewed in PRs.
- Object-level authorization on every fetch: scope queries by owner/tenant ID from the token, never from client input.
- Rate limits + lockout/backoff on login, OTP, reset, and AI/expensive endpoints; audit log auth failures.

## Pass if
Route inventory fully covered; two-account IDOR tests all denied; no enumeration oracle; rate limits proven on auth endpoints.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 10 API Authentication
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
