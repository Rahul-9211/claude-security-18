# Pre-Launch Security Report — <product> — <date>

## Verdict: GO | GO WITH FIXES | NO-GO
<One paragraph: why, and the single biggest risk.>

## Scope & coverage
- Stack / environments / domains audited:
- Test accounts used: user A / user B (other tenant) / admin / free-plan
- Tools run:
- NOT covered (and why):

## Agent scoreboard
| # | Agent | Verdict | Critical | High | Medium | Low |
|---|-------|---------|----------|------|--------|-----|
| 1 | SQL Injection | | | | | |
| 2 | XSS | | | | | |
| 3 | CSRF | | | | | |
| 4 | SSRF | | | | | |
| 5 | CORS | | | | | |
| 6 | Remote Code Execution | | | | | |
| 7 | Prompt Injection | | | | | |
| 8 | Session Hijacking | | | | | |
| 9 | Secret API Keys | | | | | |
| 10 | API Authentication | | | | | |
| 11 | Mass Assignment | | | | | |
| 12 | Webhook Verification | | | | | |
| 13 | Public Storage | | | | | |
| 14 | Input Validation | | | | | |
| 15 | File Uploads | | | | | |
| 16 | AI Permissions | | | | | |
| 17 | Privilege Escalation | | | | | |
| 18 | Authentication Bypass | | | | | |

## Findings (severity order)
### [Critical] <title> — Agent <n>
- Evidence: <file:line or request/response, secrets redacted>
- Impact: <one sentence>
- Fix: <exact change>
- Re-test: <how to prove it's fixed>
- Status: open | fixed+retested | accepted exception (owner, date)

## Top 5 fixes before launch
1. ...

## Accepted exceptions / residual risk
- <finding> — accepted by <name> on <date> because <reason>; revisit by <date>.
