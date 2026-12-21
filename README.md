# prelaunch-security

![18 agents](https://img.shields.io/badge/agents-18-blue)
![parallel](https://img.shields.io/badge/runs-in%20parallel-green)
![license](https://img.shields.io/badge/license-MIT-lightgrey)
![works with](https://img.shields.io/badge/works%20with-Claude%20Code%20%7C%20Codex%20%7C%20Cursor-orange)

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


## How a run looks

```mermaid
flowchart LR
    A[You: run prelaunch-security] --> B[Recon: stack, routes, roles]
    B --> C1[Agent 1: SQLi]
    B --> C2[Agent 2: XSS]
    B --> C3[Agents 3-17 ...]
    B --> C4[Agent 18: Auth bypass]
    C1 & C2 & C3 & C4 --> D[Merge + verify critical/high]
    D --> E{GO / GO WITH FIXES / NO-GO}
```

All 18 run at the same time. Nobody waits for anybody.

## Use it

```bash
git clone https://github.com/Rahul-9211/prelaunch-security-18.git
bash prelaunch-security-18/scripts/install.sh /path/to/your/app
```

Then pick your agent:

<details open>
<summary><b>Claude Code</b></summary>

<br>

The install script drops the skill in `.claude/skills/` and the 18 checks as
subagents in `.claude/agents/`. In your app repo, just run:

```
/prelaunch-security
```

Or ask in plain words, with context (better results):

```
run the prelaunch-security skill. staging is https://staging.myapp.com,
test accounts are in .env.test (user A, user B, admin). report only.
```

Claude launches all 18 subagents (`sec-01-sql-injection` … `sec-18-authentication-bypass`)
in parallel, then merges and verifies. Want it in every project instead of one
repo? Install to your home dir: `bash scripts/install.sh ~`

Re-run single checks after fixes:

```
re-run agents 9 and 17 from prelaunch-security and confirm both are closed
```

</details>

<details>
<summary><b>Codex</b></summary>

<br>

Skill lands in `.agents/skills/`, subagents in `.codex/agents/*.toml`. Ask:

```
run the prelaunch-security skill, spawn all 18 agents in parallel.
staging is https://staging.myapp.com, test accounts in .env.test. report only.
```

</details>

<details>
<summary><b>Cursor</b></summary>

<br>

Copy `.cursor/rules/prelaunch-security.mdc` from this repo into your app, then
in chat:

```
@prelaunch-security run the full audit, staging is https://staging.myapp.com
```

</details>

<details>
<summary><b>Any other agent</b></summary>

<br>

Point it at the skill and let it read:

```
read SKILL.md in the prelaunch-security-18 repo and follow it.
run the 18 briefs in agents/ in parallel if you can, otherwise one by one.
```

The briefs are plain markdown on purpose. No lock-in.

</details>

Full walkthrough — what to give it, reading the report, fixing, re-running,
FAQ — in [`docs/USAGE.md`](docs/USAGE.md).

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
