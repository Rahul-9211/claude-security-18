---
name: sec-13-public-storage
description: Security check 13/18 — Public Storage & Data Exposure. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 13 — Public Storage & Data Exposure
Group: Files & Forms · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
No bucket, backup, log, or directory listing exposes private data.

## Look at
- S3/GCS/Azure buckets + ACLs/policies, Firebase/Supabase storage + DB rules, public uploads folder, .env/.git/backups/*.sql exposed on web root, directory listing, signed URL expiry/scope, CDN cache of private responses, database ports open to internet, staging/admin subdomains.

## Grep for (adapt to your stack)
- `s3://`
- `storage.googleapis`
- `supabase.*storage`
- `firebase.*rules`
- `allow read.*true`
- `public-read`
- `\.env`
- `\.git/config`
- `backup`

## Tools
- trivy / ScoutSuite / Prowler (cloud config, read-only)
- nuclei (exposed files/panels)
- testssl + nmap (own hosts, authorized)
- gitleaks on exposed artifacts

## Try this on staging
- From an unauthenticated session: try listing/reading buckets, guessing file URLs of other users, fetching /.env, /.git/config, /backup.sql, /actuator, /debug on staging+prod domains.
- Check signed URLs: expiry enforced? scope limited to one object/user?
- Verify DB/Redis/Elastic ports are not internet-reachable.

## Fix it with
- Private by default; signed, short-lived, per-object URLs for private files; bucket policies deny public + enforce TLS.
- Web root serves only built assets; block dotfiles/backups at server/CDN; disable directory listing.
- Row-level security on Supabase/Firebase; test rules with anon + other-user tokens.
- Private responses: Cache-Control: private/no-store; CDN must not cache authenticated pages.

## Pass if
Unauthenticated probes get nothing private; storage private with scoped signed URLs; no exposed env/git/backup/debug; DB ports closed to internet.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 13 Public Storage & Data Exposure
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
