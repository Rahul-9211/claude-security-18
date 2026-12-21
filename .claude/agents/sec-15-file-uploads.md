---
name: sec-15-file-uploads
description: Security check 15/18 — File Uploads. Runs in parallel with the other 17 checks in prelaunch-security. Read-only.
---

# Agent 15 — File Uploads
Group: Files & Forms · One of 18 checks in the prelaunch-security skill. See SKILL.md.

## What you're checking
Uploaded files cannot execute, escape their folder, or attack other users.

## Look at
- Upload handlers: extension/MIME/content sniffing, SVG/HTML uploads (stored XSS), path traversal in filenames, zip bombs / zip slip, image parser exploits, virus scanning, storage location (web root vs private bucket), download content-disposition, size/count limits, AI document ingestion.

## Grep for (adapt to your stack)
- `multer`
- `upload`
- `multipart`
- `originalname`
- `mimetype`
- `\.zip`
- `extract`
- `sharp|imagemagick|ffmpeg`
- `content-disposition`

## Tools
- Semgrep (upload rules)
- OWASP ZAP (staging uploads)
- ClamAV (fix/scanning)
- Manual staging probes with harmless test files

## Try this on staging
- Staging: upload shell.php renamed .jpg, double extension file.php.jpg, SVG with script, HTML file, ../../evil.txt filename, zip containing ../ paths, 0-byte and oversized files; confirm rejected or stored inert + served safely.
- Fetch the uploaded file as another user / unauthenticated; check content-type + disposition prevent script execution on your domain.

## Fix it with
- Allowlist extensions + verify magic bytes; re-encode images; strip SVG scripts or serve from a separate sandboxed domain.
- Random server-generated filenames; store outside web root / private bucket; serve via signed URLs with safe Content-Type + Content-Disposition.
- Size/count/rate limits; antivirus scan; safe unzip with path checks + decompression caps.

## Pass if
Executable/script/traversal/bomb probes all inert; files private, randomly named, safely served; limits + scanning in place.

## Ground rules
- Read-only. Don't edit code, don't pull real data out, nothing destructive.
- Never print secret values — file, line, and type only, redacted.
- No evidence, no finding. file:line or the actual request/response.
- If a surface doesn't exist (e.g. no webhooks), return NOT_APPLICABLE with the reason
  and what you checked to confirm it's absent.

## Output (exact format)
```
AGENT: 15 File Uploads
VERDICT: PASS | FAIL | PARTIAL | NOT_APPLICABLE
COVERAGE: <files/routes/probes actually checked; and what was NOT checked>
FINDINGS:
- [Critical|High|Medium|Low] <title> — <file:line or endpoint> — <evidence> — <impact> — <fix> — <re-test>
TOOLS RUN: <tools + result summary, or "none available">
```
