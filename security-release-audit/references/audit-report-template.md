# Pre-Release Security Audit Report Template

Use this standardized markdown structure when delivering formal security audit reports:

```markdown
# Pre-Release Security Audit Report

## 1. Executive Summary & Scope
- **Project Name:** [Repository / Plugin Name]
- **Audited Target / Version:** [e.g. Dokkan Addons v1.2.3]
- **Date of Audit:** [YYYY-MM-DD]
- **Audit Environment:** [Local (Laragon) / Staging]
- **Scope of Review:** [List examined directories, endpoints, and components]
- **Release Readiness Verdict:** [READY / BLOCKED / READY WITH CONSTRAINTS]

---

## 2. Findings Summary Table

| Finding ID | Severity | Category | Target File & Line | Status |
|---|---|---|---|---|
| `[SEC-01]` | Critical | SQL Injection | `includes/class-query.php:142` | OPEN |
| `[SEC-02]` | High | IDOR / Access Control | `includes/class-orders.php:88` | OPEN |
| `[SEC-03]` | Medium | Missing Nonce | `templates/form-feedback.php:24` | FIXED |
| `[SEC-04]` | Low | Information Disclosure | `api/class-rest.php:55` | ACCEPTED RISK |

---

## 3. Detailed Vulnerability Dossiers

### Finding `[SEC-01]`: [Concise Descriptive Title]
- **Severity Rating:** Critical (CVSS v3.1 Score: 9.1)
- **Vulnerability Class:** CWE-89 (SQL Injection)
- **Location:** `includes/class-query.php` (Lines 140–145)
- **Description:** Unsanitized user parameter `$artist_id` concatenated directly into SQL statement.
- **Exploit Scenario:**
  An unauthenticated visitor can pass `' OR 1=1 --` via the `artist` parameter, extracting sensitive data from `wp_users`.
- **Evidence / Code Snippet:**
  ```php
  // Vulnerable pattern
  $sql = "SELECT * FROM {$wpdb->prefix}artists WHERE id = " . $_GET['artist'];
  ```
- **Recommended Remediation:**
  ```php
  // Remediation
  $artist_id = absint( $_GET['artist'] ?? 0 );
  $sql = $wpdb->prepare( "SELECT * FROM {$wpdb->prefix}artists WHERE id = %d", $artist_id );
  ```
- **Status:** [OPEN / FIXED / ACCEPTED RISK / NOT TESTED]

---

### Finding `[SEC-02]`: [Concise Descriptive Title]
- **Severity Rating:** High (CVSS v3.1 Score: 7.5)
- **Vulnerability Class:** CWE-639 (Insecure Direct Object Reference)
- **Location:** `includes/class-orders.php` (Line 88)
- **Description:** Endpoint returns order details based purely on `order_id` parameter without verifying customer ownership.
- **Exploit Scenario:**
  Logged-in User A can view invoices, addresses, and transaction data of User B by altering sequential order IDs.
- **Recommended Remediation:**
  Add customer ownership check comparing `get_current_user_id()` with `$order->get_customer_id()` or verify `manage_woocommerce` capability.
- **Status:** [OPEN / FIXED / ACCEPTED RISK / NOT TESTED]

---

## 4. Dependency & Secret Scanning Results
- **Composer Audit:** [Clean / X Vulnerabilities identified]
- **NPM Audit:** [Clean / X Vulnerabilities identified]
- **Hardcoded Secret Scan:** [Zero active secrets found / X Findings masked and reported]

---

## 5. Security Release Gate Decision

### Verdict Options:
- **RELEASE BLOCKED:** One or more Critical or High severity vulnerabilities exist that have not been remediated.
- **RELEASE APPROVED:** All Critical and High issues are verified FIXED; any remaining Medium/Low issues have documented remediation plans.
- **RELEASE APPROVED WITH ACCEPTED RISK:** All open findings are formally acknowledged in writing by project leadership.
```
