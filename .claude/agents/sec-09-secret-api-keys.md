---
name: sec-09-secret-api-keys
description: Security check 9/18 — Secret API Keys & Secrets. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 09 — Secret API Keys & Secrets
Group: AI, Session & Keys · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
No secret is in code, git history, client bundles, mobile apps, or logs — and leaked ones are rotated.

## Look at
- Repo + full git history, .env committed, frontend bundle (NEXT_PUBLIC_/VITE_ vars), mobile app strings, Docker images, CI logs/artifacts, error pages, source maps, third-party keys with excessive scope (OpenAI, Stripe secret, AWS, DB URLs, JWT secrets, webhook secrets).

## Grep for (adapt to your stack)
- `sk-`
- `AKIA`
- `ghp_`
- `xoxb-`
- `-----BEGIN.*PRIVATE KEY`
- `api[_-]?key\s*[:=]`
- `NEXT_PUBLIC_.*(KEY|SECRET)`
- `password\s*[:=]`

## Tools
- gitleaks (repo + history)
- trufflehog (verified secrets)
- detect-secrets / pre-commit hooks
- GitHub secret scanning + push protection
- trivy fs (secret scan)

## Try this on staging
- Run gitleaks/trufflehog on full history, not just HEAD; grep the production JS bundle and source maps for key patterns.
- For each key found: is it live? what scope? where else was it shared? Rotate first, investigate second.

## Fix it with
- Secret manager / env injection at runtime; .env in .gitignore; .env.example with placeholders only.
- Public keys only in client (publishable keys, restricted by domain/referrer + API scope); all privileged keys server-side behind your API.
- Rotate any secret that ever touched git/client/logs — deletion is not rotation. Enable push protection + pre-commit gitleaks.
- Least-scope keys per environment (dev/staging/prod separate), with spend/rate limits on AI keys.

## Pass if
Scanners clean on history + bundle; every secret server-side, scoped, per-environment; anything previously exposed rotated with proof.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 09 Secret API Keys & Secrets
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
