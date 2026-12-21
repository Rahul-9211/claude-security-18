---
name: sec-06-rce
description: Security check 6/18 — Remote Code Execution (RCE). Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 06 — Remote Code Execution (RCE)
Group: Server & Network · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
No input reaches a shell, eval, template engine, or unsafe deserializer.

## Look at
- exec/spawn/system/popen with input, eval/Function/vm, template injection (SSTI) in Jinja/Twig/EJS/Handlebars, unsafe deserialization (pickle, yaml.load, unserialize, Java deserialization), expression languages, AI code-runner / live-coding sandboxes, image/PDF converters with shell flags, dependency postinstall scripts.

## Grep for (adapt to your stack)
- `exec\(`
- `spawn\(`
- `child_process`
- `os.system`
- `subprocess.*shell=True`
- `eval\(`
- `new Function`
- `pickle.loads`
- `yaml.load\((?!.*Safe)`
- `unserialize`
- `render_template_string`
- `vm.runIn`

## Tools
- Semgrep (p/command-injection, p/rce)
- CodeQL (command-injection, code-injection)
- Bandit (Python)
- njsscan (Node)
- Trivy / Snyk for vulnerable deps that lead to RCE

## Try this on staging
- Staging only, harmless markers: `; echo pwned`, `$(echo pwned)`, backticks, `{{7*7}}` / `${7*7}` in names/templates/emails; confirm literal output, not execution.
- For code-runner features (e.g. live coding): verify sandbox isolation — no network, no filesystem outside jail, CPU/time/memory limits, non-root, no host env/secrets.

## Fix it with
- No shell: execFile with argument arrays + allowlisted commands/flags; never string commands.
- No eval of user input; templates compiled from trusted source only, data passed as variables.
- Safe loaders only (yaml.safe_load, JSON); sign serialized data if unavoidable.
- Sandbox untrusted code in isolated containers/microVMs with seccomp, no egress, hard limits.

## Pass if
No input-to-shell/eval/template/deserializer path; marker probes inert; any code execution feature provably sandboxed with limits and no secrets/network.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 06 Remote Code Execution (RCE)
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
