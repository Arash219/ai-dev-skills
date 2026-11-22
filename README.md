# Centralized Development Skills Library

Permanent, centralized development knowledge base and operational skills library for web, PHP, JavaScript, and WordPress development projects.

- **Primary Storage Location:** `C:\Users\Arash\.claude\skills\` (User-level global directory)
- **Supported AI Coding Environments:** Claude Code CLI, Google Antigravity, and compatible agentic tools.
- **Project Scope:** Shared across all projects without modifying individual project files.

---

## 1. Directory Structure

```text
C:\Users\Arash\.claude\skills\
├── README.md                          # Central documentation and index (this file)
├── setup-device.ps1                   # One-command setup script for syncing onto a new device
├── config/                            # Antigravity global config backups (GEMINI.md, skills.json)
├── docs/                              # Persian quick-reference docs (Markdown, HTML, PDF)
├── tools/                             # Helper scripts (generate-project-map.ps1, validate-skills.ps1)
├── project-skills/                    # Archived/project-scoped skills (e.g., dokkan/*.skill.md)
├── dev-skills-router/                 # Master skill index and selection guide
│   └── SKILL.md
├── security-release-audit/            # Comprehensive pre-release security audit & gate
│   ├── SKILL.md
│   └── references/
│       ├── vulnerability-checklist.md # OWASP Top 10, Injection, Auth, CSRF
│       ├── wp-woocommerce-threats.md  # WP nonces, capabilities, WooCommerce order/payment security
│       ├── dependency-and-secrets.md  # Composer/npm audit, regex secret detection
│       └── audit-report-template.md   # Standardized security audit report dossier
├── wp-plugin-security/                # Inline development security checklist, sanitization, nonces
│   ├── SKILL.md
│   └── references/
│       └── sanitize-escape-table.md   # Per-data-type sanitize/escape matrix, nonce helpers
├── load-performance-testing/          # 6 load testing methodologies, k6 modular engine, telemetry
│   ├── SKILL.md
│   └── references/
│       ├── load-test-types-and-runbook.md # 6 test methodologies, stepped profiles, abort triggers
│       ├── k6-modular-architecture.md     # k6 modular engine, journals, crash-resilient cleanup
│       ├── server-telemetry-monitoring.md # Host vs target telemetry (Laragon, Linux, LiteSpeed, Shared)
│       └── report-template.md             # Benchmark report with P50/P95/P99, RPS, safe capacity
├── wp-code-quality-testing/           # Linters, static analysis, unit tests, E2E browser tests
│   ├── SKILL.md
│   └── references/
│       ├── woocommerce-architecture-and-development.md # HPOS, CRUD, checkout hooks, payment security
│       ├── modern-php-patterns.md                      # PSR-4, namespaces, DI, strict types, exceptions
│       └── testing-matrix-phpunit-playwright.md        # Brain Monkey mocking, Playwright E2E specs
├── wp-elementor-widgets/              # WordPress & Elementor custom widget architecture
│   ├── SKILL.md
│   └── references/
│       └── controls-patterns.md       # Large widget method layout, control helpers, query architecture
├── frontend-assets-performance/       # Asset budgeting, GPU animation, conditional enqueuing
│   ├── SKILL.md
│   └── references/
│       └── modern-js-ajax-patterns.md # Native fetch, AbortController, safe DOM without innerHTML
├── gsap-animation-development/        # GSAP v3 & ScrollTrigger animation architecture (WP/Elementor/Tailwind v4/RTL)
│   ├── SKILL.md
│   └── references/
│       └── wp-elementor-gsap-patterns.md # WP registration, Elementor lifecycle hooks, RTL horizontal scroll, batch, quickTo
├── tailwind-v4-plugin-build/          # Tailwind CSS v4 CLI in plugins, no-preflight rules, PowerShell build quirks
│   └── SKILL.md
├── rtl-persian-accessibility/         # Persian typography, CSS logical properties, RTL carousels, a11y
│   ├── SKILL.md
│   └── references/
│       └── text-processing-helpers.md # Word-safe truncation (PHP), ZWNJ, Persian numerals, client clamping
├── agent-token-efficiency/            # Context optimization, Grep-first navigation, ranged reading
│   └── SKILL.md
└── project-workflow-conventions/      # Documentation standards, task lifecycles, version bumping, DoD
    ├── SKILL.md
    └── references/
        └── docs-layout.md             # Repository documentation layout (MAP, TASKS, WORKFLOW, etc.)
```

---

## 2. Complete Skills Inventory

| Skill Name | Purpose & Domain | Trigger When | Reference Files |
|---|---|---|---|
| **`dev-skills-router`** | Central index, runtime states (Available, Discovered, Invoked), multi-skill orchestrator. | User asks to "apply skills", "review with skills", or asks which skills exist. | None (self-contained) |
| **`security-release-audit`** | Pre-release security gate, OWASP Top 10, IDOR, WooCommerce order/payment security, secret scanning. | Preparing releases, conducting vulnerability assessments, or performing penetration test audits. | `vulnerability-checklist.md`<br>`wp-woocommerce-threats.md`<br>`dependency-and-secrets.md`<br>`audit-report-template.md` |
| **`wp-plugin-security`** | Inline coding security checklist: input sanitization, output escaping, nonces, capabilities. | Writing or reviewing code handling user input, options, meta, forms, or public endpoints. | `sanitize-escape-table.md` |
| **`load-performance-testing`** | 6 load testing types (Smoke, Baseline, Load, Stress, Spike, Soak), k6 modular engine, persistent journals. | Prior to public launches, after major architectural/cache changes, or upon explicit request. | `load-test-types-and-runbook.md`<br>`k6-modular-architecture.md`<br>`server-telemetry-monitoring.md`<br>`report-template.md` |
| **`wp-code-quality-testing`** | Code quality verification: `php -l`, PHPStan, phpcs, Semgrep, Brain Monkey unit tests, Playwright E2E. | Running lints, static analysis, preparing releases, or validating completed code. | `woocommerce-architecture-and-development.md`<br>`modern-php-patterns.md`<br>`testing-matrix-phpunit-playwright.md` |
| **`wp-elementor-widgets`** | Architecture for standalone Elementor widgets (Controls, templates, per-widget assets, host isolation). | Building, modifying, or reviewing custom Elementor widgets, controls, or templates. | `controls-patterns.md` |
| **`frontend-assets-performance`** | Frontend performance: conditional enqueuing, GPU-friendly animations, IntersectionObserver, modern client fetch. | Writing or reviewing widget CSS/JS, carousels, mega-menus, scroll interactions, or auditing asset sizes. | `modern-js-ajax-patterns.md` |
| **`gsap-animation-development`** | GSAP v3 & ScrollTrigger architecture: timelines, pin/scrub/batch, horizontal scroll, `gsap.context`/`matchMedia`, WP/Elementor & Tailwind v4/RTL integration. | Building, reviewing, or debugging GSAP v3 / ScrollTrigger animations, scroll-driven storytelling, or timeline choreography. | `wp-elementor-gsap-patterns.md` |
| **`tailwind-v4-plugin-build`** | Tailwind CSS v4 CLI integration without global Preflight leaking into WordPress themes, Windows build quirks. | Adding or compiling Tailwind styles, configuring package scripts, or organizing `src/` vs `assets/css/`. | None (self-contained) |
| **`rtl-persian-accessibility`** | RTL layout with CSS logical properties, Persian typography line-heights, word-safe truncation, carousel RTL inversion, a11y. | Designing or auditing RTL layouts, Persian text processing, keyboard accessibility, or screen reader compatibility. | `text-processing-helpers.md` |
| **`agent-token-efficiency`** | Lean context management for AI agents: Grep-before-read, ranged reading (60–150 lines), surgical edits. | Navigating large codebases, reading files over 500 lines, or optimizing AI session tokens. | None (self-contained) |
| **`project-workflow-conventions`** | Project management standards: MAP.md, TASKS.md, WORKFLOW.md, automatic patch version bumping, Definition of Done. | Starting a new task, managing task lifecycles, organizing project documentation, or releasing versions. | `docs-layout.md` |

---

## 3. How Discovery Works in Both Environments

### A. In Claude Code CLI
1. Claude Code scans `~/.claude/skills/` (resolving to `C:\Users\Arash\.claude\skills\`).
2. Each folder containing a `SKILL.md` file with YAML frontmatter (`name` and `description`) is indexed natively into the agent's available tools catalog.
3. Under **progressive disclosure**, only skill names and descriptions are loaded into the initial context; full instructions are retrieved on-demand when the skill is activated.

### B. In Google Antigravity
1. Antigravity loads global declared configurations from `C:\Users\Arash\.gemini\config\skills.json`.
2. `skills.json` points to `C:/Users/Arash/.claude/skills`, registering the exact same physical folder.
3. `C:\Users\Arash\.gemini\config\GEMINI.md` provides an **always-on global rule** enforcing read-only defaults during audits, project protection, and reminding the agent of available skills.

---

## 4. Operational Rules & Project Protection

1. **Skills are Knowledge, Not Action:** Loading a skill never authorizes automatic edits. Code modifications occur only within the scope explicitly requested by the user.
2. **Strict Scope Discipline:** If the user asks to "Review module X with the security skill", perform a read-only audit of module X. Do not modify surrounding files or expand scope unasked.
3. **Legacy Project Protection:** Existing projects were built at different times with different architectures. Do not refactor, upgrade dependencies, rename files, or "clean up" legacy code unless explicitly ordered to do so.
4. **Project Precedence:** If a project contains its own local `AGENTS.md`, `GEMINI.md`, or `CLAUDE.md`, project-level rules take precedence over global skills in cases of direct conflict.
5. **Read-Only First on Audits:** When asked to "audit", "review", or "check", report findings, file locations, and proposed remediation first. Wait for user confirmation before applying fixes.
6. **No Autonomous Commits:** Never run `git commit` or `git push` without an explicit user command.
7. **Cache Busting on Plugin Edits:** After modifying plugin code or compiled assets, automatically increment the patch version (e.g. `0.2.11` -> `0.2.12`) in the plugin header and version constant.

---

## 5. Multi-Device Installation & GitHub Sync

To access all 12 centralized global skills (plus helper tools, Antigravity rules, and reference docs) from any other machine:

### Initial Setup on a New Windows Device
```powershell
# 1. Clone the private skills repository into ~/.claude/skills
git clone https://github.com/Arash219/ai-dev-skills.git "$HOME\.claude\skills"

# 2. Run the device setup script (installs ~/.claude/tools/* and registers ~/.gemini/config/skills.json + GEMINI.md)
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.claude\skills\setup-device.ps1"
```

### Initial Setup on macOS / Linux
```bash
# 1. Clone into ~/.claude/skills (Claude Code discovers skills automatically)
git clone https://github.com/Arash219/ai-dev-skills.git "$HOME/.claude/skills"

# 2. Copy helper scripts to ~/.claude/tools/
mkdir -p "$HOME/.claude/tools"
cp "$HOME/.claude/skills/tools/"* "$HOME/.claude/tools/"

# 3. Configure Google Antigravity (~/.gemini/config/)
mkdir -p "$HOME/.gemini/config"
cp "$HOME/.claude/skills/config/GEMINI.md" "$HOME/.gemini/config/GEMINI.md"
printf '{\n  "entries": [\n    {\n      "path": "%s/.claude/skills"\n    }\n  ]\n}\n' "$HOME" > "$HOME/.gemini/config/skills.json"
```

### Keeping Devices in Sync
```powershell
# Pull latest skill updates on any device
git -C "$HOME\.claude\skills" pull --ff-only
```

> **Note on Project-Local Dokkan Skills:** The 3 `dokkan-*` skills are backed up under `project-skills/dokkan/*.skill.md` so they do not pollute global discovery across unrelated projects. To restore them inside a Dokkan workspace, copy them to `<dokkan-root>\.agents\skills\<name>\SKILL.md`.
