---
name: sec-08-session-hijacking
description: Security check 8/18 — Session Hijacking. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 08 — Session Hijacking
Group: AI, Session & Keys · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
Sessions cannot be stolen, fixed, or replayed; logout and password change actually kill them.

## Look at
- Cookie flags (HttpOnly, Secure, SameSite, Path, expiry), session ID entropy/rotation on login & privilege change, JWT storage (localStorage vs cookie), JWT alg confusion/expiry/revocation, refresh-token rotation + reuse detection, concurrent sessions, logout invalidation server-side, session in URLs/logs.

## Grep for (adapt to your stack)
- `localStorage.*token`
- `sessionStorage.*token`
- `jwt.sign`
- `expiresIn`
- `cookie.*httpOnly`
- `session.*secret`
- `refreshToken`
- `alg.*none`

## Tools
- OWASP ZAP passive (cookie flags)
- jwt_tool (staging tokens)
- Burp Sequencer (token entropy, staging)
- Mozilla Observatory

## Try this on staging
- Staging: capture session cookie; check flags; reuse it after logout and after password change — must fail.
- Fixation: set a session ID pre-login, log in, confirm ID rotated.
- JWT: tamper payload/alg (none, RS256->HS256), expired token, token from another environment — all rejected.
- Check tokens never appear in URLs, logs, analytics, or error reports.

## Fix it with
- HttpOnly + Secure + SameSite cookies; short-lived access tokens, rotating refresh tokens with reuse detection.
- Rotate session ID on login/privilege escalation; server-side revocation on logout/password change/role change.
- Never store session tokens in localStorage (XSS = theft); pin JWT alg, verify iss/aud/exp, strong keys in KMS/secret manager.

## Pass if
Cookie flags correct; fixation impossible; logout/password-change revokes; tampered/expired JWTs rejected; no tokens in URLs/logs/localStorage.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 08 Session Hijacking
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
