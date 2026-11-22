# Standard Project Documentation Architecture

A standardized project repository maintains clean separation of concerns across dedicated markdown files at the project root:

| File | Primary Responsibility | Maintenance Rules |
|---|---|---|
| `MAP.md` | Fast routing index: maps tasks to relevant files, identifies large files (>500 lines) with search patterns, and lists forbidden directories. | Read first before touching code. Update immediately whenever new classes, templates, widgets, or assets are added. |
| `TASKS.md` | Single source of truth for task status: Backlog, In-Progress, and Done. | Exactly one task in progress at a time. Completed tasks are single-line entries with ID (e.g. `[T36] Completed artwork filter query`). |
| `WORKFLOW.md` | Operational runbook: exact steps required from task start to completion. | Defines verification standards, version bumping rules, and the project's Definition of Done. |
| `ARCHITECTURE.md` | System boundaries, tech stack, class structure, hooks, data flow, and architectural decisions. | Single source of truth for architectural design. Update when new classes, hooks, or filters are introduced. |
| `DATABASE.md` | Storage schema: tables, custom post types, taxonomies, meta keys, options, and migration hooks. | Documents all meta keys, options schemas, and deprecations. |
| `SECURITY.md` | Project-specific threat model, capability checks, nonces, and sanitization tables. | Review before handling any user input or output. |
| `REQUIREMENTS.md` | Scope boundaries, functional and non-functional requirements, and design references. | Distinguishes in-scope features from out-of-scope boundaries. Documents design reference policies. |
| `LOAD-TESTING.md` | Performance and load testing protocols, test thresholds, and report templates. | Executed only prior to release or upon explicit request. |

## File Size & Navigation Guidelines

- **Keep MAP.md Compact:** It should be a table and quick grep guide, not an essay.
- **Large Files Section in MAP.md:** Any file exceeding 500 lines must be documented with its grep search pattern so agents avoid reading the entire file.
- **Zero-Token Auto-Index Refresh:** Run `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Arash\.claude\tools\generate-project-map.ps1" -ProjectPath "<root>"` to build a fresh `MAP.md` (or update only the `<!-- AUTO-INDEX-START --> ... <!-- AUTO-INDEX-END -->` section inside an existing hand-written `MAP.md`, automatically saving a `.bak` copy).
- **Single Source of Truth:** Never duplicate architectural rules or database schemas across multiple documents. Maintain the fact in its primary file and link to it.