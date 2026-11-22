# Global Development Rules & Skills Integration

These rules apply across all development projects on this machine (`C:\laragon\www\*`).

---

## 1. Centralized Skills Awareness

A centralized development skills library is installed at `C:\Users\Arash\.claude\skills\` (registered in `~/.gemini/config/skills.json`).

Identify and activate relevant skills based on the user's task:

- **Skills Index & Routing:** Activate `dev-skills-router` when asked which skills exist or to orchestrate multi-step skill workflows.
- **WordPress Elementor Widgets:** Activate `wp-elementor-widgets` when building, modifying, or reviewing custom Elementor widgets.
- **Inline Code Security:** Activate `wp-plugin-security` when handling user input, options, meta, forms, AJAX, or REST endpoints.
- **Pre-Release Security Gate:** Activate `security-release-audit` when performing comprehensive audits, OWASP checks, or payment/WooCommerce reviews.
- **Code Quality & Testing:** Activate `wp-code-quality-testing` when linting (phpcs), running PHPStan, Semgrep, unit or E2E tests.
- **Frontend & Interaction Performance:** Activate `frontend-assets-performance` when writing widget CSS/JS, modern fetch, or animation.
- **GSAP & ScrollTrigger Animations:** Activate `gsap-animation-development` when building, modifying, or debugging GSAP v3 timelines, ScrollTrigger (pin, scrub, batch, horizontal scroll), or motion choreography.
- **Tailwind CSS v4 Builds:** Activate `tailwind-v4-plugin-build` when compiling Tailwind v4 styles without leaking preflight.
- **Persian & RTL Accessibility:** Activate `rtl-persian-accessibility` when implementing Persian layouts, logical CSS, or a11y.
- **Load & Stress Testing:** Activate `load-performance-testing` prior to public releases, after query/cache overhauls, or upon explicit request.
- **Token & Context Optimization:** Activate `agent-token-efficiency` when inspecting large files (>500 lines) using grep-first navigation.
- **Project Workflow & Documentation:** Activate `project-workflow-conventions` for task lifecycles, MAP/TASKS documentation, and version bumps.

---

## 2. Project Protection & Scope Discipline

- **Skills are knowledge, not commands:** Loading a skill never authorizes automatic codebase modification. Edit only within explicit scope.
- **Read-Only Default on Audits:** When asked to "review", "audit", or "check", report findings and proposed solutions first. Fix only upon confirmation.
- **Legacy Project Protection:** Do not refactor, upgrade dependencies, rename files, or alter legacy architectures without explicit authorization.
- **Project Precedence:** If a project has its own local `AGENTS.md` or `GEMINI.md`, local project rules take precedence over global guidelines.

---

## 3. Universal Technical Standards

- **Core & Theme Immunity:** Never modify WordPress Core, parent themes (e.g. Astra), or third-party plugins to resolve a custom code issue.
- **Sanitize Input / Escape Output:** Every input must be sanitized at entry; every output must be escaped at the point of printing.
- **Cache Busting on Edits:** Following any modification to plugin code or built assets, increment the patch version (e.g. `0.2.11` -> `0.2.12`) in headers.
- **VCS Discipline:** Never run `git commit` or `git push` without an explicit user instruction.

---

## 4. Evidence Standards

- Require raw tool execution trace. Define statuses: `PASS` (empirically proven), `FAIL` (proven regression), `NOT TESTED` (unexecuted or incomplete evidence), `BLOCKED` (safety or scope barrier).
