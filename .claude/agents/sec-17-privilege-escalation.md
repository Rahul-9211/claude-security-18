---
name: sec-17-privilege-escalation
description: Security check 17/18 — Privilege Escalation. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 17 — Privilege Escalation
Group: Roles & Login · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
Users cannot become admin, cross tenants, or gain features they did not pay for.

## Look at
- Role checks on every admin/staff endpoint + UI-hidden-but-live routes, horizontal escalation (other user's data) and vertical (admin), plan/feature gating server-side, invite/accept flows, role-change endpoints, JWT role claims vs DB truth, support/impersonation features, default admin accounts.

## Grep for (adapt to your stack)
- `role.*admin`
- `isAdmin`
- `requireRole`
- `authorize\(`
- `plan.*===|subscription.*status`
- `impersonat`
- `superuser`

## Tools
- Burp/ZAP two-account + admin-route crawl (staging)
- Semgrep (authz)
- Manual route inventory diff: UI routes vs API routes

## Try this on staging
- Staging: as normal user, call every admin API directly (list users, change roles, refunds, settings) — all 403.
- As free-plan user, call paid-feature APIs directly (bypass UI) — denied server-side.
- Tamper role in JWT/local storage/request body (Agent 11) — server must trust DB, not client claims.
- Invite flow: reuse/forge invite tokens, invite yourself as admin to another tenant.

## Fix it with
- Server-side RBAC/ABAC on every route, deny by default; UI hiding is not security.
- Roles/permissions read from DB (or short-lived signed claims with revocation), never from client input.
- Plan gating enforced in API + AI tool layer; audit + alert on role changes; no default/shared admin accounts; MFA for admins.

## Pass if
Direct admin/paid API calls as low-privilege user all denied; role tampering useless; invites single-use and scoped; admin MFA + audit on.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 17 Privilege Escalation
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
