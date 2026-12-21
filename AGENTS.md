# AGENTS.md

This repo is an agent skill. The actual instructions live in `SKILL.md` — read
that first and follow it.

Short version: recon, then run the 18 briefs in `agents/` in parallel
(subagents if you have them, otherwise 18 separate passes), merge, verify the
critical/high findings yourself, and report with `templates/report.md`.

Own systems only, read-only first, staging for active probes, never print
secret values, no fixes unless asked.
