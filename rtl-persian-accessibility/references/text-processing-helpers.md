# Persian & RTL Text Processing Helpers (PHP & JS)

## Table of Contents
- [Word-Safe Multi-Byte Truncation (PHP)](#word-safe-multi-byte-truncation-php)
- [Persian Number Formatting & Zero-Width Non-Joiner (ZWNJ)](#persian-number-formatting--zero-width-non-joiner-zwnj)
- [Arabic-to-Persian Character & Input Numeral Normalization (PHP)](#arabic-to-persian-character--input-numeral-normalization-php)
- [Client-Side Clamping (JS / CSS Fallback)](#client-side-clamping-js--css-fallback)

## Word-Safe Multi-Byte Truncation (PHP)

Truncating Persian/Arabic text requires multi-byte awareness (`mb_*`) and word-boundary safety. Never slice at an arbitrary character index or byte position, which can split multi-byte UTF-8 sequences or produce fragmented Persian words.

```php
/**
 * Truncate Persian/RTL text safely at word boundaries.
 *
 * @param string $text       Raw input string (can contain HTML).
 * @param int    $max_length Maximum character length threshold.
 * @param string $suffix     Appended ellipsis or continuation string.
 * @return string Cleaned, truncated string.
 */
function prefix_safe_truncate( $text, $max_length = 150, $suffix = '…' ) {
    $text = wp_strip_all_tags( $text );
    $text = trim( preg_replace( '/\s+/', ' ', $text ) );

    if ( mb_strlen( $text, 'UTF-8' ) <= $max_length ) {
        return $text;
    }

    $sub = mb_substr( $text, 0, $max_length, 'UTF-8' );
    $last_space = mb_strrpos( $sub, ' ', 0, 'UTF-8' );

    if ( false !== $last_space && $last_space > 0 ) {
        $sub = mb_substr( $sub, 0, $last_space, 'UTF-8' );
    }

    return rtrim( $sub ) . $suffix;
}
```

## Persian Number Formatting & Zero-Width Non-Joiner (ZWNJ)

- **Half-Space / ZWNJ (`\u200C`):** Essential for Persian plural affixes (`می‌شود`, `خانه‌ها`). Never strip `\u200C` during sanitization. Use `wp_kses_post` or regex that permits `[\x{200C}]` in Unicode mode (`/u`).
- **Persian Digits Conversion:**
  ```php
  function prefix_to_persian_numbers( $string ) {
      $en = array( '0', '1', '2', '3', '4', '5', '6', '7', '8', '9' );
      $fa = array( '۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹' );
      return str_replace( $en, $fa, (string) $string );
  }
  ```

## Arabic-to-Persian Character & Input Numeral Normalization (PHP)

Always normalize Arabic Kaf/Yeh variants to standard Persian characters (`ک`/`ی`) and convert Persian/Arabic digits to ASCII (`0-9`) before search queries, phone/national ID validation, or WooCommerce checkout checks:

```php
function prefix_normalize_persian_input( $string ) {
    $map = array(
        'ك' => 'ک',
        'ي' => 'ی',
        'ى' => 'ی',
        '۰' => '0', '۱' => '1', '۲' => '2', '۳' => '3', '۴' => '4',
        '۵' => '5', '۶' => '6', '۷' => '7', '۸' => '8', '۹' => '9',
        '٠' => '0', '١' => '1', '٢' => '2', '٣' => '3', '٤' => '4',
        '٥' => '5', '٦' => '6', '٧' => '7', '٨' => '8', '٩' => '9',
    );
    return strtr( (string) $string, $map );
}
```

## Client-Side Clamping (JS / CSS Fallback)

To avoid server-side truncation breaking layout when JavaScript is disabled, render the full text with a CSS line-clamp class, and toggle client-side:

```css
.prefix-clamped-text {
    display: -webkit-box;
    -webkit-line-clamp: 3;
    -webkit-box-orient: vertical;
    overflow: hidden;
}
.prefix-clamped-text[data-expanded="true"] {
    display: block;
    overflow: visible;
}
```