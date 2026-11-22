---
name: agent-token-efficiency
description: Operational rules for AI coding agents to minimize token consumption while maximizing technical accuracy. Covers surgical file reading, Grep-first navigation, ranged reading (60–150 lines), avoiding full-file rewrites, parallel tool execution, smart subagent delegation, concise reporting, and single-source-of-truth documentation. Use when navigating large codebases, reading files over 500 lines, writing code edits, or optimizing LLM context usage.
---

# Agent Token Efficiency & Context Management

Engineering practices for AI coding agents to maintain lean context windows, minimize token usage, and deliver accurate results with minimal reads and writes.

---

## 1. Reading Practices

The fundamental rule: **Never guess file locations; grep before reading.**

1. **Consult the Project Routing Index First:**
   - Look for `MAP.md`, `README.md`, or architecture documents to identify the correct file path before exploring.
   - **Zero-Token Map Auto-Generator:** If a medium/large project lacks `MAP.md` (or its `MAP.md` is outdated after structural edits), generate/refresh it in `< 1s` with zero LLM tokens before scanning files manually:
     `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\Arash\.claude\tools\generate-project-map.ps1" -ProjectPath "<project-or-plugin-root>"`
     (Preserves existing hand-written `MAP.md` content automatically via `<!-- AUTO-INDEX-START -->` blocks.)
2. **Grep Before Read:**
   - Locate the exact line numbers or function definition using regex/grep tools (`function \w+\(`, `class \w+`, or exact symbol names).
   - Once located, read only the target section using ranged reads (`StartLine` and `EndLine`, typically 60 to 150 lines).
3. **Files Over 500 Lines:**
   - **Never read large files in their entirety.**
   - Search for section headings (e.g. `^## ` in markdown) or class method signatures (e.g. `function register_`) to pinpoint the specific block.
   - Prefer ranged reads (60–150 lines) located via grep, and expand the range whenever a security check, capability/nonce guard, or control-flow block spans across the read boundary.
4. **No Redundant Re-Reading:**
   - Avoid re-reading a file you have already inspected in the same session unless external modifications occurred.
   - After performing an edit, do not read the file again solely to verify the edit succeeded; trust the tool's verification output or run a linter/syntax check.
5. **Strict Directory Exclusion:**
   - Never read, grep, or traverse:
     - `node_modules/`
     - `vendor/` and `assets/vendor/`
     - Compiled assets (e.g. `dist/`, `assets/css/*.css`, minified files)
     - Core systems or third-party plugins outside the project scope
6. **Progressive Disclosure for Skills:**
   - Read `SKILL.md` first; load `references/*.md` files only when their specific `When to read` trigger applies to the current task.

---

## 2. Writing Practices

1. **Surgical Edits over Full Rewrites:**
   - Always perform targeted, contiguous edits on specific lines. Never rewrite an entire 500+ line file to change a 10-line function.
2. **Helper Extraction:**
   - Extract repeated logic into shared helper functions rather than duplicating code blocks across multiple files.
3. **No Fluff or Over-Commenting:**
   - Do not add verbose AI comments (e.g. `// Added by AI assistant`). Match the existing commenting style of surrounding code.
   - Preserve existing documentation and comments untouched unless directly related to the modification.

---

## 3. Parallel Execution & Subagents

1. **Parallel Tool Invocation:**
   - When independent searches or reads are needed, invoke them in parallel within a single turn rather than sequentially.
2. **Strategic Subagent Delegation:**
   - Delegate broad multi-file searches, complex code explorations, or deep doc reviews to specialized subagents. This prevents raw exploration noise from polluting the parent conversation's context window.
   - For small, straightforward tasks (1–3 tool calls), execute them directly in the main agent; invoking a subagent carries its own token and orchestration overhead.

---

## 4. Reporting & Communication

1. **Concise, Factual Answers:**
   - State clearly: what was done, what tests ran, what tests failed or did not run.
   - Do not re-print large code diffs or copy-paste whole files that the user can already inspect in the editor interface.
2. **Filter Command Outputs:**
   - Truncate verbose shell command outputs using PowerShell pipes (e.g. `| Select-Object -First 20` or specific property selections) to prevent massive terminal output from flooding the context.
3. **Single Option Recommendations:**
   - Recommend one clear, best solution rather than detailing numerous alternatives that won't be used.

---

## 5. Documentation Maintenance (Single Source of Truth)

1. **No Fact Duplication:**
   - Each architectural fact, convention, or requirement belongs in exactly one document. Other documents should link or refer to it.
2. **Compact Task Logs:**
   - Completed tasks in task logs (`TASKS.md`) should remain clean, single-line entries.

---

## 6. Stop Conditions & Priority Overrides (Correctness & Security First)

1. **Search Stop Conditions:**
   - Stop searching as soon as (a) the target symbol definition and its active call sites in scope are identified, or (b) 2–3 targeted grep patterns confirm a symbol does not exist.
   - Do not scan unrelated modules once sufficient context to implement and verify the task is collected.
2. **Strict Priority Hierarchy:**
   - `Security & Safety > Correctness & Required Validation > User Requirements > Necessary Project Context > Token Efficiency`
   - Token optimization never justifies skipping syntax/linter checks (`php -l`), omitting capability/nonce/escaping verification, ignoring user requirements, or guessing unseen code structure.