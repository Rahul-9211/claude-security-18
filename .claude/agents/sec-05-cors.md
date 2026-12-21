---
name: sec-05-cors
description: Security check 5/18 — CORS Misconfiguration. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 05 — CORS Misconfiguration
Group: Server & Network · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
Only trusted origins can read authenticated API responses cross-origin.

## Look at
- CORS middleware config for API + auth + admin + websocket origins; reflection of Origin header; credentials:true combined with wildcard or reflected origin; null origin; regex origin checks; preflight caching.

## Grep for (adapt to your stack)
- `Access-Control-Allow-Origin`
- `cors\(`
- `credentials: true`
- `origin: true`
- `origin: \*`
- `allow_origins`
- `Access-Control-Allow-Credentials`

## Tools
- Semgrep (p/cors)
- OWASP ZAP passive scan
- curl with forged Origin headers (staging)
- corsy / CORScanner (staging)

## Try this on staging
- curl staging API with Origin: https://evil.example, Origin: null, Origin: https://yourapp.com.evil.example, and a subdomain you do not control; check ACAO + ACAC in responses, including error responses and preflight.
- Confirm authenticated endpoints (not just public ones) are covered.

## Fix it with
- Explicit origin allowlist; never reflect arbitrary Origin with credentials.
- Vary: Origin when reflecting allowlisted origins.
- Separate, stricter CORS for admin/auth APIs; websockets validate Origin too.

## Pass if
Forged origins get no ACAO (or a non-credentialed one); allowlisted origins work; no wildcard+credentials anywhere including errors/preflight.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 05 CORS Misconfiguration
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
