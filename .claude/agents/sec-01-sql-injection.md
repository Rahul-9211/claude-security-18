---
name: sec-01-sql-injection
description: Security check 1/18 — SQL Injection. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 01 — SQL Injection
Group: Database & Browser · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
No user input can change the structure of a database query.

## Look at
- All DB query sites: raw SQL, ORM raw()/query(), string-built WHERE/ORDER BY/LIMIT, migrations with input, search/filter/sort params, NoSQL operators ($where, $regex from input), GraphQL resolvers hitting DB

## Grep for (adapt to your stack)
- `raw SQL with f-string/template/concat: `f"SELECT`, "`SELECT.*${", ".raw(", "execute(.*%", "query(.*+", "whereRaw", "$where"`
- `ORM escape hatches: Sequelize.literal, knex.raw, prisma $queryRawUnsafe, TypeORM query(, Django extra()/RawSQL, SQLAlchemy text( with formatting`

## Tools
- Semgrep (p/sql-injection, p/owasp-top-ten)
- CodeQL (sql-injection queries)
- Bandit B608 (Python)
- Brakeman (Rails)
- sqlmap — staging only, authorized, --batch --level=1 first
- OWASP ZAP active scan (staging)

## Try this on staging
- On staging with a test account: submit `'`, `' OR '1'='1`, `1; SELECT pg_sleep(2)--` style probes in search/login/filter fields and watch for errors, row-count changes, or timing delays. Stop at proof; never dump data.
- Sort/order parameters: try values outside the allowlist and confirm they are rejected, not interpolated.

## Fix it with
- Parameterized queries / bound parameters everywhere; ORM query builders instead of strings.
- Allowlist for identifiers that cannot be bound (column names, sort direction).
- Least-privilege DB user: no DROP/FILE/superuser for the app; separate read/write users if feasible.
- Generic DB errors to users; log details server-side only.

## Pass if
Every query traced to a parameterized call or allowlisted identifier; no string-built SQL with input; staging probes show no error/timing/row-count oracle.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 01 SQL Injection
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
