---
name: sec-12-webhook-verification
description: Security check 12/18 — Webhook Verification. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 12 — Webhook Verification
Group: API & Payments · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
Only genuine, fresh, non-replayed webhooks from the provider can change state (especially payments).

## Look at
- Stripe/Razorpay/PayPal/GitHub/etc webhook handlers: signature verification with raw body, timestamp tolerance, event idempotency, amount/currency/order matching server-side, test-vs-live keys, failure responses and retries, webhook URL guessability.

## Grep for (adapt to your stack)
- `webhook`
- `constructEvent`
- `verify.*signature`
- `x-signature`
- `rawBody`
- `bodyParser.*json.*webhook`
- `event.id`
- `idempotency`

## Tools
- Provider CLI (stripe listen / trigger, staging)
- Burp/curl forged webhook payloads (staging)
- Semgrep webhook rules

## Try this on staging
- Staging: POST a forged 'payment succeeded' webhook with no/bad signature — must 400 and change nothing.
- Replay a real captured webhook twice — second must be a no-op (idempotency).
- Tamper amount/currency/order id in a validly-structured event; confirm server re-fetches/verifies against provider or its own order record before granting anything.
- Old timestamp with valid signature — rejected outside tolerance.

## Fix it with
- Verify signature over the raw body with the endpoint secret; reject on any mismatch; enforce timestamp tolerance.
- Idempotency table on provider event ID; process each event once, safely retryable.
- Never trust amounts/status from the payload alone: reconcile with provider API + your order record.
- Separate secrets per environment; alert on verification failures.

## Pass if
Forged/tampered/replayed/stale webhooks change nothing; genuine events processed exactly once; grants reconciled server-side.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 12 Webhook Verification
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
