# Sample report (made-up app, real format)

## Verdict: NO-GO
Two blockers: a live Stripe secret key in the frontend bundle, and the admin
user-list endpoint has no role check. Everything else is fixable this week.

## Scope
Next.js + Postgres on Vercel, Razorpay payments, OpenAI for summaries.
Staging probed with user A / user B / admin test accounts. gitleaks + semgrep run.
Not covered: mobile app (none yet), load testing.

## Scoreboard (trimmed)
| # | Agent | Verdict | Notes |
|---|-------|---------|-------|
| 1 | SQL Injection | PASS | prisma everywhere, one raw query is parameterized |
| 9 | Secret API Keys | FAIL | 1 critical |
| 12 | Webhook Verification | PASS | signature + idempotency ok, replay tested |
| 17 | Privilege Escalation | FAIL | 1 high |

## Findings
### [Critical] Stripe secret key in client bundle — Agent 09
- Evidence: `NEXT_PUBLIC_STRIPE_SECRET` in .env.production, present in /_next/static chunks
- Impact: anyone can pull the key and issue refunds / read customers
- Fix: rotate the key today, move it server-side, rename to STRIPE_SECRET, add gitleaks pre-commit
- Re-test: grep the new bundle, confirm old key is revoked in Stripe dashboard

### [High] GET /api/admin/users has no role check — Agent 17
- Evidence: routes/admin.ts:41, normal user token returns full user list on staging
- Impact: any signed-up user can enumerate all customers
- Fix: requireRole('admin') middleware, audit the other /api/admin/* routes the same way
- Re-test: same request with user A token should 403

## Top 5 before launch
1. Rotate Stripe key, purge from bundle + git history
2. Role check on admin routes
3. Rate-limit /api/auth/otp (Agent 18, medium)
4. CSP header (Agent 02, medium)
5. Signed URLs for invoice PDFs instead of public bucket (Agent 13, medium)
