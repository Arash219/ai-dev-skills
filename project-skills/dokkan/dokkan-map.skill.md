---
name: dokkan-map
description: >-
  نقشه مسیریابی پروژه dokkan-addons: تسک به فایل، فایل‌های بزرگ، دستورات grep آماده،
  مسیرهای ممنوع. فعال کن وقتی می‌خواهی بدانی کجا دنبال چیزی بگردی یا کدام فایل را
  باید ویرایش کنی.
---

# MAP.md

نقشهٔ مسیریابی سریع. اول اینجا را بخوان، بعد فقط فایل مرتبط را باز کن. جزئیات معماری: `ARCHITECTURE.md`.

ریشهٔ افزونه: `wp-content/plugins/dokkan-addons/` (در جدول‌ها پیشوند حذف شده).

## تسک → فایل

| می‌خواهم... | اول این فایل | بعد |
|---|---|---|
| Control یا استایل ویجت گالری | `widgets/gallery/class-gallery-widget.php` | `templates/gallery/gallery.php`، `src/gallery.css`، `assets/js/gallery.js` |
| ویجت مگامنو | `widgets/mega-menu/class-mega-menu-widget.php` | `class-mega-menu-walker.php`، `class-mega-menu-mobile-walker.php`، `templates/mega-menu/*`، `src/mega-menu.css`، `assets/js/mega-menu.js` |
| فیلد آیتم منو (تصویر/آیکون) | `widgets/mega-menu/class-menu-item-fields.php` | `assets/js/menu-item-fields.js` |
| ویجت آثار | `widgets/artworks/class-artworks-widget.php` | `templates/gallery-cpt/artworks-board.php`، `src/gallery-cpt.css` |
| ویجت هنرمندان | `widgets/artists/class-artists-widget.php` | `templates/gallery-cpt/artists-wall.php`، `src/gallery-cpt.css` |
| ویجت ویترین هنرمندان | `widgets/artist-spotlight/class-artist-spotlight-widget.php` | `templates/artist-spotlight/*`، `src/artist-spotlight.css`، `assets/js/artist-spotlight.js` |
| پست‌تایپ هنرمند / URL / آرشیو | `includes/class-gallery-cpt.php` | `templates/gallery-cpt/*` |
| متاباکس هنرمند | `includes/class-gallery-cpt-meta.php` | `assets/js/gallery-cpt-admin.js` |
| تنظیمات گالری (هنرمند منتخب، صفحات) | `includes/class-gallery-settings.php` | — |
| ربط اثر ↔ محصول ووکامرس | `includes/class-artwork-product.php` | `artwork-product-functions.php`، `class-artist-products.php`، `assets/js/product-admin.js` |
| فیلتر/مرز فروشگاه آثار | `includes/class-artwork-shop.php` | `assets/js/gallery-cpt.js` |
| ثبت ویجت‌ها/دسته | `includes/class-elementor.php` | `class-plugin.php`، `class-loader.php` |
| لود شرطی CSS/JS | `includes/class-assets.php` | `get_style_depends` / `get_script_depends` در ویجت |
| تابع کمکی مشترک | `includes/helpers.php` | `gallery-cpt-functions.php` |
| ورژن / فعال‌سازی / flush | `dokkan-addons.php` | — |

## فایل‌های بزرگ — کل فایل را نخوان

| فایل | خط | روش |
|---|---|---|
| `widgets/gallery/class-gallery-widget.php` | ~4600 | Grep روی `function register_`؛ بعد Read با `offset`/`limit` |
| `widgets/mega-menu/class-mega-menu-widget.php` | ~2600 | همان |
| `widgets/artist-spotlight/...-widget.php` | ~1200 | همان |
| `widgets/artworks/...-widget.php` | ~1200 | همان |
| `includes/artwork-product-functions.php` | ~1460 | Grep روی `^function ` |
| `includes/gallery-cpt-functions.php` | ~820 | Grep روی `^function ` |
| `src/*.css` | ~1000 هرکدام | Grep روی کلاس موردنظر |

الگوی ویجت‌ها: `register_controls()` فقط متدهای `register_*_controls()` / `register_*_style_controls()` را صدا می‌زند؛ هر متد یک سکشن است. `render()` انتهای فایل است.

## دستورهای جستجوی آماده (Grep tool)

- تعریف توابع یک فایل: الگو `function \w+\(`
- سکشن‌های Control: الگو `start_controls_section\(` همراه `-A 2`
- کلاس CSS در منبع: الگو `\.dokkan-[\w-]+` روی `src/`
- استفادهٔ یک هوک/تابع: الگو نام تابع، `glob: *.php`
- هرگز جستجو را روی `node_modules/`، `OwlCarousel2-2.3.4/`، `assets/vendor/` یا `wp-content/plugins/<غیر dokkan>` نزن.

## مسیرهای ممنوع برای ویرایش

`wp-admin/`، `wp-includes/`، `wp-content/themes/astra*`، `wp-content/plugins/` به‌جز `dokkan-addons/`. این‌ها را فقط برای خواندن API لازم باز کن، آن هم با Grep نه Read کامل.

## فایل‌های md ریشه

| فایل | کاربرد |
|---|---|
| `AGENTS.md` | قوانین پروژه (همیشه لود می‌شود) |
| `MAP.md` | این فایل: مسیریابی |
| `WORKFLOW.md` | مراحل هر تسک تا تمام‌شدن |
| `TOKENS.md` | صرفه‌جویی در توکن |
| `TASKS.md` | وضعیت تسک‌ها |
| `REQUIREMENTS.md` | نیازمندی‌ها |
| `ARCHITECTURE.md` | کلاس، هوک، جریان داده |
| `SECURITY.md` | چک‌لیست امنیت |
| `DATABASE.md` / `API.md` | دیتا و API |
| `LOAD-TESTING.md` | تست بار (فقط در شرایط خاص) |
