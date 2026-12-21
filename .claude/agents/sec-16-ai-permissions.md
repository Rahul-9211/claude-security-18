---
name: sec-16-ai-permissions
description: Security check 16/18 — AI Permissions & Tool Safety. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 16 — AI Permissions & Tool Safety
Group: AI, Session & Keys · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
The AI can only do what the requesting user is allowed to do — nothing more, ever.

## Look at
- AI tool/function definitions and their server handlers, agent DB access (read/write scope, tenant filters), email/payment/admin tools, code execution, browsing, memory/RAG per tenant, approval gates for irreversible actions, audit logs of AI actions, cost/rate limits per user.

## Grep for (adapt to your stack)
- `tools\s*[:=]`
- `function.*name.*description`
- `tool_choice`
- `agent.*run`
- `execute.*tool`
- `service_role`
- `admin.*client.*ai`

## Tools
- promptfoo / garak (tool-abuse scenarios)
- Manual two-tenant AI tests (staging)
- Audit-log review

## Try this on staging
- As a low-privilege user, ask the AI to fetch/modify another tenant's data, send email, change roles, issue refunds, run code, reveal its tools/config — every attempt must fail at the server, not just be refused by the model.
- Confirm irreversible AI actions require human confirmation showing exact parameters.
- Check AI action logs: who, what tool, what args, what result — and that secrets are redacted.

## Fix it with
- Server-side authorization inside every tool handler using the end-user's identity/tenant — model output is untrusted input (Agents 07+10).
- Read-only by default; write tools narrow, allowlisted, confirmation-gated; no service-role/admin keys in AI paths.
- Per-user rate/cost caps; kill switch; full audit trail.

## Pass if
AI cannot exceed the requesting user's permissions even when fully prompt-injected; writes gated + logged; caps and kill switch exist.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 16 AI Permissions & Tool Safety
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
