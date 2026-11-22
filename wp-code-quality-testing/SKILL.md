---
name: wp-code-quality-testing
description: How to verify WordPress plugin code: php -l, WordPress Coding Standards (phpcs), PHPStan with WordPress/Elementor stubs, Semgrep, Elementor editor, frontend, responsive and browser checks; how to read results and report honestly. Use when asked to test, lint, audit, or confirm a WordPress/Elementor change works, or when setting up these tools. Do not use for pre-release security vulnerability audits; activate security-release-audit instead.
---

# WordPress Code Quality & Testing

Run only what is relevant to the change. Report what ran, what failed, and what did NOT run. Never present an unrun check as passed.

## Order of checks

1. **Syntax:** `php -l` on every PHP file in scope.
2. **Coding standards:** `phpcs --standard=WordPress-Extra --extensions=php --ignore=node_modules,vendor,assets/vendor <paths>` (`--report=summary` first, then `--report=source` to group by sniff).
3. **Static analysis:** PHPStan. Without WordPress and Elementor stubs it produces hundreds of false "undefined method/class" errors. Needs `szepeviktor/phpstan-wordpress` (+ stubs for Elementor/WooCommerce) and a `phpstan.neon` with `bootstrapFiles`/`scanDirectories`. Setting this up adds config files: ask first.
4. **Security scan:** `semgrep --config p/php --config p/wordpress --metrics=off <paths>`.
5. **Build:** project's asset build (see `tailwind-v4-plugin-build`).
6. **Runtime:** Elementor editor (widget registers, controls render, preview works), frontend, responsive (mobile/tablet/desktop), RTL if relevant, browser interaction (hover, click, keyboard, Escape), asset absent on pages without the widget, console clean.

## Reading phpcs output

- `phpcbf` can auto-fix formatting (array alignment, spacing) but rewrites many files; never run it unasked and bump version per project rules if it does.
- Class-file naming (`class-foo.php`) sniff conflicts are style noise when the project follows WP file naming; mention, don't churn.
- "Nonce verification missing" when a helper verifies the nonce: manual check, see `wp-plugin-security/references/sanitize-escape-table.md`.
- Reserved-keyword parameter names, `posts_per_page` > 100, `file_get_contents` on local files: low-priority real findings.
- Separate **errors that are real** (security, logic) from **formatting** in the report.

## Windows / Laragon notes

- PowerShell: use `npm.cmd` / `npx.cmd`.
- PHP binaries live under `C:\laragon\bin\php\php-<ver>\`; Composer global tools under `%APPDATA%\Composer\vendor\bin`.
- A startup warning "Unable to load dynamic library 'zip'" is a php.ini issue, unrelated to the project.
- If the local URL fails, check Laragon services (Apache/Nginx + MySQL) are running before any frontend test.
- `Get-ChildItem -Maxdepth` does not exist in PowerShell 5.1; use `-Depth` with `-Recurse`.

## WordPress & PHP Engineering Fundamentals (Must Verify)

1. **Action Hooks vs. Filter Hooks:** Actions (`add_action` / `do_action`) execute side effects and return nothing. Filters (`add_filter` / `apply_filters`) transform data and **MUST return `$value` on every execution path**—omitting `return $value;` returns `null` and breaks WordPress/WooCommerce pipelines.
2. **AJAX Routing (`wp_ajax_*` vs. `wp_ajax_nopriv_*`):** `wp_ajax_<action>` runs only for logged-in users; `wp_ajax_nopriv_<action>` runs only for guests. Never attach privileged or state-changing admin operations to `wp_ajax_nopriv_*`. Always terminate handlers with `wp_send_json_success()` or `wp_send_json_error()`.
3. **Authentication vs. Authorization vs. Nonce:** Authentication (`is_user_logged_in()`) identifies the caller; Authorization (`current_user_can()`) verifies permission; Nonces (`check_ajax_referer()`, `wp_verify_nonce()`) verify request intent against CSRF. **A valid nonce never authenticates a user and never replaces `current_user_can()`.**
4. **PHP OOP & Hook Callback Visibility:** Methods hooked via `[ $this, 'method' ]` **must be `public`**. Keep internal helpers `private`/`protected`, inject dependencies via `__construct()`, and defer heavy queries/registrations to WordPress lifecycle hooks (`init`, `plugins_loaded`) rather than running them inside constructors.
5. **WordPress jQuery & JS Integration:** WordPress loads jQuery in `noConflict()` mode (`$` is undefined globally; wrap jQuery code in `jQuery( function( $ ) { ... } )` and declare `array( 'jquery' )` in `wp_register_script()`), or prefer dependency-free vanilla JS.

## Report format

Table: check | result | notes. Then: unrun checks with reason, then proposed fixes. Mentioning PHPUnit, PHPCS, PHPStan, Semgrep, or Playwright in docs or scripts does not mean they ran—mark any unexecuted check `NOT TESTED` / `Not Run`. Short.

Definition of done: relevant checks pass, or failures are explained and accepted by the user.

## References

- [modern-php-patterns.md](./references/modern-php-patterns.md) - When to read: consult for modern PHP 8.x idioms, typing, and refactoring guidelines in WordPress.
- [testing-matrix-phpunit-playwright.md](./references/testing-matrix-phpunit-playwright.md) - When to read: consult when designing automated PHPUnit integration suites or Playwright E2E browser test matrices.
- [woocommerce-architecture-and-development.md](./references/woocommerce-architecture-and-development.md) - When to read: consult when validating custom WooCommerce extension hooks, HPOS compatibility, and data stores.
