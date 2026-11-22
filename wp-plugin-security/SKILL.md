---
name: wp-plugin-security
description: WordPress plugin security rules: validate and sanitize all input, escape all output, nonces, capability checks, safe AJAX/REST, SQL via prepare, no secrets in code, XSS-safe JS, URL and CSS-variable restrictions. Use when writing or reviewing PHP/JS that handles user data, Elementor control values, post meta, forms, settings, AJAX, REST, or WooCommerce product fields. Do not use for pre-release comprehensive vulnerability audits; activate security-release-audit instead.
---

# WordPress Plugin Security

Use for the code in scope only. In review mode, report findings with file:line and severity; fix only if asked.

## Principles

1. Validate and sanitize every input. Escape every output at the point of printing.
2. Nonce (CSRF) + capability (authorization) on every state-changing path.
3. No secrets, keys, tokens or credentials in plugin code; never commit `.env`.
4. No direct SQL unless unavoidable; then `$wpdb->prepare` and a capability check.
5. Do not edit or include locked/third-party code to work around a problem.

Every PHP file: `if ( ! defined( 'ABSPATH' ) ) { exit; }`.

## Six Core Security Concepts (Never Conflate)

| Concept | Role | Example Mistake to Avoid |
|---|---|---|
| **Validation** | Verify type, range, or whitelist *before* processing; reject invalid values | Relying on `sanitize_text_field` to validate an enum (`left\|center\|right`) |
| **Sanitization** | Clean untrusted input *before* storage/query (`sanitize_text_field`, `absint`, `esc_url_raw`) | Skipping output escaping because DB input was sanitized |
| **Output Escaping** | Contextually encode at the exact `echo` sink (`esc_html`, `esc_attr`, `esc_url`, `wp_kses_post`) | Escaping before saving to DB (causes double-escaping) |
| **Authentication (AuthN)** | Verify who the caller is (`is_user_logged_in()`, `get_current_user_id()`) | Exposing member endpoints on `wp_ajax_nopriv_*` |
| **Authorization (AuthZ)** | Verify permission & object ownership (`current_user_can()`, `$order->get_user_id() === get_current_user_id()`) | Treating a valid nonce as proof of user permission |
| **Nonce Verification (CSRF)** | Verify intentional request origin (`check_ajax_referer()`, `wp_verify_nonce()`) | Using a nonce check alone without `current_user_can()` on privileged actions |

## Authorization model

- Widget settings: whoever may edit that Elementor document (`edit_post`).
- Post meta box save: nonce + `current_user_can( 'edit_post', $id )` + skip autosave/revision.
- Global settings: `edit_posts` or stricter (`manage_options`) as appropriate, nonce unless the framework (e.g. Codestar) supplies its own.
- Frontend data is public: never place confidential data in Controls or public meta. Public contact fields must be an intentional decision.
- Read-only GET filters on archives: no nonce needed, but every parameter is sanitized (`absint`, clamped numbers, whitelist) and has no side effects.
- Custom AJAX/REST: capability (and `is_user_logged_in` when relevant) + `check_ajax_referer` / REST permission callback. Add only when a task defines it. `show_in_rest` off for CPTs not meant for REST.

## XSS and front-end JS

- No `innerHTML` with user data; use `textContent` or build DOM nodes.
- Link URLs: allow `http`, `https`, relative `/` only; reject `javascript:`. Print with `esc_url`.
- Values coming from Controls into CSS: restrict to color / number+unit; never inject free text as CSS.
- Build `class` and attributes yourself; a Control string goes into `class` only after whitelist match.
- Print images with `wp_get_attachment_image()`.
- HTML from users: `wp_kses_post` or `wp_kses` with an explicit tag list. Never store unfiltered HTML in meta.

## Files, Webhooks, Rate Limiting & Errors

- **File Uploads & Path Traversal:** Validate uploads server-side using `wp_handle_upload()` and `wp_check_filetype_and_ext()` against a strict extension/MIME whitelist. For file/template includes, reject `..` and null bytes using `basename()`, `wp_normalize_path()`, and an explicit allowed-files whitelist.
- **Webhooks & WooCommerce Payment Boundaries:** Verify webhook HMAC signatures using `hash_hmac()` + `hash_equals()`, enforce order status idempotency, calculate prices server-side via `$product->get_price()` (never trust client price/total), and never modify live payment gateway credentials.
- **Rate Limiting & Safe Errors:** Throttle sensitive public endpoints (forms, auth, expensive search) via transients keyed by IP/user; log detailed failures server-side and never return `$wpdb->last_error`, stack traces, or filesystem paths to clients.

## Forbidden

- `eval`, `unserialize` on user input
- Privilege elevation or bypassing `current_user_can`
- Loading JS/CSS from reference/third-party domains (self-host or avoid)
- Editing core/theme/other plugins

## Done-checklist

- [ ] Weird content (script tag in a title, bad URL, invalid image ID) neither executes nor breaks the page
- [ ] Menu/link output uses `esc_url`
- [ ] Each save handler: nonce + capability + autosave guard
- [ ] Semgrep/phpcs security sniffs clean or justified (see `wp-code-quality-testing`)

## References

- [sanitize-escape-table.md](./references/sanitize-escape-table.md) - When to read: consult for the comprehensive mapping table of WordPress sanitization and escaping functions by data type.
