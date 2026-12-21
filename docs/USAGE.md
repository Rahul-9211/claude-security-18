# How to use prelaunch-security

Full guide. README has the 2-minute version; this is the rest.

## What you need before running it

- Your app's code, in a repo your agent can read
- A staging URL if you have one (active probes run there, not on prod)
- Test accounts, ideally: normal user A, normal user B from a different
  tenant/org, an admin, and a free-plan user. Half the checks (IDOR, privilege
  escalation, tenant isolation) are useless without two accounts to compare.
- 20-40 minutes. 18 agents in parallel is fast; verifying findings is the slow part.

No staging / no test accounts? Run it anyway. You get a code-review-only pass
and the report says what couldn't be probed. Better than nothing, just don't
treat a PASS as proof.

## Install

```bash
git clone https://github.com/Rahul-9211/prelaunch-security-18.git
bash prelaunch-security-18/scripts/install.sh /path/to/your/app
```

That copies into your app repo:
- `.claude/skills/prelaunch-security/` + 18 subagents in `.claude/agents/`
- `.agents/skills/prelaunch-security/` (Codex and friends)
- `.codex/agents/*.toml` (Codex subagents)

Commit those folders if you want the whole team to have it. Or install to your
home dir instead (`bash scripts/install.sh ~`) to have it in every project.

Cursor: copy `.cursor/rules/prelaunch-security.mdc` from this repo into your app.
Anything else (Copilot, Gemini, some new agent): just tell it to read `SKILL.md`
in this repo and follow it. The briefs are plain markdown on purpose.

## Run it

Claude Code:

```
/prelaunch-security
```

Codex / Cursor / others, just ask:

> run the prelaunch-security skill. staging is https://staging.myapp.com,
> test accounts are in .env.test (user A, user B, admin). report only.

Things worth telling the agent up front, saves a round of questions:
- staging URL + where test credentials live (don't paste real prod passwords)
- what changed since last run ("added Razorpay webhooks and file uploads")
- anything off-limits ("don't probe the payment sandbox, it's shared")
- report only, or fix as you go (default is report only — I recommend keeping it that way)

## What happens

1. **Recon.** The lead agent maps your stack, routes, roles, payments, AI tools,
   storage, webhooks. One page, shared with all 18 so they don't each rediscover it.
2. **18 agents in parallel.** One brief each: SQLi, XSS, CSRF, SSRF, CORS, RCE,
   prompt injection, session hijacking, secret keys, API auth, mass assignment,
   webhooks, public storage, input validation, file uploads, AI permissions,
   privilege escalation, auth bypass. Read-only, probes on staging, stop at proof.
3. **Merge + verify.** Dupes removed. Every critical/high gets re-checked by the
   lead before it lands in your report. Unreproducible stuff is marked unverified,
   not silently dropped.
4. **Verdict.** GO, GO WITH FIXES, or NO-GO, with findings in severity order and
   the top 5 fixes first.

If your agent can't run subagents in parallel, it does 18 passes one by one.
Same coverage, takes longer, report should say so.

## Reading the report

Format is in `templates/report.md`, sample in `examples/sample-report.md`.

- **NO-GO** = any critical, or a high in auth / payments / secrets / tenant
  isolation. Don't ship. These are the ones that end up in screenshots.
- **GO WITH FIXES** = mediums/lows only. Ship if you must, but every item needs
  an owner and a date, otherwise "later" means never.
- **GO** = all 18 pass, or you consciously accepted the exceptions in writing.

Every finding should have evidence (file:line or the actual request), impact,
the fix, and how to re-test. If a finding has no evidence, push back on it.
If an agent says PASS but lists no coverage, that PASS is worthless — re-run it.

## Fixing and re-running

Fix in severity order. Secrets first: if a live key leaked, rotate it before
anything else — deleting it from git is not rotation.

Then re-run only the agents whose findings you fixed, plus ask for a quick
regression pass:

> re-run agents 9 and 17 from prelaunch-security, I fixed the key leak and
> the admin route. confirm both are actually closed.

Nothing counts as fixed until it's been re-tested. That's the whole point of
the re-test line in every finding.

## Run the scanners too

The agents are good at reasoning about your code. Scanners are good at not
missing the boring stuff. Run both:

```bash
bash scripts/run_static_checks.sh /path/to/your/app
```

Runs gitleaks, semgrep, trivy and your dependency audit — whatever's installed,
skips the rest. `tools/TOOLS.md` explains what each tool covers and how to
install it. In CI, `.github/workflows/security.yml` does the same on every PR.

## When to run it

- Before first launch (obviously)
- Before a big release
- After adding auth, payments, file uploads, webhooks, or any AI feature with tools
- After a new dev/agent has touched a lot of code quickly
- Quarterly if the app is making money

## FAQ

**Is this a pentest?**
No. It's a structured checklist run by agents. It catches launch-killing
mistakes. When there's real money or user data at stake, pay for a pentest too.

**Will it break my staging?**
Probes are read-only / stop-at-proof by design: marker payloads, forged
webhooks with bad signatures, cross-account reads with test users. No DoS, no
data deletion, no brute force beyond proving a rate limit is missing. Still,
staging with seed data is the right place for it.

**It flagged something that's actually fine.**
Happens. Check the evidence line — if the code path it cites is already
guarded, tell the agent and have it re-verify. Verified-or-marked-unverified
is built into the process for exactly this reason.

**My stack isn't covered.**
Briefs are stack-agnostic (what to look for, what to grep, what to try).
Search patterns lean JS/Python, adapt them. PRs with patterns for other
stacks are welcome.

**Can I add my own check?**
Copy any file in `agents/`, renumber, keep the output format, add it to the
list in `SKILL.md`. If it's generally useful, send a PR.
