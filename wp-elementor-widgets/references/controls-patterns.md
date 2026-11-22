# Controls patterns (reference)

## Method layout that scales (4000+ line widgets exist)

```php
protected function register_controls() {
    $this->register_content_controls();
    $this->register_layout_controls();
    $this->register_motion_controls();
    $this->register_container_style_controls();
    $this->register_card_style_controls();
}
```

Each method opens/closes exactly one section (`start_controls_section` / `end_controls_section`). When a file passes ~1000 lines, find sections with a search for `start_controls_section(`, not by reading the whole file.

## Helpers worth extracting

- `add_flex_layout_controls( $prefix, $selector, $defaults )`
- `add_box_spacing_controls( $prefix, $selector )`
- `register_*_state_tabs( $which )` for normal/hover/focus tabs
- `is_on( $settings, $key )` for switcher values (`'yes'` check)
- `get_current_url()` for pagination/filter links

## Switchers and conditions

- Switcher value is `'yes'` or `''`. Always compare, never truthy-test arbitrary strings.
- Use `condition` / `conditions` so animation sub-controls appear only when animation is enabled.

## Asset registration

Register handles once (central assets class) with the plugin version as the `ver` argument so a version bump busts caches. Widgets list handles in `get_style_depends()` / `get_script_depends()`.

## Query-driven widgets

- Resolve `source` and `scope` from settings in one method, build constraints in another, then query. Keep the query helper shared with the non-Elementor archive templates so both render identically.
- Filters by GET parameters (e.g. artist, price range, sort): sanitize each (absint, clamp, whitelist). Read-only, so no nonce, but never reflect raw values.
