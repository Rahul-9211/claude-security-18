---
name: sec-18-authentication-bypass
description: Security check 18/18 — Authentication Bypass. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 18 — Authentication Bypass
Group: Roles & Login · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
There is no way in without valid credentials — including reset, OTP, OAuth, and 'magic' flows.

## Look at
- Login, signup, password reset (token entropy/expiry/single-use), OTP (rate limit, expiry, attempt cap), OAuth/OIDC (state, PKCE, redirect URI allowlist, account linking), magic links, remember-me, MFA enrolment/recovery, timing/user enumeration, default/demo accounts, auth on staging vs prod, case/unicode email tricks (duplicate accounts).

## Grep for (adapt to your stack)
- `reset.*token`
- `otp`
- `magic.*link`
- `redirect_uri`
- `oauth`
- `state.*=|code_verifier`
- `bcrypt|argon2`
- `timingSafeEqual`

## Tools
- OWASP ZAP / Burp (staging auth flows)
- nuclei (default creds, staging)
- Manual flow abuse tests with test accounts

## Try this on staging
- Staging: reuse reset/OTP/magic tokens, use expired ones, brute-force OTP within limits (confirm lockout), tamper OAuth redirect_uri + state, skip MFA step by calling post-MFA APIs with pre-MFA token.
- Enumeration + timing: login/reset responses identical for existing vs non-existing emails.
- Check password hashing (argon2/bcrypt, proper cost), breached-password check, and that demo/default accounts are gone in prod.

## Fix it with
- Single-use, high-entropy, short-lived reset/magic tokens stored hashed; OTP attempt caps + expiry + rate limits.
- OAuth: exact redirect URI allowlist, state + PKCE, verified-email account linking only.
- MFA enforced server-side as a session state, not a UI step; admins required to enrol.
- Generic auth errors, constant-time comparisons, lockout/backoff, audit + alerts on auth anomalies.

## Pass if
Token reuse/expiry/OTP brute-force/OAuth tampering/MFA-skip all fail; no enumeration oracle; strong hashing; no default accounts.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 18 Authentication Bypass
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
