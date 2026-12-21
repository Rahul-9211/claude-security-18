---
name: sec-14-input-validation
description: Security check 14/18 — Input Validation. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 14 — Input Validation
Group: Files & Forms · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
All input is validated server-side for type, length, range, and format — client validation is only UX.

## Look at
- Every form/API/GraphQL/websocket input: types, max lengths, numeric ranges (negative prices/quantities), enums, dates, emails/phones, unicode/emoji, null bytes, huge payloads (DoS), JSON depth, pagination limits, regex DoS (ReDoS), business-rule validation (discount > total, quantity 0).

## Grep for (adapt to your stack)
- `zod|joi|yup|pydantic|class-validator`
- `parseInt\(req`
- `Number\(req`
- `req.body\.`
- `maxLength`
- `body.*limit`
- `express.json\(\{`

## Tools
- Semgrep (validation rules)
- OWASP ZAP fuzzing (staging)
- Burp Intruder / ffuf on staging params
- Property-based tests (fast-check / hypothesis) on schemas

## Try this on staging
- Staging: send wrong types, negative/huge numbers, 10MB strings, deeply nested JSON, duplicate keys, nulls, arrays where scalars expected; confirm clean 400s, no 500s/stack traces, no partial writes.
- Business logic: negative quantity, 100%+ discount, past dates, currency mismatch — rejected server-side.

## Fix it with
- Schema validation (zod/pydantic/joi) at every boundary, reject unknown/oversized input, body size + JSON depth limits.
- Validate business rules server-side with server-computed prices/totals.
- Safe regexes (no catastrophic backtracking); timeouts on parsing; generic error messages.

## Pass if
Malformed/oversized/business-invalid inputs rejected cleanly with no 500s or partial state; schemas cover every boundary.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 14 Input Validation
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
