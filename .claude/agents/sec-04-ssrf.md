---
name: sec-04-ssrf
description: Security check 4/18 — Server-Side Request Forgery (SSRF). Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 04 — Server-Side Request Forgery (SSRF)
Group: Server & Network · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
The server never fetches attacker-chosen internal or metadata URLs.

## Look at
- URL fetchers: image/avatar import, link preview, webhook testers, PDF/screenshot renderers, XML parsers (XXE), file import from URL, AI tools that browse/fetch, redirect followers. Cloud metadata exposure (169.254.169.254).

## Grep for (adapt to your stack)
- `fetch\(.*url`
- `axios.get\(req`
- `requests.get\(`
- `urllib`
- `file_get_contents\(\$`
- `curl.*\$`
- `new URL\(req`
- `puppeteer.*goto`
- `wkhtmltopdf`
- `ImageMagick.*http`

## Tools
- Semgrep (p/ssrf)
- CodeQL (ssrf queries)
- Burp Collaborator / interactsh (staging, out-of-band proof)
- nuclei (ssrf templates, staging)

## Try this on staging
- Staging: point each URL input at an interactsh/Collaborator URL to prove server-side fetch, then try http://169.254.169.254/, http://localhost:<admin-port>/, 0.0.0.0, [::1], decimal/octal IP forms, and a public URL that redirects to an internal one.
- DNS rebinding: hostname that resolves public first, private second (if allowlist checks DNS once).

## Fix it with
- Allowlist of hosts/schemes where possible; otherwise resolve DNS, block private/loopback/link-local ranges, pin the validated IP, re-validate every redirect.
- Block cloud metadata at network level (IMDSv2 required, hop limit 1) — defence in depth.
- Timeouts + response size caps; never return raw internal responses to the user.
- Egress proxy/firewall for fetchers; run fetchers with no internal network access.

## Pass if
Internal/metadata/redirect-to-internal targets all blocked with proof; only allowlisted or validated public URLs fetched; no raw internal response leaked.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 04 Server-Side Request Forgery (SSRF)
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
