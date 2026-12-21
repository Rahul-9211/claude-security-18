---
name: prelaunch-security
description: Pre-launch security check. Runs 18 specialist agents in parallel (SQL injection, XSS, CSRF, SSRF, CORS, RCE, prompt injection, session hijacking, secret keys, API auth, mass assignment, webhooks, public storage, input validation, file uploads, AI permissions, privilege escalation, auth bypass) and ends with a GO / NO-GO call. Use before shipping a website, SaaS, API or AI product, before a big release, or when asked for a security audit.
---

# prelaunch-security

You're the lead on this, not the whole team. Don't try to audit everything
yourself in one pass — split it across the 18 briefs in `agents/`, run them
in parallel, then merge and sanity-check what comes back.

## Ground rules

- Only the user's own code/staging/prod. Never someone else's system.
- Read-only first. Active probes go on staging. Prod gets passive checks
  (headers, cookies, TLS, exposed files) unless the user says otherwise.
- Stop at proof. No dumping data, no DoS, no brute force beyond showing
  a rate limit is missing.
- Never print a secret value. File + line + what kind of key it is. If a live
  secret is exposed, the finding is "rotate it now".
- Report only, unless the user asked for fixes.

## Step 0 — recon (you, before dispatching)

Spend a few minutes mapping the app and write it down in one page. Every agent
gets this so they don't each rediscover the stack:

- stack, framework, hosting, DB, auth provider, payments, AI providers + tools
- routes: public vs logged-in vs admin; roles, tenants, plans
- uploads/storage, webhooks, background jobs, third-party integrations
- domains/subdomains, environments, where secrets live
- test accounts: user A, user B (different tenant), admin, free-plan user

If test accounts or a staging URL are missing, ask once, then carry on with
code review for whatever can't be probed. Note the gap in the report.

## Step 1 — run all 18 in parallel

Launch all 18 at once. Don't wait for one to finish before starting the next.
Each agent gets the recon page, its brief, and the output format below.

1. `agents/01-sql-injection.md`
2. `agents/02-xss.md`
3. `agents/03-csrf.md`
4. `agents/04-ssrf.md`
5. `agents/05-cors.md`
6. `agents/06-rce.md`
7. `agents/07-prompt-injection.md`
8. `agents/08-session-hijacking.md`
9. `agents/09-secret-api-keys.md`
10. `agents/10-api-authentication.md`
11. `agents/11-mass-assignment.md`
12. `agents/12-webhook-verification.md`
13. `agents/13-public-storage.md`
14. `agents/14-input-validation.md`
15. `agents/15-file-uploads.md`
16. `agents/16-ai-permissions.md`
17. `agents/17-privilege-escalation.md`
18. `agents/18-authentication-bypass.md`

Per platform:
- Claude Code: these are subagents `sec-01-…` to `sec-18-…` in `.claude/agents/`.
  Fire all 18 Task calls in one block.
- Codex: subagents in `.codex/agents/*.toml`. Spawn all 18.
- Anything without parallel subagents: do 18 separate passes, one brief at a
  time, and don't let earlier findings bias the later ones. Say in the report
  that they ran sequentially.

If the scanners are available (`tools/TOOLS.md`, `scripts/run_static_checks.sh`),
run them first and hand each agent the relevant output. gitleaks + semgrep +
dependency audit covers a lot of ground cheaply.

## Step 2 — merge and verify

- Dedupe. Three agents will report the same missing auth check. Keep the
  version with the best evidence.
- Re-check every critical/high yourself: read the code path or repeat the
  safe probe. If you can't reproduce it, mark it unverified — don't quietly
  drop it, and don't ship it as fact either.
- Coverage check: all 18 reported back? Every route/area from recon touched
  by someone? Re-run any agent that came back empty or off-topic.
- A PASS with no coverage listed is not a PASS. Send it back.

## Step 3 — report

Use `templates/report.md`. Verdict:

- **NO-GO** — any critical open, or a high in auth/payments/secrets/tenant isolation
- **GO WITH FIXES** — only medium/low left, each with an owner and a date
- **GO** — all 18 pass, or exceptions documented and accepted by the user

Each finding needs: severity, evidence (file:line or request/response),
impact in one sentence, the actual fix, and how to re-test it.
Close with the top 5 fixes in the order you'd do them.

## Step 4 — fixes (only if asked)

Fix in severity order. After fixing, re-run the affected agents plus a quick
regression pass. Nothing is "fixed" until it's been re-tested.

## Output format for each agent

```
AGENT: <number + name>
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE (say why)
COVERAGE: what you actually looked at / probed, and what you didn't
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <what you ran + headline result, or "none available">
```
