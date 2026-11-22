---
name: tailwind-v4-plugin-build
description: Using Tailwind CSS v4 CLI inside a WordPress plugin or theme without Preflight leaking into the host site: per-feature source files, per-feature builds, package.json script pattern, Windows PowerShell npm.cmd/npx.cmd usage. Use when adding or changing Tailwind sources, building CSS, or setting up styles for a new widget.
---

# Tailwind v4 in a WordPress plugin

## Rules

- **Official Tailwind v4 CLI (`@tailwindcss/cli`) with CSS-First Config:** Never use `tailwind.config.js` or v3 `@tailwind base/components/utilities;` directives unless maintaining an explicit legacy setup; configure tokens via `@theme` and scan paths via `@source` inside CSS.
- **No Global Preflight & Full CSS Isolation (Critical):** Never use bare `@import "tailwindcss";` in a WordPress plugin because it injects `preflight.css`, resetting headings, buttons, borders, and margins across the host theme (e.g. Astra), WP Admin, and Elementor editor. Import only `theme.css` and `utilities.css` into explicit layers, disable automatic full-repo scanning with `source(none)`, and isolate classes (`pf:flex`, `pf:ms-4`) plus CSS variables (`--pf-*`) using `prefix(...)` on **both** imports:
  ```css
  /* src/<feature>.css */
  @layer theme, components, utilities;
  @import "tailwindcss/theme.css" layer(theme) prefix(pf);
  @import "tailwindcss/utilities.css" layer(utilities) source(none) prefix(pf);

  @source "../widgets/<feature>/**/*.php";
  @source "../templates/<feature>/**/*.php";

  @theme {
    --font-sans: "Vazirmatn", system-ui, sans-serif;
  }
  ```
- **Namespace & Existing Project Consistency:** Use a unique plugin prefix in `prefix(...)` for new plugins so generated utilities and CSS custom properties never collide with host themes or other plugins. In existing plugins that already ship unprefixed utilities, follow the existing plugin convention (never mix prefixed and unprefixed styles in one plugin) and scope all custom rules/variables under `.prefix-<widget>`.
- **Per-Feature Architecture:** One source in `src/<feature>.css` compiling to one minified file in `assets/css/<feature>.css`. Shared tokens live in a small shared partial imported by features, never duplicated. Each widget loads only its own compiled file.
- Never hand-edit built files in `assets/css`; edit `src/` and rebuild. Never load the Tailwind Play CDN in plugins.
- Use logical properties (`ms-*`, `me-*`, `ps-*`, `start-*`) for RTL (see `rtl-persian-accessibility`).
- The user owns the design identity: do not invent visual identity; ask when no design/reference is given.

## package.json script pattern

```json
{
  "scripts": {
    "dev:<feature>": "npx @tailwindcss/cli -i ./src/<feature>.css -o ./assets/css/<feature>.css --watch=always",
    "build:<feature>": "npx @tailwindcss/cli -i ./src/<feature>.css -o ./assets/css/<feature>.css --minify",
    "build": "run-s build:<a> build:<b>"
  }
}
```

## Commands (PowerShell on Windows)

```bash
cd wp-content/plugins/<plugin>
npm.cmd run build
npm.cmd run dev:<feature>
```

Use `npm.cmd` / `npx.cmd`, not `npm` / `npx`. `npm.cmd` writes progress to stderr, which PowerShell may show as a NativeCommandError even on success: check the "Done in …ms" lines and file timestamps.

## Do not

- Install, remove, or upgrade packages unless asked (the user installs Tailwind).
- Run a build in a legacy project unprompted; builds rewrite output files.
