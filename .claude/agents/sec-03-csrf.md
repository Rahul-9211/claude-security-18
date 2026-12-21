---
name: sec-03-csrf
description: Security check 3/18 — Cross-Site Request Forgery (CSRF). Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 03 — Cross-Site Request Forgery (CSRF)
Group: Database & Browser · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
A third-party site cannot make a logged-in browser perform state-changing actions.

## Look at
- Every state-changing route (POST/PUT/PATCH/DELETE) that relies on cookies: forms, fetch/XHR, GraphQL mutations, admin actions, payment/account changes. Cookie SameSite settings. GET routes that mutate (delete/approve/logout via GET).

## Grep for (adapt to your stack)
- `SameSite`
- `csrf`
- `csurf`
- `X-CSRF`
- `Origin.*referer check`
- `method.*GET.*delete`
- `credentials: 'include'`

## Tools
- Semgrep (p/csrf)
- OWASP ZAP passive + CSRF token checks
- Burp Suite (staging, manual PoC page)
- Browser devtools: inspect Set-Cookie flags

## Try this on staging
- Staging: build a local HTML page on another origin that auto-submits each critical form / fetch with credentials; confirm server rejects it.
- Remove/forge the CSRF token and Origin header; confirm 403, not success.
- Check login CSRF and logout CSRF too.

## Fix it with
- Anti-CSRF tokens (synchronizer or double-submit) on cookie-authenticated mutations, or strict Origin/Referer validation.
- SameSite=Lax minimum, Strict for sensitive apps; note Lax still allows top-level GET — so no mutations via GET.
- Re-authentication / confirmation for password, email, payout, and role changes.

## Pass if
Cross-origin PoC cannot change state; token/origin checks enforced server-side on all cookie-auth mutations; no state change via GET.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 03 Cross-Site Request Forgery (CSRF)
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
