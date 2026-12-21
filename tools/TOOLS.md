# tools I use for these checks

Mostly free/open-source. You don't need all of it — gitleaks, semgrep and a
dependency audit get you most of the way. `scripts/run_static_checks.sh`
runs whatever's installed and skips the rest.

Active scanners (ZAP, sqlmap, nuclei) are staging-only, on systems you own.
Active scanners (ZAP, sqlmap, nuclei) run against **staging only**, on systems you own.

## Static analysis (code)
| Tool | Covers agents | Install |
|---|---|---|
| Semgrep | 01,02,03,04,05,06,10,11,14,15,17 | `pipx install semgrep` · rules: p/owasp-top-ten, p/security-audit |
| CodeQL | 01,02,04,06 | GitHub code scanning / codeql CLI |
| Bandit | 01,06 (Python) | `pipx install bandit` |
| njsscan | 06,02 (Node) | `pipx install njsscan` |
| Brakeman | 01,02 (Rails) | `gem install brakeman` |
| gosec / staticcheck | 06,14 (Go) | `go install github.com/securego/gosec/v2/cmd/gosec@latest` |
| ESLint security plugins | 02,06 | eslint-plugin-security, eslint-plugin-no-unsanitized, react/no-danger |

## Secrets
| Tool | Covers | Install |
|---|---|---|
| gitleaks | 09 (repo + history) | `brew install gitleaks` / release binary |
| trufflehog | 09 (verified live secrets) | `brew install trufflehog` |
| detect-secrets | 09 (pre-commit) | `pipx install detect-secrets` |
| GitHub secret scanning + push protection | 09 | repo Settings → Code security |

## Dependencies & containers
| Tool | Covers | Install |
|---|---|---|
| npm audit / pnpm audit / yarn audit | 06, supply chain | built in |
| pip-audit | Python deps | `pipx install pip-audit` |
| cargo audit / govulncheck | Rust / Go deps | cargo / go install |
| Trivy | deps, containers, IaC, secrets (09,13) | `brew install trivy` |
| Dependabot / Renovate | ongoing dep updates | GitHub settings / renovate.json |
| Snyk / Socket | deps + supply-chain behaviour | snyk.io / socket.dev |

## Dynamic testing (staging, authorized)
| Tool | Covers | Notes |
|---|---|---|
| OWASP ZAP | 01,02,03,05,10,14 | baseline scan in CI; active scan on staging |
| Burp Suite | 03,04,10,11,12,17,18 | manual two-account tests; Collaborator for SSRF |
| sqlmap | 01 | staging, low level first, proof only |
| nuclei | 04,10,13,18 | exposed panels/files, default creds — own hosts |
| interactsh | 04 | out-of-band SSRF proof |
| jwt_tool | 08 | staging tokens only |
| ffuf | 10,14 | parameter/route fuzzing on staging |

## AI-specific
| Tool | Covers | Notes |
|---|---|---|
| promptfoo | 07,16 | red-team configs, tool-abuse scenarios |
| garak (NVIDIA) | 07 | LLM vulnerability scanner |
| PyRIT (Microsoft) | 07,16 | automated red-teaming |
| OWASP LLM Top 10 | 07,16 | checklist reference |

## Headers, TLS, exposure
| Tool | Covers | Notes |
|---|---|---|
| Mozilla Observatory | 02,05,08 | CSP/headers grade |
| testssl.sh | transport | TLS config on own domains |
| SecurityHeaders.com | 02,05 | quick header check |
| Prowler / ScoutSuite | 13 | cloud config audit, read-only credentials |
| nmap | 13 | own hosts: confirm DB/admin ports closed |

## Fix-side libraries (not scanners)
DOMPurify (02) · zod / pydantic / joi (11,14) · argon2/bcrypt (18) · helmet (headers) ·
express-rate-limit / slowapi (10,18) · ClamAV (15) · IMDSv2 + egress firewall (04)
