#!/usr/bin/env bash
# Optional tooling pass for the prelaunch-security skill.
# Runs whatever is installed, skips the rest. Read-only. Usage: ./run_static_checks.sh [repo-dir]
set -u
cd "${1:-.}" || exit 1
echo "== Pre-launch static checks in $(pwd) =="
run() { if command -v "$1" >/dev/null 2>&1; then echo "\n--- $* ---"; "$@" || true; else echo "skip: $1 not installed"; fi; }
run gitleaks detect --source . --redact --no-banner
run semgrep --config p/owasp-top-ten --config p/security-audit --error --quiet .
run trivy fs --scanners vuln,secret,misconfig --severity HIGH,CRITICAL .
[ -f package.json ] && run npm audit --audit-level=high
[ -f requirements.txt ] || [ -f pyproject.toml ] && run pip-audit
[ -f Cargo.toml ] && run cargo audit
[ -f go.mod ] && run govulncheck ./...
echo "\nDone. Feed this output to the 18 agents (see SKILL.md)."
