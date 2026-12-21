---
name: sec-11-mass-assignment
description: Security check 11/18 — Mass Assignment. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 11 — Mass Assignment
Group: API & Payments · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
Clients cannot set fields they should never control (role, balance, verified, tenant, price).

## Look at
- Create/update handlers binding whole request body to models (Object.assign(model, req.body), **request.data, strong params missing), GraphQL mutations with wide input types, profile/settings/admin-update endpoints, signup with role field.

## Grep for (adapt to your stack)
- `Object.assign.*req.body`
- `\.\.\.req.body`
- `update\(req.body`
- `create\(req.body`
- `\*\*request`
- `mass.*assign`
- `fillable|guarded`
- `permit!`

## Tools
- Semgrep (mass-assignment rules)
- Burp/ZAP: add extra fields to staging requests
- Code review of every create/update handler

## Try this on staging
- Staging: add `role:"admin"`, `isAdmin:true`, `verified:true`, `balance:99999`, `tenantId:<other>`, `price:0`, `plan:"enterprise"` to signup/profile/update/order payloads; read back the record and confirm ignored/rejected.
- Try nested forms: `user[role]`, `profile.role`, JSON vs form-encoded variants.

## Fix it with
- Explicit field allowlists (DTOs / strong parameters / zod/pydantic schemas with strip-or-reject unknown keys) on every write.
- Server sets privileged fields (role, price, tenant, status) from trusted sources only.
- Tests that assert extra fields are ignored for critical models.

## Pass if
Extra-field probes have zero effect on stored records; every write path uses an allowlist schema; privileged fields server-set only.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 11 Mass Assignment
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
