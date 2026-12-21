# prelaunch-security

18 security checks I run before shipping anything. Packaged as an agent skill so
Claude Code / Codex / Cursor / whatever I'm using that week can run them in parallel
and give me a straight go / no-go instead of a wall of generic advice.

I kept forgetting the same things before launches — webhook signatures, mass
assignment, that one admin route with no role check. This is that checklist, split
into 18 small briefs so each agent only has to think about one failure mode.

## The checks

Database & browser: SQL injection, XSS, CSRF
Server & network: SSRF, CORS, RCE
AI, sessions & keys: prompt injection, session hijacking, secret API keys
API & payments: API authentication, mass assignment, webhook verification
Files & forms: public storage, input validation, file uploads
Roles & login: AI permissions, privilege escalation, authentication bypass

Each brief in `agents/` says what to look at, what to grep for, what to try on
staging, and what counts as a pass. They all return the same output format on
purpose — makes merging 18 reports less painful.

## Use it

```bash
git clone https://github.com/Rahul-9211/prelaunch-security-18.git
bash prelaunch-security-18/scripts/install.sh /path/to/your/app
```

Then in your app repo:

> run the prelaunch-security skill, staging is https://staging.example.com,
> test accounts are in .env.test. report only, don't fix anything yet

Claude Code gets it as `/prelaunch-security` plus 18 subagents in `.claude/agents/`.
Codex gets the skill in `.agents/skills/` and subagents in `.codex/agents/`.
Cursor gets a rule. Anything else: point it at `SKILL.md` and `agents/`.
If your agent can't run subagents in parallel it'll do 18 passes one by one —
slower, same result.

Optional but recommended, run the scanners first and let the agents read the output:

```bash
bash scripts/run_static_checks.sh /path/to/your/app   # gitleaks, semgrep, trivy, dep audits
```

`tools/TOOLS.md` is the full list of tools I use for this, mapped to each check.
Mostly free stuff. You don't need all of it.

## How the verdict works

- **NO-GO** — any critical open, or a high in auth / payments / secrets / tenant isolation
- **GO WITH FIXES** — mediums and lows left, each with an owner and a date
- **GO** — all 18 pass, or the exceptions are written down and accepted

Sample output in `examples/sample-report.md` (made-up app, real format).
Full guide — install per agent, what to give it, reading the report, re-running
after fixes, FAQ — in [`docs/USAGE.md`](docs/USAGE.md).

## Rules the agents follow

Your own systems only. Read-only first, active probes on staging, stop at proof.
Secrets get reported as file + line, never the value. No fixes without asking.
A "pass" with no coverage listed doesn't count.

## Notes / limitations

- This is a checklist with good briefs, not a pentest. It catches the stuff that
  actually bites small teams at launch. Get a real pentest when the money shows up.
- The briefs assume a web app / API / AI product. Mobile-only or infra-heavy
  setups will have gaps.
- Tool commands drift. If a flag broke, PRs welcome.

MIT. Fork it, add your own checks, delete the ones you don't need.
