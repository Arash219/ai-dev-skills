---
name: wp-elementor-widgets
description: Standards for building custom Elementor widgets inside a standalone WordPress plugin: official Widgets API, one class per widget, Controls, templates, per-widget CSS/JS loaded only when the widget is on the page, independence from the host theme (e.g. Astra). Use when creating, extending, or reviewing Elementor widgets such as galleries, mega menus, spotlights, archives. Do not use for standalone non-Elementor Gutenberg blocks or host theme templates.
---

# WordPress Elementor Widgets

Apply only to the plugin/module the user named. Never edit WordPress core, the theme, Elementor/Elementor Pro, WooCommerce, or other third-party plugins to solve a plugin problem.

## Plugin architecture & Elementor Compatibility

- Standalone and modular. Unique prefix for functions (`prefix_`), classes (`Prefix_*`), constants (`PREFIX_*`), text domain, Elementor category, widget names (e.g. `prefix-gallery`, never bare `gallery` / `mega-menu`).
- **Free-First Compatibility:** Never assume Elementor Pro (`ElementorPro\Plugin`, Pro Forms, Theme Builder, Pro Dynamic Tags) is installed. Build standalone widgets using Elementor Free core APIs (`\Elementor\Widget_Base`, `\Elementor\Controls_Manager`).
- **Safe Bootstrap Guards:** Guard plugin bootstrap with `did_action( 'elementor/loaded' )` and `class_exists( '\Elementor\Widget_Base' )` (plus `function_exists( 'WC' )` if optional WooCommerce features exist) so deactivating Elementor never causes a fatal PHP error.
- **Modern API Only:** Register widgets on `elementor/widgets/register` via `$widgets_manager->register( new Prefix_Widget() )` and define controls in `protected function register_controls()` (never use deprecated `register_widget_type()` or `_register_controls()`). Register categories on `elementor/elements/categories_registered`.
- Typical layout: main file, `includes/` (loader, assets, elementor registration, helpers), `widgets/<name>/class-<name>-widget.php`, `templates/<name>/`, `src/` (CSS source), `assets/css|js`, `languages/`.
- Check existing structure and helpers before creating files or code. Move repeated code into shared helpers/components.
- No global function/class without prefix. Main file guards with `ABSPATH`.

## One widget = one class

- Own class, own template, own CSS, own JS.
- Declare assets via `get_style_depends()` / `get_script_depends()`; register (do not enqueue) handles centrally, so assets load only when the widget renders (including in the editor preview).
- Avoid duplicate dependencies; external libraries only on real need (and, if the user chose one, vendor only its dist files).
- Split `register_controls()` into small `register_*_controls()` / `register_*_style_controls()` methods (one per section). Put `render()` last.
- Share repeated control groups through helper methods (flex layout, box spacing, state tabs) rather than copy-paste.

## Controls

- Everything configurable from Controls: content, layout, spacing, aspect ratio, typography, colors, hover, animation (on/off, speed, direction), breakpoint, overlay, links, responsive variants.
- **Dynamic Content:** Enable Elementor Dynamic Tags on text, URL, and media controls with `'dynamic' => array( 'active' => true )`, and validate/fallback safely when a dynamic tag resolves to an empty string or null.
- Use `add_responsive_control` for anything that changes per device; `selectors` with CSS variables or properties; `condition` to hide irrelevant controls.
- Validate every Control value used in PHP (see `wp-plugin-security`): whitelist choices, clamp numbers, never put a free string into `class`/`style`.
- Animation switch off must still give a fully working, static widget. Honor `prefers-reduced-motion`.

## Rendering

- `render()` reads settings, builds a small data array, includes a template. Escape all output in the template.
- **Graceful Empty-State & Error Handling:** If required settings, queried posts, or optional dependencies (e.g. WooCommerce) are missing: render a clear placeholder message when `\Elementor\Plugin::$instance->editor->is_edit_mode()` is true; on the public frontend, return early (`return;`) cleanly without PHP warnings or empty wrapper markup.
- Images via `wp_get_attachment_image()` (srcset, alt).
- Editor preview should resemble frontend: re-init JS on `frontend/element_ready/<widget>.default`.
- Multiple instances on one page must not interfere: scope JS/CSS to the widget root, no global state.
- Do not depend on host-theme markup or classes. No global Tailwind preflight (see `tailwind-v4-plugin-build`).

## Data sources

- Prefer native WP data: CPT + post meta, WooCommerce products via `wc_get_products`, menus via walker + item meta. Only `publish` status for public queries; IDs through `absint` plus existence check.
- No custom DB tables or public REST/AJAX unless a task defines them.

## Review checklist

- [ ] Class/handle/prefix naming consistent
- [ ] Assets absent on pages without the widget
- [ ] Controls cover the requirement list; responsive where needed
- [ ] Output escaped, inputs validated
- [ ] Two instances on one page work
- [ ] Animation off + reduced motion work
- [ ] Editor preview and frontend match
- [ ] No edits outside the plugin

## References

- [controls-patterns.md](./references/controls-patterns.md) - When to read: consult for complete Elementor control type examples, responsive settings, and condition trees.
