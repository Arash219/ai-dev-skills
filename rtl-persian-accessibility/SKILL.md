---
name: rtl-persian-accessibility
description: Standards for Persian and RTL (Right-to-Left) web development, typography, CSS logical properties, bidirectional interaction, keyboard navigation, screen reader accessibility (a11y), and motion accessibility. Use when building or reviewing UI components, menus, sliders, carousels, text processing, or accessibility features in RTL languages.
---

# RTL, Persian UI & Accessibility Standards

Standards for designing, writing, or auditing RTL layouts, Persian typography, interactive widgets, and accessibility features.

## References

- [text-processing-helpers.md](./references/text-processing-helpers.md) - When to read: consult for PHP and JavaScript implementation helpers for word-safe UTF-8 Persian truncation, zero-width non-joiner (ZWNJ), and digit conversion.

---

## 1. CSS Logical Properties (RTL-First)

Never use physical directional properties (`left`, `right`) when logical properties apply.

| Physical (Avoid) | Logical (Use) | Tailwind v4 Logical Class |
|---|---|---|
| `margin-left` / `margin-right` | `margin-inline-start` / `margin-inline-end` | `ms-*` / `me-*` |
| `padding-left` / `padding-right` | `padding-inline-start` / `padding-inline-end` | `ps-*` / `pe-*` |
| `left` / `right` (positioning) | `inset-inline-start` / `inset-inline-end` | `start-*` / `end-*` |
| `border-left` / `border-right` | `border-inline-start` / `border-inline-end` | `border-s-*` / `border-e-*` |
| `border-top-left-radius` | `border-start-start-radius` | `rounded-ss-*` |
| `border-bottom-right-radius` | `border-end-end-radius` | `rounded-ee-*` |
| `text-align: left` / `right` | `text-align: start` / `end` | `text-start` / `text-end` |

- For vertical layout flow, prefer `margin-block-start` / `margin-block-end` (`mt-*` / `mb-*` in logical orientation).
- Use `inline-size` and `block-size` instead of fixed `width` / `height` where content orientation may change.

---

## 2. Persian Typography, Digits & Character Normalization

- **Line Height & Web Fonts:** Persian/Arabic scripts require greater vertical line height than Latin scripts. Use `1.6` to `1.8` (`leading-relaxed` / `leading-loose`) to prevent diacritic and ascender/descender clipping. Self-host Persian `WOFF2` fonts (e.g. Vazirmatn, IRANSans, Dana) with `font-display: swap`, and never apply `font-style: italic` to Persian script.
- **Arabic-to-Persian Character Normalization:** Normalize Arabic Kaf (`ك` `\u0643`) and Yeh (`ي` `\u064A`, `ى` `\u0649`) to Persian Kaf (`ک` `\u06A9`) and Yeh (`ی` `\u06CC`) before search queries, sorting, or string comparisons (see `references/text-processing-helpers.md`).
- **Input Numeral Normalization:** Convert Persian (`۰–۹`) and Arabic (`٠–٩`) digits entered in forms (phone, national ID `کد ملی`, postal code, OTP, WooCommerce cart quantities) into ASCII (`0–9`) prior to backend validation.
- **Word-Safe Truncation:** Never truncate Persian/UTF-8 strings by fixed byte length or naive character slicing. Use the multi-byte word-boundary helper in `references/text-processing-helpers.md`.
- **Text Affixes:** Avoid inserting user-customizable text via CSS `::before` / `::after` `content: "..."` because screen readers handle generated CSS text unpredictably and escaping is difficult. Render user affixes as real HTML elements (`<span>`).

---

## 3. Mixed RTL/LTR Content & Bidirectional (BiDi) Isolation

Never blindly apply RTL flow to tokens that are inherently LTR. URLs, email addresses, file paths, code identifiers, phone numbers (`+98 912...`), order/tracking IDs (`#WC-1042`), SKUs, coupon codes, IBAN (`IR...`), negative numbers, and version strings must be isolated with `<bdi>` or `dir="ltr"` plus `unicode-bidi: isolate` while keeping logical alignment (`text-start` / `text-end`).

```html
<!-- Persian WooCommerce checkout & order row -->
<label for="billing_phone"><?php esc_html_e( 'شماره موبایل', 'text-domain' ); ?></label>
<input id="billing_phone" type="tel" dir="ltr" class="text-start" inputmode="numeric" autocomplete="tel" />

<tr>
    <td><?php esc_html_e( 'سفارش', 'text-domain' ); ?> <bdi dir="ltr">#WC-1042</bdi></td>
    <td class="text-end" style="font-variant-numeric: tabular-nums;"><bdi>۱,۲۵۰,۰۰۰</bdi> تومان</td>
</tr>
```

---

## 4. Carousel & Slider RTL Inversion

In RTL contexts, spatial "Next" and "Previous" have reversed visual directions:
- **Visual "Next" in RTL points LEFT** (the document flow moves right-to-left).
- **Visual "Previous" in RTL points RIGHT**.
- In JavaScript slider libraries (e.g. Owl Carousel, Swiper):
  - When RTL is active (`is_rtl()` or `dir="rtl"`), ensure the carousel's native RTL mode is enabled (`rtl: true`).
  - If custom navigation buttons are wired to the carousel, invert the trigger actions so that clicking the "forward" arrow (pointing left in RTL) advances the slide in the logical reading order.

---

## 5. Screen Reader Accessibility, Contrast & Forms (a11y)

- **Descriptive Labels:** Every interactive element with only an icon or ambiguous text must carry an `aria-label` or visually hidden text (`sr-only`):
  ```html
  <button type="button" aria-label="<?php esc_attr_e( 'بستن منو', 'text-domain' ); ?>">
      <svg aria-hidden="true" focusable="false">...</svg>
  </button>
  ```
- **Color Contrast (WCAG 2.1 AA):** Maintain minimum `4.5:1` contrast for normal text and `3:1` for large text, UI icons, and `:focus-visible` outlines.
- **Form Validation & Data Tables:** Associate error messages with inputs using `aria-invalid="true"` and `aria-describedby="field-error-id"`. In data tables, use `<th scope="col|row">`, `text-start` for labels, and `font-variant-numeric: tabular-nums` for aligned prices/counts.
- **Redundant Link Prevention:** When an image card has an image link and an adjacent title link going to the exact same destination:
  - Give the image link `tabindex="-1"` and `aria-hidden="true"` with an empty `alt=""`.
  - Let the title text link serve as the single, accessible keyboard and screen-reader target. Two consecutive identical links create noise for screen readers.
- **State Indicators:**
  - Collapsible panels, accordions, and mega-menus must use `aria-expanded="true|false"` and `aria-controls="panel-id"`.
  - Update `aria-expanded` in JS concurrently with class toggles.

---

## 6. Keyboard Navigation & Focus

- **Interactive Elements:** Use native `<button>` and `<a>` elements for clickable items. Never attach click handlers to `<div>` or `<span>` without `role="button"`, `tabindex="0"`, and keydown listeners for `Enter` and `Space`.
- **RTL Arrow Keys:** In horizontal RTL tabs, menus, and carousels, `ArrowLeft` moves forward ("Next") and `ArrowRight` moves backward ("Previous").
- **Escape Key Handling:** Modals, lightbox overlays, and dropdown menus must listen for `Escape` (`e.key === 'Escape'`) and close the active panel, returning focus to the triggering element.
- **Focus Rings:** Never remove focus outlines (`outline: none`) without providing an explicit `:focus-visible` ring with sufficient color contrast.

---

## 7. Motion Accessibility (`prefers-reduced-motion`)

- Always respect the user's OS-level motion preference:
  ```css
  @media (prefers-reduced-motion: reduce) {
      *, *::before, *::after {
          animation-duration: 0.01ms !important;
          animation-iteration-count: 1 !important;
          transition-duration: 0.01ms !important;
          scroll-behavior: auto !important;
      }
  }
  ```
- In JS-driven widgets (carousels, ticker animations):
  - Check `window.matchMedia('(prefers-reduced-motion: reduce)').matches`.
  - Disable autoplay and instant transitions when reduced motion is requested.
  - Provide an explicit editor switch/control to allow disabling animations entirely.

---

## Review Checklist

- [ ] All spacing and positioning uses CSS logical properties (`ms-*`, `me-*`, `start-*`, `end-*`)
- [ ] Line height accommodates Persian script (1.6 - 1.8) and WOFF2 fonts load with `font-display: swap`
- [ ] Arabic Kaf/Yeh and Persian/Arabic form numerals are normalized before comparison/validation
- [ ] Mixed LTR tokens (URLs, emails, phone numbers, SKUs, order IDs) are isolated with `<bdi>` or `dir="ltr"`
- [ ] Text truncation breaks on word boundaries without breaking UTF-8 characters
- [ ] Carousel / slider navigation and `ArrowLeft`/`ArrowRight` behave correctly in RTL
- [ ] Contrast meets WCAG 2.1 AA (`4.5:1` text, `3:1` UI/focus); errors link via `aria-describedby`
- [ ] Icon-only buttons have descriptive `aria-label` and `prefers-reduced-motion` works in CSS and JS