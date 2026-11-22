---
name: frontend-assets-performance
description: Frontend performance rules for WordPress/Elementor plugin assets and interactions: conditional CSS/JS loading, no duplicate dependencies, GPU-friendly animation, IntersectionObserver instead of scroll handlers, minimal DOM manipulation, reduced-motion. Use when writing or reviewing widget JS/CSS, scroll or hover animation, carousels, menus, or auditing asset weight. Do not use for server load or stress testing; activate load-performance-testing instead.
---

# Frontend Assets & Performance

## Loading

- **Site-Wide vs. Page-Specific Loading:** CSS/JS load only on pages that render the feature (`get_style_depends()` / `get_script_depends()` for Elementor widgets; route/template checks, `has_shortcode()`, or `has_block()` for CPTs and shortcodes). Enqueue site-wide only for truly global components (e.g., global header/mega-menu).
- **Frontend vs. Admin vs. Editor Assets:** Separate enqueue hooks cleanly—`wp_enqueue_scripts` for public pages, `admin_enqueue_scripts` (guarded by `$hook_suffix`) for WP Admin screens, and `elementor/frontend/after_register_scripts` + `elementor/editor/after_enqueue_styles` for Elementor. Never leak admin assets onto the public frontend or vice versa.
- **Development vs. Production Assets & Cache Busting:** Keep unminified sources in `src/` and ship minified production bundles in `assets/` (or `dist/`). Register handles centrally, enqueue conditionally, and version handles with the plugin version constant (`PREFIX_VERSION`) for cache busting; support `SCRIPT_DEBUG` only when unminified dev assets are shipped.
- **Critical vs. Non-Critical Resources, Images & Fonts:**
  - Above-the-fold LCP images: never set `loading="lazy"`; set `fetchpriority="high"` and explicit `width`/`height` or `aspect-ratio`.
  - Below-the-fold images: use `loading="lazy"`, `decoding="async"`, `srcset`/`sizes`, and intrinsic dimensions to prevent CLS.
  - Non-critical scripts: load in footer (`in_footer => true`) with WordPress 6.3+ `'strategy' => 'defer'`.
  - Web fonts: self-host `WOFF2` with `font-display: swap`, subset glyphs, preload only critical primary fonts, and avoid render-blocking CSS `@import` for fonts.
- **Dependencies:** No external library unless a real need exists. No duplicate dependencies (reuse WordPress/Elementor built-ins). Self-host vendored libs (dist files only); never load assets from third-party or design-reference domains.

## Runtime

- Scope all CSS selectors to the component root (e.g. `.prefix-widget-name`) to prevent global CSS collisions with host themes or plugins.
- Animate `transform` and `opacity` only; avoid layout-triggering properties (width/height/top/left/margin) in animation.
- No heavy work in `scroll`/`resize` handlers every frame. Prefer `IntersectionObserver`, CSS scroll snap, CSS transitions, or rAF-throttled handlers with passive listeners.
- Avoid layout thrash: batch DOM reads before writes.
- Avoid unnecessary DOM creation/mutation; toggle classes/data-attributes instead.
- Scope listeners to the widget root; delegate events and support multiple instances per page without global state.
- Honor `prefers-reduced-motion` (reduce or disable) and provide an animation on/off Control.

## Measuring

- Compare bytes of built CSS/JS per widget; check network tab on a page without the widget (should be zero plugin assets).
- Lighthouse / Playwright for Core Web Vitals when asked (see `load-performance-testing`).
- A heavy or slow query on a public page deserves its own check (Query Monitor).

## Review checklist

- [ ] Asset absent when feature absent
- [ ] Only transform/opacity animated
- [ ] No per-frame scroll work
- [ ] Reduced-motion path exists
- [ ] No new library without justification

## References

- [modern-js-ajax-patterns.md](./references/modern-js-ajax-patterns.md) - When to read: consult for modern vanilla JS AJAX, fetch, and event delegation patterns.
