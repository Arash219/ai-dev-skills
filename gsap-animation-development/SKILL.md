---
name: gsap-animation-development
description: Professional web animation architecture using GSAP v3 and ScrollTrigger for WordPress, Elementor, and Tailwind CSS v4 projects. Covers tweens, timelines, ScrollTrigger (pin, scrub, batch, horizontal scroll), gsap.context() and gsap.matchMedia() lifecycle cleanup, conditional WordPress/Elementor asset loading, RTL motion, reduced-motion accessibility, GPU optimization, and debugging. Use when tasks involve GSAP, ScrollTrigger, advanced JavaScript animations, scroll-based animation, complex timeline interactions, or professional website motion design. Do not use for simple CSS transitions or basic hover effects.
---

# GSAP Animation Development

Actionable engineering standards for building, integrating, optimizing, and troubleshooting GSAP v3 animations across WordPress, Elementor, and Tailwind CSS v4 projects.

## Official Documentation & References

- **Primary GSAP v3 Reference:** https://gsap.com/docs/v3/
- **ScrollTrigger Reference:** https://gsap.com/docs/v3/Plugins/ScrollTrigger/
- **Implementation Cookbook:** [wp-elementor-gsap-patterns.md](./references/wp-elementor-gsap-patterns.md) — *When to read:* consult when authoring WordPress asset registration PHP, Elementor frontend/editor JS lifecycle hooks, RTL-aware horizontal scroll sections, `ScrollTrigger.batch()` grids, or `gsap.quickTo()` pointer interactions.

> **Verification Boundary:** Core GSAP v3 APIs (`gsap.to`, `gsap.context`, `gsap.matchMedia`, `gsap.quickTo`, `ScrollTrigger`) reflect official GSAP v3 documentation. WordPress script handles (`gsap`, `gsap-scrolltrigger`) and Elementor hook conventions reflect project/ecosystem integration patterns—WordPress Core does **not** bundle GSAP; always verify whether a host theme or sibling plugin already registers GSAP before registering handles.

---

## A. GSAP v3 Fundamentals & Modern API Rules

- **Modern v3 API Only:** Use `gsap.to()`, `gsap.from()`, `gsap.fromTo()`, and `gsap.set()` with `duration` inside the vars object (`gsap.to(el, { x: 100, duration: 0.6, ease: 'power3.out' })`).
- **Forbidden Legacy GSAP v2 Syntax:** Never write `TweenMax`, `TweenLite`, `TimelineMax`, `TimelineLite`, positional duration arguments (`TweenMax.to(el, 0.6, ...)`), or legacy class eases (`Power2.easeOut`). Use string eases (`'power2.out'`, `'power3.inOut'`, `'none'`).
- **Timelines & Sequencing:** Group multi-step choreography in `gsap.timeline({ defaults: { duration: 0.6, ease: 'power3.out' } })`. Use relative position parameters (`'<'`, `'+=0.2'`, `'-=0.15'`) instead of brittle hardcoded `delay` numbers.
- **Staggers:** Use numeric `stagger: 0.08` for linear cascades or the object form (`stagger: { each: 0.06, from: 'center', grid: 'auto', axis: 'x' }`) for 2D card/product grids.
- **Scoping & Cleanup (`gsap.context`):** Always wrap component/widget setup in `gsap.context(() => { ... }, rootEl)`. Passing `rootEl` scopes all selector strings (`'.card'`) strictly to that instance—never mutating other widget instances on the same page. Store the context reference and call `ctx.revert()` on teardown or re-render.

---

## B. ScrollTrigger Architecture

- **Safe Registration:** Guard and register explicitly before creating triggers:
  ```javascript
  if (typeof window.gsap === 'undefined' || typeof window.ScrollTrigger === 'undefined') {
      return;
  }
  gsap.registerPlugin(ScrollTrigger);
  ```
- **Core Configuration:** Specify explicit `trigger`, `start` (`'top 80%'`), `end` (`'bottom top'` or function-based `() => '+=' + track.scrollWidth`), `toggleActions` (`'play none none none'` for one-way reveals), `scrub` (`true` for 1:1 lock or numeric smoothing e.g. `0.8`), and `pin` (`true` or element selector).
- **Dynamic Layout & Refresh Lifecycle:**
  - Pair function-based dynamic values (`x: () => ...`, `end: () => ...`) with `invalidateOnRefresh: true` so resize/orientation changes recalculate pixel distances accurately.
  - Call `ScrollTrigger.refresh()` after web fonts settle (`document.fonts?.ready`), accordion/tab height changes, or AJAX pagination injects DOM nodes.
- **Responsive & Conditional Breakpoints (`gsap.matchMedia`):** Replace deprecated `ScrollTrigger.matchMedia()` with `gsap.matchMedia()`. Define viewport and motion conditions in one map; `matchMedia` uses `gsap.context()` internally and automatically reverts triggers when a query stops matching.
- **Horizontal Scrolling Sections:** Pin the outer container (`pin: true`, `scrub: 1`, `anticipatePin: 1`) and translate the horizontal track with `ease: 'none'` and `invalidateOnRefresh: true`. In RTL pages (`dir="rtl"`), invert the horizontal travel sign so items advance naturally with RTL flow (When to read: see [wp-elementor-gsap-patterns.md](./references/wp-elementor-gsap-patterns.md) for RTL horizontal scroll and ScrollTrigger implementation patterns).

---

## C. Advanced Animation Patterns

- **Text Reveals (Persian / RTL Safe):** Animate masked line or word wrappers (`overflow: hidden` parent + `yPercent: 100 -> 0` or `clipPath`). **Critical:** Never split Persian/Arabic script into per-character `<span>` elements—doing so breaks cursive glyph joining and ligatures. Split by lines or complete words only.
- **Image Reveals:** Animate container `clipPath: 'inset(0% 0% 100% 0%)' -> 'inset(0% 0% 0% 0%)'` paired with a subtle inner image counter-scale (`scale: 1.12 -> 1`) using `autoAlpha` and `overflow: hidden`.
- **Parallax Effects:** Scrub `yPercent` (e.g. `fromTo` `-10` to `10`) inside an `overflow: hidden` frame (`scale: 1.2` on the media node so edges never expose empty background).
- **SVG Animations:** Animate `strokeDashoffset` / `strokeDasharray` for line draws; use `svgOrigin` or `transformOrigin: '50% 50%'` for reliable cross-browser SVG rotation/scaling.
- **Interactive Hover & Pointer Tracking:**
  - For mouse-follow, magnetic buttons, or tilt effects, create cached setters once via `gsap.quickTo(el, 'x', { duration: 0.35, ease: 'power3.out' })` rather than spawning a new `gsap.to()` on every `mousemove`.
  - For multi-element hover cards, build one paused timeline (`paused: true`) and call `tl.play()` / `tl.reverse()` on `pointerenter` / `pointerleave`.
- **Page Transitions & Storytelling:** Keep pinned multi-phase timelines bounded to reasonable scroll distances, avoid blocking native scrolling before assets load, and always revert contexts cleanly if PJAX/AJAX navigation swaps DOM containers.

---

## D. WordPress & Elementor Integration

*(Follow `wp-elementor-widgets` for PHP widget structure and `frontend-assets-performance` for general asset hygiene.)*

- **Central Registration & Single Instance:** Self-host GSAP dist files (`gsap.min.js`, `ScrollTrigger.min.js`) inside the plugin/theme (no unapproved third-party CDNs in production). Register once via `wp_register_script()` using canonical handles (`gsap`, `gsap-scrolltrigger`) guarded by `if ( ! wp_script_is( 'gsap', 'registered' ) )` so multiple plugins share one GSAP runtime instead of loading duplicate versions.
- **Conditional Enqueueing & WordPress 6.3+ Deferral:** Never enqueue GSAP site-wide unless the feature renders globally (e.g. site header). Use `'in_footer' => true` and `'strategy' => 'defer'`. In Elementor widgets, declare `'gsap'`, `'gsap-scrolltrigger'`, and the widget script handle inside `get_script_depends()`.
- **Animation Toggle Control:** Provide an Elementor switcher control (e.g. `enable_animation`) and output a data attribute (`data-gsap-enabled="yes"`) on the root wrapper so disabling animation keeps the widget static and functional.
- **Elementor Frontend & Editor Preview Lifecycle:**
  - Wait for `elementor/frontend/init` and register `elementorFrontend.hooks.addAction( 'frontend/element_ready/<widget-name>.default', initWidget )`.
  - Scope to `$scope[0]` (native DOM node—avoid relying on global `$` in WordPress `noConflict` mode).
  - Before initializing, check `if ( scopeEl._gsapCtx ) { scopeEl._gsapCtx.revert(); }` so live control edits in Elementor Editor never stack duplicate timelines or orphan pinned spacers.
  - Guard standalone non-Elementor templates with `DOMContentLoaded` when `elementorFrontend` is absent.

---

## E. Tailwind CSS (v4) Integration

*(Follow `tailwind-v4-plugin-build` for no-Preflight compilation rules.)*

- **Zero CSS Transition Interference (Critical):** Never apply Tailwind `transition-*` utilities (`transition-all`, `transition-transform`, `transition-opacity`, `duration-*`) to any element whose transforms or opacity are animated by GSAP. CSS transitions intercept every rAF tick from GSAP and cause severe jitter and lag.
- **Tailwind v4 Individual Transform Properties:** Tailwind v4 generates native CSS `translate`, `rotate`, and `scale` properties, whereas GSAP animates `transform`. Never mix Tailwind `translate-*` / `scale-*` hover utilities with GSAP `x`/`y`/`scale` on the same node—either separate layout transforms onto a parent wrapper and GSAP motion onto the child, or let GSAP exclusively own the animated element's transforms.
- **Separation of Concerns:** Keep colors, spacing, typography, and grid/flex layout in Tailwind classes; keep motion states (`gsap.set`, `gsap.fromTo`) in JS. When reverting (`ctx.revert()`), GSAP cleanly restores inline styles.

---

## F. Performance Optimization

- **GPU-Composited Properties Only:** Animate `x`, `y`, `xPercent`, `yPercent`, `scale`, `rotation`, and `autoAlpha` (`opacity` + `visibility`). Never animate layout-triggering properties (`top`, `left`, `width`, `height`, `margin`, `padding`) or expensive full-screen `filter: blur()`.
- **Batch Repeating Elements:** Use `ScrollTrigger.batch('.card', { interval: 0.1, batchMax: 4, onEnter: (batch) => gsap.to(batch, ...) })` for WooCommerce grids, post archives, and galleries instead of creating 20+ individual ScrollTriggers. Note: `ScrollTrigger.batch()` does not accept `scrub`, `pin`, `toggleActions`, `snap`, or `invalidateOnRefresh` directly in its config object—trigger tweens inside `onEnter`/`onLeave` callbacks.
- **Selective `will-change`:** Apply `will-change: transform, opacity` only to actively scrubbed or heavy pinned layers (or toggle it during `onStart` / `onComplete`); never apply global `* { will-change: transform; }`.
- **Memory & Listener Hygiene:** Store contexts on the root element (`scopeEl._gsapCtx`), never spawn tweens inside raw `window.addEventListener('scroll')` or `resize` handlers, and simplify or disable heavy pin/parallax effects on mobile viewports via `gsap.matchMedia()`.

---

## G. Accessibility (a11y)

- **Mandatory `prefers-reduced-motion` Support:** Always evaluate `(prefers-reduced-motion: reduce)` inside `gsap.matchMedia()`. When reduced motion is active, bypass parallax, pinning, and large translations; set final visible states cleanly (`gsap.set(targets, { autoAlpha: 1, clearProps: 'transform' })`) or use a gentle, short opacity fade.
- **No Permanent Content Traps:** Never hide critical content with static CSS `opacity: 0; visibility: hidden;` alone. Use `gsap.from()` / `gsap.fromTo()` inside JS (or gate initial hidden CSS under a `html.gsap-ready` class added only when GSAP initializes) so content remains 100% visible if JS fails, GSAP is blocked, or widget animation is turned off.
- **Keyboard & Focus Integrity:** Never trap focus inside pinned sections, preserve logical DOM/tab order regardless of visual GSAP translation, and ensure `Tab` / `Enter` / `Escape` interactions remain unimpeded (coordinate RTL focus/arrow rules with `rtl-persian-accessibility`).

---

## H. Debugging & Testing

- **Local Markers Only:** Enable `markers: true` (or conditional `markers: Boolean(window.MY_PLUGIN_DEBUG)`) solely during local testing; never ship `markers: true` to production.
- **Missing Target Prevention:** Collect elements with `const items = gsap.utils.toArray('.item', scopeEl);` and return early if `!items.length` to avoid `GSAP target not found` warnings on conditionally rendered templates.
- **Duplicate Initialization Detection:** Log or inspect `ScrollTrigger.getAll().length` before and after Elementor Editor widget edits—the active trigger count for a single widget must remain constant across re-renders (`ctx.revert()` confirmed).
- **Verification Matrix:** Test across desktop/tablet/mobile breakpoints (verifying `gsap.matchMedia()` cleanup), RTL and LTR layouts, keyboard-only navigation, `prefers-reduced-motion: reduce` emulation in DevTools, and verify zero GSAP assets load on WordPress pages without animated widgets.

---

## Recommended vs. Discouraged Patterns

| Area | Recommended (Do) | Discouraged (Avoid) |
|---|---|---|
| **GSAP Version** | `gsap.to(el, { x: 40, duration: 0.5, ease: 'power3.out' })` | `TweenMax.to(el, 0.5, { x: 40, ease: Power3.easeOut })` |
| **Scoping** | `gsap.context(() => { ... }, scopeEl)` + `ctx.revert()` | Unscoped global `gsap.to('.card', ...)` leaking across instances |
| **Responsive & a11y** | `gsap.matchMedia()` for breakpoints + `prefers-reduced-motion` | Manual `window.innerWidth` checks + deprecated `ScrollTrigger.matchMedia()` |
| **Pointer Tracking** | `gsap.quickTo(el, 'x', { duration: 0.3 })` | Calling `gsap.to(el, { x: e.clientX })` inside `mousemove` |
| **Card Grids** | `ScrollTrigger.batch('.card', { onEnter: ... })` | Looping 30 cards to create 30 independent ScrollTriggers |
| **Tailwind v4** | Separate GSAP motion from CSS `transition-*` and `translate-*` | Combining `transition-all` and GSAP `x`/`y`/`scale` on one node |
| **Persian Text** | Line or whole-word masked reveals | Per-character splitting (`<span>` per letter) breaking Arabic/Persian ligatures |
| **WordPress Loading** | Canonical `wp_register_script('gsap', ...)` + `get_script_depends()` | Unconditional global enqueue or bundled duplicate GSAP per widget |

---

## Review Checklist

- [ ] Strictly GSAP v3 syntax used (no `TweenMax`/`TimelineMax`/v2 eases)
- [ ] All animations scoped to root element via `gsap.context()` and reverted on Elementor re-render
- [ ] `gsap.matchMedia()` handles responsive breakpoints and `(prefers-reduced-motion: reduce)`
- [ ] WordPress registers canonical handles conditionally with `defer` and no duplicate GSAP copies
- [ ] Elementor `frontend/element_ready/<widget>.default` hook attaches cleanly in Editor and Frontend
- [ ] Animated nodes have no conflicting Tailwind `transition-*` or CSS transform utilities
- [ ] Only GPU properties (`x`, `y`, `scale`, `rotation`, `autoAlpha`) animated; `ScrollTrigger.batch()` used for repeating grids
- [ ] Content remains visible if JS fails or widget animation toggle is disabled
- [ ] RTL horizontal direction and Persian cursive script integrity verified; `markers: true` removed before release
