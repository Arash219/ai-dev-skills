# Sanitize / escape table

| Type | Sanitize on input | Escape on output |
|---|---|---|
| Single-line text | `sanitize_text_field` | `esc_html` / `esc_attr` |
| Multi-line text | `sanitize_textarea_field` | `esc_html`, or `wp_kses_post` when limited HTML is needed |
| URL | `esc_url_raw` | `esc_url` |
| Email | `sanitize_email` | `esc_html`; `mailto:` built from the cleaned value |
| Image/attachment ID | `absint` (+ `wp_attachment_is_image`) | print via `wp_get_attachment_image` |
| Number (columns, speed, gap) | `absint` / `floatval` with min/max clamp | `esc_attr` |
| Color | `sanitize_hex_color` or Elementor color sanitization | `esc_attr` |
| Choice from list | strict compare against a whitelist | `esc_attr` |
| Post / term / page ID | `absint` + existence + expected type/status | n/a |
| Rich bio / HTML | `wp_kses_post` | already filtered; print with `wp_kses_post` |
| WooCommerce price HTML | output of `get_price_html()` | `wp_kses_post` |
| Custom value types (year, etc.) | dedicated `prefix_sanitize_*` helper | `esc_html` |

## Nonce patterns

- Meta box: `wp_nonce_field( 'prefix_action', 'prefix_action_nonce' )` / `wp_verify_nonce( sanitize_text_field( wp_unslash( $_POST[...] ) ), 'prefix_action' )`.
- AJAX: `wp_create_nonce` + `check_ajax_referer`.
- WooCommerce product meta: verify on `woocommerce_process_product_meta`.

## phpcs "NonceVerification" false positives

When the nonce is checked inside a helper (e.g. `$this->verify_nonce()`), phpcs cannot see it and flags every later `$_POST` read. Confirm manually that the helper verifies before use, then either inline-annotate with a reasoned `// phpcs:ignore` or restructure so verification is visible. Do not blanket-disable the sniff.
