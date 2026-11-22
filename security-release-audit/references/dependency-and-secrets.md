# Dependency Security & Secret Scanning Runbook

Procedures and command patterns for identifying vulnerable packages and preventing secret leaks prior to release.

---

## 1. Secret Scanning & Credential Detection

Secrets in code repositories can lead to catastrophic unauthorized infrastructure access.

### A. High-Risk Secret Patterns
Search for accidental commits of credentials using regex patterns:

| Target Credential | Grep Search Pattern |
|---|---|
| Generic API Keys | `(?i)(api[_-]?key\|apikey)\s*[:=]\s*['"][a-zA-Z0-9_\-]{16,}['"]` |
| AWS Access Keys | `AKIA[0-9A-Z]{16}` |
| Private RSA Keys | `-----BEGIN (RSA \|EC \|DSA \|OPENSSH )?PRIVATE KEY-----` |
| Database Passwords | `(?i)(db_password\|db_pass\|mysql_pwd)\s*[:=]\s*['"][^'"]+['"]` |
| Stripe Live Secret Keys | `sk_live_[0-9a-zA-Z]{24,}` |
| Generic Bearer Tokens | `(?i)bearer\s+[a-zA-Z0-9_\-\.]{20,}` |

### B. PowerShell One-Liner (Target Directory Only)
```powershell
Get-ChildItem -Path <target_path> -Recurse -Exclude node_modules,vendor,dist,.git | 
    Select-String -Pattern "(?i)(api[_-]?key|secret|password|bearer)\s*[:=]\s*['\"][^'\"]{10,}['\"]" |
    Select-Object Path, LineNumber, Line
```

### C. File Exclusion Rules
Ensure the following files are excluded from git tracking and web accessibility:
- `.env`, `.env.local`, `.env.production`
- `wp-config.php` (must reside outside web root or be strictly protected)
- Database export dumps (`*.sql`, `*.dump`, `*.tar.gz`)
- SSH key files (`id_rsa`, `*.pem`)

---

## 2. Dependency Vulnerability Audits

### A. PHP Dependencies (Composer)
Run Composer's built-in security audit:
```bash
composer audit --format=table
```
- **What it checks:** Scans `composer.lock` against the GitHub Advisory Database and FriendsOfPHP security advisories.
- **Reporting:** If CVEs are found, note the package name, CVE identifier, affected versions, and available patch version.

### B. JavaScript / Node Dependencies (npm)
Run npm audit on project roots containing `package.json`:
```bash
npm.cmd audit
```
- **Windows note:** Use `npm.cmd audit` in PowerShell.
- **Triage:** Separate vulnerabilities in build-time devDependencies (e.g., webpack, postcss) from runtime production bundles. Focus remediation primarily on packages that are bundled and shipped to end users.

### C. Static Analysis Security Scanning (Semgrep)
Run lightweight open-source security sniffs:
```bash
semgrep --config p/php --config p/wordpress --metrics=off <target_path>
```
- Check for insecure `$wpdb` calls, missing nonces, and unescaped echoes.
