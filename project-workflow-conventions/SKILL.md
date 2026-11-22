---
name: project-workflow-conventions
description: Project management and task lifecycle conventions for development projects. Standardizes documentation structures (MAP.md, TASKS.md, WORKFLOW.md, ARCHITECTURE.md, DATABASE.md, SECURITY.md, REQUIREMENTS.md), task execution phases (pre-task, implementation, version bump, targeted testing, done definition), third-party system boundaries, and design reference policies. Use when organizing, starting, or delivering development tasks across projects.
---

# Project Workflow Conventions & Standards

Standardized methodology for executing development tasks, managing versioning, and honoring project boundaries.

## References

- [docs-layout.md](./references/docs-layout.md) - When to read: consult for standardized file layouts and section templates for MAP.md, TASKS.md, ARCHITECTURE.md, and DATABASE.md.

---

## 1. Proportional Workflow Overhead & Project Discovery

1. **Understand Before Modifying:** Inspect existing directory layout, local rule files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `MAP.md`), and build/dependency manifests (`composer.json`, `package.json`) before editing any code.
2. **Scale Overhead to Task Complexity:**
   - **Small / Single-File Fix (< 20 lines):** Read target code, apply surgical fix, bump patch version (if plugin code/assets changed), run `php -l`, and report concisely. Do **not** generate `MAP.md`, `TASKS.md`, or extra documentation files in a project that does not already use them.
   - **Medium Feature / Multi-File Task:** Decompose into ordered steps, verify helper/hook dependencies, implement, bump patch version, run targeted checks, and update existing project docs (`TASKS.md`, `MAP.md`, `ARCHITECTURE.md`) if present.
   - **Large / Architectural / Destructive Task:** Present an implementation plan, create a backup/recovery checkpoint, and obtain explicit user approval before modifying files or schemas.
3. **Backup & Destructive Operation Guardrails:** Never execute destructive operations (deleting files, dropping/altering DB tables, bulk formatting via `phpcbf`, or overwriting configs) without explicit user approval and a verified backup checkpoint.

---

## 2. Task Execution Lifecycle

Every development task must follow this sequential progression:

### Phase 1: Pre-Implementation
1. **Verify Task Status:** When the project tracks tasks in `TASKS.md`, ensure the active task is marked "In Progress" and work on one active task at a time.
2. **Consult Routing (Zero-Token Indexing):** Check `MAP.md` (if present) to identify target files and existing helper functions before writing new code. On medium/large projects lacking `MAP.md`, generate one instantly with zero LLM tokens using `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Arash\.claude\tools\generate-project-map.ps1" -ProjectPath "<project-or-plugin-root>"` (do not create extra docs for tiny <20-line single-file fixes).
3. **Design Identity Policy:** If a task involves visual UI and no design mockup or reference is provided, **ask the user**. Never invent visual branding or styling autonomously.
4. **Architectural Alignment:** For multi-file changes or architectural decisions with multiple options, provide a brief proposal and obtain confirmation before coding.

### Phase 2: Implementation
1. **Surgical Changes:** Keep edits small, focused, and reviewable. Never perform broad refactoring without explicit authorization.
2. **Boundary Enforcement:** Modify only files within the authorized project directory (e.g. `wp-content/plugins/<plugin-name>/`). Never edit core systems, parent themes, or third-party dependencies.
3. **Naming Conventions:** Enforce consistent prefixes across functions (`prefix_`), classes (`Prefix_*`), constants (`PREFIX_*`), and text domains.
4. **Security & Performance:** Sanitize all input, escape all output, verify capabilities and nonces. Load assets conditionally only where needed.
5. **Asset Compilation:** When source styles change, compile via the designated build script (e.g. `npm.cmd run build`). Never hand-edit compiled output files.

### Phase 3: Automated Version Bump (Cache Busting)
- **Automatic Patch Bump:** Following any modification to plugin code or built assets, automatically increment the patch version (e.g. `0.2.11` -> `0.2.12`) in:
  1. The main plugin header (`Version: x.x.x`)
  2. The version constant definition (e.g. `define( 'PREFIX_VERSION', 'x.x.x' )`)
- **Rule:** Perform this bump automatically without requiring the user to prompt for it separately. This ensures browser and server asset caches are immediately busted upon deployment. (Editing root markdown files does not require a version bump).

### Phase 4: Targeted Verification
Run only checks relevant to the files modified:

| Changed Surface | Required Verification |
|---|---|
| **PHP Logic** | `php -l` syntax check, PHPStan, WordPress Coding Standards (phpcs) |
| **Security / Data** | Semgrep security rules + manual review against `SECURITY.md` |
| **Widget / Controls** | Elementor Editor registration check, control rendering, preview |
| **CSS / JS / Template** | Frontend rendering, responsive views (mobile/tablet/desktop), RTL alignment |
| **Interactions** | Browser events, keyboard navigation, `prefers-reduced-motion` compliance |
| **Assets** | Verify assets are completely absent on pages not utilizing the feature |

> **Honest Reporting:** If a testing tool is not installed or an environment check could not be run, explicitly report it as "Not Run" along with the reason. Never claim a check passed if it was not executed.

### Phase 5: Task Completion & Delivery
1. **Update Task Log:** Move the task to "Done" in `TASKS.md` with a concise one-line summary and task ID.
2. **Update Architecture Docs:** If new hooks, classes, or files were introduced, update `ARCHITECTURE.md` and refresh `MAP.md` via `C:\Users\Arash\.claude\tools\generate-project-map.ps1` (which safely updates its `<!-- AUTO-INDEX-START -->` section while preserving manual notes).
3. **Concise Report:** Provide a brief summary: what changed, what was verified, and any unverified items.
4. **No Auto-Advance:** Never proceed to the next backlog task without explicit user direction.
5. **VCS Discipline:** Never run `git commit` or `git push` unless explicitly requested.

---

## 3. Definition of "Done"

A task is officially complete only when:
- [ ] Code is implemented according to specifications
- [ ] Version number is incremented (for code/asset changes)
- [ ] Asset build has compiled successfully (if CSS/JS was modified)
- [ ] Relevant quality and syntax checks have passed (unrun checks explicitly marked "Not Run")
- [ ] Existing documentation (`TASKS.md`, `ARCHITECTURE.md`, `MAP.md`) reflects the changes where applicable
- [ ] User has been delivered a concise summary

---

## 4. Design Reference & Boundary Principles

- **Inspiration vs. Implementation:** External reference sites (e.g. design awards, client-provided URL links) serve solely as visual or motion inspiration. Direct copying of code, HTML structure, assets, or proprietary styles from reference sites is strictly forbidden.
- **Third-Party Immunity:** Never modify host themes (e.g. Astra), platform cores (e.g. WordPress, Elementor Core), or third-party plugins to resolve an issue in custom code. Custom extensions must adapt to their host environment cleanly.