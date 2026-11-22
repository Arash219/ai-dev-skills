---
name: dev-skills-router
description: Central index and skill selection guide for Arash's centralized development skills library (WordPress, Elementor, security, release audits, code quality, performance, GSAP v3/ScrollTrigger animations, load testing, token efficiency, Persian RTL, workflow conventions). Use when the user asks to "apply the skills", "review this project with the skills", asks which skills exist, or starts work on a project and needs the right standards identified. Never applies skills to a project unless the user explicitly requested that scope.
---

# Dev Skills Router

Central skills library: `C:\Users\Arash\.claude\skills\` (global, shared across all web projects).
Complete repository index: `README.md` in the library root.

---

## 1. Governing Principles

1. **Skills are Knowledge, Not Action:** Loading a skill never authorizes automatic codebase modification. Edit only within the scope explicitly requested by the user.
2. **Scope Discipline:** If asked to "Review module X with security skill", perform a read-only audit of module X. Do not modify surrounding files or expand scope unasked.
3. **Legacy Projects Stay As-Is:** Legacy projects predate these standards. Do not refactor, upgrade dependencies, rename files, or "clean up" legacy code unless explicitly ordered.
4. **Project Precedence:** If a project has its own local rules (`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`), local project rules take precedence over global skills in cases of direct conflict.
5. **Read-Only First on Audits:** When asked to "audit", "review", or "check", report findings, file locations, and proposed remediation first. Wait for confirmation before applying changes.
6. **No Autonomous Commits:** Never run `git commit` or `git push` without an explicit instruction.

---

## 2. Skills Catalog & Trigger Matrix

| Skill Name | Purpose & Domain | Trigger When | Do NOT Trigger When (Negative Triggers) |
|---|---|---|---|
| `dev-skills-router` | Central skill index, disambiguation, and multi-skill composition | User asks which skills exist, asks to "apply the skills", or starts a multi-domain task needing routing | Single narrow coding task where the target domain skill is already unambiguous |
| `wp-elementor-widgets` | Standalone Elementor widget PHP architecture (Controls, templates, asset handle depends, host isolation) | Creating, modifying, or reviewing custom Elementor widgets or controls | Standalone non-Elementor Gutenberg blocks, host theme templates, or pure CSS build config |
| `wp-plugin-security` | Inline development security (validation, sanitization, escaping, nonces, capabilities, uploads, webhooks) | Writing or reviewing PHP/JS handling user input, options, meta, forms, AJAX/REST, or WooCommerce fields | Comprehensive pre-release system audit or penetration test (use `security-release-audit`) |
| `security-release-audit` | Independent pre-release security gate (threat modeling, OWASP Top 10, IDOR, WooCommerce payment/order security, CVEs, CVSS report) | Preparing a release, conducting full vulnerability assessments, or executing a release security gate | Routine feature coding or inline sanitization/escaping checks on a single file (use `wp-plugin-security`) |
| `wp-code-quality-testing` | PHP/OOP/WooCommerce coding conventions, `php -l`, PHPCS, PHPStan, Semgrep execution, PHPUnit/Brain Monkey, Playwright E2E | Running syntax/lint/static checks, fixing PHP/WP hook bugs, adding unit/E2E tests, or verifying WooCommerce CRUD/HPOS code | Pre-release vulnerability gate (use `security-release-audit`) or HTTP load testing (use `load-performance-testing`) |
| `frontend-assets-performance` | Conditional asset enqueueing, dev vs. prod bundles, GPU animations, `IntersectionObserver`, `fetch()`, DOM/font/image performance | Writing or auditing widget CSS/JS, animations, carousels, menus, `fetch()` AJAX, or asset weight | Server concurrency/VU load benchmarking (use `load-performance-testing`) or Tailwind CLI config (use `tailwind-v4-plugin-build`) |
| `gsap-animation-development` | GSAP v3 & ScrollTrigger animation architecture (timelines, pin/scrub/batch, horizontal scroll, `gsap.context`/`matchMedia` cleanup, WP/Elementor conditional loading, Tailwind v4 & RTL compatibility) | Building, reviewing, or debugging GSAP v3 / ScrollTrigger animations, scroll-driven storytelling, horizontal scroll, or timeline choreography in WP/Elementor/Tailwind v4 | Simple CSS transitions/hover effects or non-GSAP asset checks (use `frontend-assets-performance`) |
| `tailwind-v4-plugin-build` | Tailwind CSS v4 CLI setup without Preflight leak, CSS-first `@theme`/`@source`, Windows `npm.cmd`/`npx.cmd` builds | Setting up or modifying Tailwind v4 entry files, compiling CSS, or fixing `package.json` build scripts | Vanilla CSS without Tailwind, general JS runtime performance, or unprompted rebuilds in legacy projects |
| `rtl-persian-accessibility` | Persian typography, numeral/character normalization, CSS logical properties, BiDi (`<bdi>`), RTL sliders, WCAG a11y | Building or auditing RTL/Persian UIs, text helpers, forms/tables, carousels, keyboard navigation, or contrast/a11y | Pure backend PHP/SQL tasks or non-UI build configuration |
| `load-performance-testing` | Safe HTTP load/stress/spike/soak test design with k6, Run-ID isolation, WooCommerce 10-domain cleanup, telemetry | Planning or executing multi-user k6 load benchmarks before launch or after major query/cache overhauls | Everyday single-widget asset checks or browser interaction E2E tests (use `frontend-assets-performance` / `wp-code-quality-testing`) |
| `agent-token-efficiency` | Lean AI context management: grep-first discovery, ranged reads (60–150 lines), progressive disclosure, stop conditions | Navigating large files (>500 lines), exploring multi-module codebases, or optimizing agent tool usage | As an excuse to skip required security checks, syntax verification (`php -l`), or reading full security-critical guards |
| `project-workflow-conventions` | Proportional task lifecycle, project discovery, `MAP`/`TASKS` conventions, patch version bumping, backup/DoD rules | Organizing multi-step project delivery, bumping plugin versions after edits, or updating project docs | Trivial read-only Q&A where no project files are inspected or modified |

---

## 3. Skill Activation: Three Runtime States

To understand how agents interact with skills:
- **Available:** The skill folder and `SKILL.md` exist on disk and are registered in tool configs (`skills.json` or `~/.claude/skills/`).
- **Discovered:** The AI engine has parsed the YAML frontmatter (`name` and `description`) into its active tools list.
- **Invoked:** The agent has loaded the full instructions into its reasoning context and actively applies its methodologies to execute the user's task.

---

## 4. Multi-Stage Task Composition

For complex multi-stage tasks, combine skills in sequential order:

```text
[New Widget Task] ──────> 1. wp-elementor-widgets (Structure & Controls)
                                │
                                ▼
                          2. tailwind-v4-plugin-build (Styles & Compile)
                                │
                                ▼
                          3. rtl-persian-accessibility (RTL & A11y)
                                │
                                ▼
                          4. wp-plugin-security (Input/Output Hygiene)
                                │
                                ▼
                          5. wp-code-quality-testing (PHPCS, PHPStan, Syntax)
```

```text
[Pre-Release Gate] ────> 1. security-release-audit (Comprehensive Vulnerability Audit)
                                │
                                ▼
                          2. load-performance-testing (k6 Benchmark & Capacity Verification)
                                │
                                ▼
                          3. project-workflow-conventions (Version Bump & Release Delivery)
```

---

## 5. Conflict Resolution, Disambiguation & Co-Activation Rules

1. **`wp-plugin-security` vs. `security-release-audit`:**
   - Use `wp-plugin-security` when writing secure code or reviewing a specific feature/file during active development.
   - Use `security-release-audit` for an independent, read-only, 11-step pre-release vulnerability assessment and OWASP/CVSS release gate. Never activate both to duplicate the same checks.
2. **`wp-code-quality-testing` vs. `wp-plugin-security` / `security-release-audit`:**
   - Use `wp-code-quality-testing` for PHP/OOP/WooCommerce architecture, linters (`php -l`, PHPCS, PHPStan, Semgrep execution), PHPUnit/Brain Monkey, and Playwright E2E tests. Pair with `wp-plugin-security` when new inputs, endpoints, or data outputs are authored.
3. **`wp-elementor-widgets` vs. `frontend-assets-performance` vs. `tailwind-v4-plugin-build`:**
   - `wp-elementor-widgets` governs PHP widget classes, `register_controls()`, templates, and asset handle declarations.
   - `frontend-assets-performance` governs client-side JS/CSS runtime efficiency, GPU animations, `IntersectionObserver`, `fetch()`, and asset weight.
   - `tailwind-v4-plugin-build` governs Tailwind v4 CLI setup, no-Preflight CSS entry files, and `npm.cmd` builds.
4. **`frontend-assets-performance` vs. `load-performance-testing`:**
   - `frontend-assets-performance` optimizes browser rendering and asset delivery; `load-performance-testing` designs concurrent HTTP/VU load tests with k6 and server telemetry.
5. **`gsap-animation-development` vs. `frontend-assets-performance`:**
   - `gsap-animation-development` governs GSAP v3 / ScrollTrigger timelines, `gsap.context()`, `gsap.matchMedia()`, and pinned/scrubbed scroll choreography; `frontend-assets-performance` governs lightweight CSS transitions, `IntersectionObserver` reveals, `fetch()`, and general asset budgeting.
6. **Anti-Keyword-Trap Rule:**
   - Do not activate heavy skills (`load-performance-testing`, `security-release-audit`) merely because a prompt mentions words like "slow", "test", or "security" in a narrow routine coding task. Match the actual intent (e.g., "slow widget JS" -> `frontend-assets-performance`; "add nonce to AJAX" -> `wp-plugin-security`).
7. **Explicit User Override & Ambiguous Tasks:**
   - Explicit user instructions (e.g., "use only skill X", "skip load testing") always override default routing.
   - If a request is ambiguous (e.g., "check this plugin"), ask a brief clarifying question or default to a lightweight read-only check before launching full audits.
8. **Preventing Duplicate Work Across Co-Activated Skills:**
   - When multiple skills are combined in a workflow, execute shared checks (`php -l`, nonce/escaping verification, conditional asset presence check) once rather than repeating them per skill.
