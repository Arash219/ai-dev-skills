---
name: security-release-audit
description: Comprehensive pre-release security audit and vulnerability assessment for WordPress, WooCommerce, PHP applications, plugins, themes, and web APIs. Use when conducting security reviews, auditing for OWASP Top 10 vulnerabilities (SQLi, XSS, CSRF, SSRF, IDOR, auth bypass, file upload), verifying WooCommerce order/payment security, running dependency audits, or preparing a release security gate. Do not use for inline sanitization/escaping code review during feature development; activate wp-plugin-security instead.
---

# Security & Release Audit

A standardized methodology for conducting thorough, evidence-based pre-release security audits across WordPress, WooCommerce, custom PHP code, REST APIs, and web applications.

---

## 1. Governing Rules & Safety Boundaries

1. **Read-Only Default on Audits:** Always inspect, analyze, and document findings first. Never modify codebase files, options, or configurations during an audit without explicit user authorization.
2. **Payment Gateway Immunity:** **Never autonomously alter payment gateway settings, toggle Sandbox/Production modes, or modify merchant credentials.** Inspect callback verification logic in read-only mode and report configuration observations.
3. **No Unsanctioned Destructive Testing:** Fuzzing, boundary testing, or payload injections must only be executed in approved local or staging environments. Never perform intrusive attacks on live production infrastructure.
4. **Credential & Secret Protection:** Never print active API keys, database passwords, client secrets, or customer PII in audit reports. Mask sensitive values (`sk_live_...[REDACTED]`).
5. **Release Gate Thresholds:** Any verified **Critical** or **High** severity finding is an automatic blocker for public release, unless explicitly documented and accepted by the project owner as an `ACCEPTED RISK`.
6. **Distinct Scope vs. `wp-plugin-security`:** `wp-plugin-security` guides inline secure coding during active development; `security-release-audit` conducts an independent, read-only system-wide pre-release review. Do not duplicate inline implementation tutorials during a release gate.

---

## 2. Eleven-Step Audit Lifecycle

Execute audits through this structured progression:

```text
[1. Attack Surface Discovery] ──> [2. AuthN & AuthZ Review] ──> [3. Web Injection Analysis]
             │
             ▼
[4. WordPress & WooCommerce] ───> [5. Infrastructure & Secrets] ──> [6. Dependency Audit]
             │
             ▼
[7. Static Analysis & Lint] ────> [8. Controlled Local Tests] ────> [9. Misconfiguration Check]
             │
             ▼
[10. Risk Scoring (CVSS)] ──────> [11. Final Formal Report]
```

### Step 1: Threat Modeling & Attack Surface Discovery
Identify critical assets (customer PII, payment/order flows, admin credentials), trust boundaries, and threat actors, then map all entry points into the application:
- Public endpoints, routing parameters, and query strings.
- WordPress AJAX actions (`wp_ajax_*` and `wp_ajax_nopriv_*`).
- Custom REST API routes (`register_rest_route`) and webhook listeners.
- Public-facing and admin forms, file upload inputs, and Elementor widget controls.

### Step 2: Authentication & Authorization (AuthN & AuthZ)
- Verify session handling, cookie flags (`HttpOnly`, `Secure`, `SameSite`).
- Check capability checks (`current_user_can()`) on every admin, AJAX, and REST endpoint.
- Inspect for Insecure Direct Object References (**IDOR**): Ensure users cannot view, edit, or delete another user's post, customer order, profile, or downloaded file.

### Step 3: Web Application Vulnerabilities (OWASP Top 10)
- **SQL Injection:** Verify all dynamic database interactions use `$wpdb->prepare()`. Check for raw string concatenation in SQL queries.
- **Cross-Site Scripting (XSS):** Audit sanitization on entry (`sanitize_text_field`, `esc_url_raw`) and contextual escaping on output (`esc_html`, `esc_attr`, `esc_url`, `wp_kses_post`). Check frontend JS for dangerous DOM sinks (`innerHTML`, `eval`, `document.write`).
- **CSRF:** Ensure valid nonce checks (`check_ajax_referer`, `wp_verify_nonce`) protect all state-changing operations.
- **SSRF:** Check outbound HTTP requests (`wp_remote_get`, `curl`); validate target hosts and reject internal loopback IPs (`127.0.0.1`, `169.254.169.254`).
- **File Upload Vulnerabilities:** Validate MIME types, file extensions via server-side whitelists, and enforce randomized filenames.

### Step 4: WordPress & WooCommerce Specific Threats
- Verify `defined( 'ABSPATH' ) || exit;` guards on all PHP files.
- Inspect WooCommerce order lifecycle hooks (`woocommerce_order_status_*`).
- Review payment callback signature verification and idempotency (prevention of duplicate order processing).
- Review REST API `permission_callback` arguments (never default to `__return_true` for state-changing routes).
- Detailed patterns: See Section 3 for WooCommerce threat reference.

### Step 5: Infrastructure & Secret Management
- Verify `.env`, `.git/`, and configuration backups are not web-accessible.
- Check security headers: `Strict-Transport-Security`, `X-Frame-Options`, `X-Content-Type-Options`, `Content-Security-Policy`.
- Scan codebase for hardcoded secrets, test credentials, or private keys.
- Detailed scanning guide: See Section 3 for secret scanning reference.

### Step 6: Dependency Security
- Run `composer audit` and `npm.cmd audit` to check for CVEs in vendored dependencies.
- Flag abandoned or outdated packages.

### Step 7: Static Security Analysis
- Run Semgrep rules for WordPress and PHP: `semgrep --config p/php --config p/wordpress`.
- Run PHPCS security sniffs (`WordPress-Extra`, `WordPress.Security`).

### Step 8: Controlled Local Validation
- Safely test boundary inputs, unexpected data types, and malformed parameters in local/staging environments.
- Verify whether application degrades gracefully without exposing stack traces.

### Step 9: Production Environment Readiness
- Confirm `WP_DEBUG_DISPLAY` is disabled in production settings.
- Ensure error logging writes to secure server logs, not publicly accessible files.

### Step 10: Risk Scoring & Triage
Classify every identified vulnerability using CVSS v3.1 qualitative ratings:
- **Critical:** Immediate exploitability, unauthenticated RCE, SQLi, or unauthorized financial/data access.
- **High:** Authenticated privilege escalation, stored XSS, IDOR with data leakage.
- **Medium:** Reflected XSS, CSRF with low impact, missing security headers.
- **Low:** Information disclosure without sensitive data, style/hardening improvements.

### Step 11: Final Formal Audit Delivery
Deliver findings using the standardized report structure:
- Explicitly separate **Release Blockers (Critical & High)** from **Non-Blocking Hardening Recommendations (Medium & Low)**.
- Assign a unique identifier to each finding (`[SEC-01]`, `[SEC-02]`).
- State exact file and line numbers.
- Provide attack vector / exploit scenario.
- Provide verified remediation code snippet.
- Report status: `OPEN`, `FIXED`, `ACCEPTED RISK`, or `NOT TESTED`.
- Detailed report format: See Section 3 for formal template reference.

---

## 3. Deep Reference Index

- [references/vulnerability-checklist.md](./references/vulnerability-checklist.md) - When to read: consult for OWASP Top 10 injection, XSS, CSRF, and SSRF verification checklists.
- [references/wp-woocommerce-threats.md](./references/wp-woocommerce-threats.md) - When to read: consult for WooCommerce order flow, gateway callback, and Action Scheduler threat patterns.
- [references/dependency-and-secrets.md](./references/dependency-and-secrets.md) - When to read: consult for automated secret scanning rules and dependency vulnerability audits.
- [references/audit-report-template.md](./references/audit-report-template.md) - When to read: consult for the formal pre-release audit deliverable and CVSS scoring report template.
