---
name: sec-02-xss
description: Security check 2/18 — Cross-Site Scripting (XSS). Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 02 — Cross-Site Scripting (XSS)
Group: Database & Browser · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
No user-controlled content executes as script in another user's (or admin's) browser.

## Look at
- innerHTML / dangerouslySetInnerHTML / v-html / [innerHTML] / bypassSecurityTrust*, document.write, jQuery .html(), markdown renderers without sanitizer, URL params reflected into DOM, stored fields rendered in admin/dashboard/email HTML, href/src from user input (javascript: URLs)

## Grep for (adapt to your stack)
- `dangerouslySetInnerHTML`
- `innerHTML`
- `v-html`
- `bypassSecurityTrust`
- `document.write`
- `\.html\(`
- `marked\(`
- `DOMPurify (check config)`
- `insertAdjacentHTML`

## Tools
- Semgrep (p/xss, p/react, p/javascript)
- CodeQL (xss queries)
- ESLint: eslint-plugin-no-unsanitized, react/no-danger
- DOMPurify (fix, not scanner)
- OWASP ZAP / Burp DOM Invader (staging)
- Mozilla Observatory for CSP

## Try this on staging
- Staging: store `<img src=x onerror=alert(1)>`-style marker in every profile/comment/title field, then view as a different user and as admin.
- Reflected: put a unique marker in search/redirect/error params and check it is encoded in HTML, attributes, and JS contexts.
- Check markdown/rich text: links, images, raw HTML, and data:/javascript: schemes.

## Fix it with
- Framework auto-escaping by default; never bypass without DOMPurify with a strict allowlist.
- Contextual encoding (HTML, attribute, JS, URL) — one encoder does not fit all.
- Content-Security-Policy without unsafe-inline/unsafe-eval where possible; Trusted Types if feasible.
- HttpOnly cookies so a stray XSS cannot steal the session (see Agent 08).

## Pass if
No unsanitized sink reachable from user input; stored/reflected/DOM probes inert in user + admin views; CSP present and not trivially bypassable.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 02 Cross-Site Scripting (XSS)
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
