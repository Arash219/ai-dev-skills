---
name: dokkan-architecture
description: >-
  معماری کامل افزونه dokkan-addons: کلاس‌ها، هوک‌ها، جریان داده، ساختار فایل‌ها،
  دو فروشگاه، ویجت‌ها و تصمیمات معماری. فعال کن وقتی: (۱) می‌خواهی کلاس یا هوک جدید
  اضافه کنی، (۲) می‌خواهی بفهمی چه کلاسی چه کاری می‌کند، (۳) می‌خواهی ساختار فایل
  افزونه را بررسی کنی، (۴) می‌خواهی جریان داده ویجت‌ها را بفهمی.
---

## نمای کلی

یک افزونه WordPress که پست‌تایپ گالری هنرمندان و دو ویجت مستقل Elementor ثبت می‌کند. قالب Astra / Astra Pro، Elementor Core، WooCommerce و پنل راهکار دست‌نخورده می‌مانند. همهٔ UI و منطق گالری/مگامنو/CPT داخل `dokkan-addons` است.

```text
[Elementor Editor] --controls--> [Widget PHP render]
                                      |
                                      v
                              [templates/ + assets]
                                      |
                                      v
                                 [Frontend]
```

تنظیمات ویجت در دادهٔ سند Elementor ذخیره می‌شود (`_elementor_data`). هنرمندان در CPT `dokkan_gallery` و post meta هستند. هنرمند این مناسبت در option `dokkan_gallery_settings` است. آثار ویجت گالری از محصول ووکامرس خوانده می‌شوند. جدول سفارشی، REST و AJAX نداریم. Settings API وردپرس نداریم.

## استک

* PHP 7.4+ (WordPress Plugin، بدون `namespace`)
* Elementor Widgets API ۳.۵+ (`elementor/widgets/register`)
* CSS: Tailwind v4 — منبع در `src/`، خروجی در `assets/css/`؛ Preflight سراسری ممنوع
* JS مگامنو vanilla؛ JS گالری روی jQuery + Owl Carousel 2.3.4 (کروسل خواستهٔ کاربر است)
* تصاویر هنرمند CPT: attachment ID از Media Library
* آثار ویجت گالری: محصول ووکامرس (تصویر شاخص، عنوان، قیمت، توضیح کوتاه، سال سفارشی، هنرمند)
* مگامنو: منوی Appearance → Menus + post meta آیتم

## اجزای سفارشی

* قالب: Astra / Astra Pro — ویرایش ممنوع
* پنل کاربری: راهکار — ویرایش ممنوع
* افزونه سفارشی: تنها سطح مجاز ویرایش

نام‌گذاری:

* پوشه: `wp-content/plugins/dokkan-addons/`
* Prefix توابع: `dokkan_`
* کلاس‌ها: `Dokkan_*`
* ثابت‌ها: `DOKKAN_ADDONS_*`
* Text Domain: `dokkan-addons`
* دسته Elementor: `dokkan-addons` (عنوان: دکان)
* نام ویجت گالری: `dokkan-gallery` (نه `gallery` / `image-gallery`)
* نام ویجت آثار: `dokkan-artworks`
* نام ویجت هنرمندان: `dokkan-artists`
* نام ویجت ویترین هنرمندان: `dokkan-artist-spotlight`
* نام ویجت مگامنو: `dokkan-mega-menu` (نه `mega-menu`)
* پست‌تایپ هنرمند: `dokkan_gallery` (منوی ادمین: گالری؛ سینگل: `gallery/{slug}`؛ آرشیو: `gallery/artists`)

## ساختار افزونه

```text
wp-content/plugins/dokkan-addons/
├── dokkan-addons.php
├── package.json
├── src/
│   ├── shared.css
│   ├── gallery.css
│   ├── mega-menu.css
│   ├── gallery-cpt.css
│   └── artist-spotlight.css
├── assets/
│   ├── css/
│   │   ├── gallery.css
│   │   ├── mega-menu.css
│   │   ├── gallery-cpt.css
│   │   ├── gallery-cpt-admin.css
│   │   └── artist-spotlight.css
│   ├── js/
│   │   ├── gallery.js
│   │   ├── mega-menu.js
│   │   ├── menu-item-fields.js
│   │   ├── gallery-cpt.js
│   │   ├── gallery-cpt-admin.js
│   │   ├── product-admin.js
│   │   └── artist-spotlight.js
│   └── vendor/
│       └── owl-carousel/        # فقط dist اول‌کروسل ۲.۳.۴ (js + css + LICENSE)
├── includes/
│   ├── class-plugin.php
│   ├── class-loader.php
│   ├── class-elementor.php
│   ├── class-assets.php
│   ├── helpers.php
│   ├── gallery-cpt-functions.php
│   ├── artwork-product-functions.php
│   ├── class-gallery-cpt.php
│   ├── class-gallery-cpt-meta.php
│   ├── class-gallery-settings.php
│   ├── class-artwork-product.php
│   ├── class-artwork-shop.php
│   └── class-artist-products.php
├── widgets/
│   ├── gallery/
│   │   └── class-gallery-widget.php
│   ├── artworks/
│   │   └── class-artworks-widget.php
│   ├── artists/
│   │   └── class-artists-widget.php
│   ├── artist-spotlight/
│   │   └── class-artist-spotlight-widget.php
│   └── mega-menu/
│       ├── class-mega-menu-widget.php
│       ├── class-mega-menu-walker.php
│       ├── class-mega-menu-mobile-walker.php
│       └── class-menu-item-fields.php
├── templates/
│   ├── gallery/
│   │   └── gallery.php
│   ├── gallery-cpt/
│   │   ├── archive.php
│   │   ├── artworks.php
│   │   ├── artworks-board.php
│   │   ├── artists-wall.php
│   │   ├── nav.php
│   │   └── single.php
│   ├── artist-spotlight/
│   │   ├── artist-spotlight.php
│   │   ├── desktop.php
│   │   └── mobile.php
│   └── mega-menu/
│       ├── mega-menu.php
│       └── mega-menu-mobile.php
└── languages/
```

قبل از ساخت فایل جدید، همین درخت را چک کن. فایل اضافه نکن اگر در موجود جا می‌شود.

## کلاس‌ها

* `Dokkan_Plugin` — singleton، boot، notice اگر Elementor نباشد
* `Dokkan_Loader` — صف action/filter و `run()`
* `Dokkan_Elementor` — دسته ویجت + `register()` پنج ویجت
* `Dokkan_Assets` — فقط `wp_register_style` / `wp_register_script` روی هوک Elementor با `strategy => defer` روی اسکریپت‌های ویجت؛ enqueue سراسری ممنوع
* `Dokkan_Gallery_Widget` — Controls + render گالری
* `Dokkan_Artworks_Widget` — دیوار آثار (`dokkan-artworks`) با کوئری قابل تنظیم؛ مارکاپ مشترک با آرشیو CPT
* `Dokkan_Artists_Widget` — فهرست هنرمندان (`dokkan-artists`) با کوئری قابل تنظیم؛ مارکاپ مشترک با آرشیو CPT
* `Dokkan_Artist_Spotlight_Widget` — ویترین چند هنرمند (`dokkan-artist-spotlight`)؛ ریپیتر هنرمند + اثر؛ پوسته دسکتاپ/موبایل
* `Dokkan_Mega_Menu_Widget` — Controls + render مگامنو
* `Dokkan_Mega_Menu_Walker` — markup دسکتاپ مستقل از Astra
* `Dokkan_Mega_Menu_Mobile_Walker` — markup موبایل مستقل از Astra (فایل جدا)
* `Dokkan_Menu_Item_Fields` — تصویر/آیکون روی آیتم منو در Appearance → Menus
* `Dokkan_Gallery_Cpt` — پست‌تایپ `dokkan_gallery`، آرشیو `/gallery/artists/`، سینگل `/gallery/{slug}/`، آرشیو آثار `/gallery/artworks/`، ستون‌های لیست فشرده
* `Dokkan_Gallery_Cpt_Meta` — فیلدهای شناسنامه با UI Codestar (`CSF::field` / در پرمیوم `CSF_Metabox`)؛ ذخیره در post meta `_dokkan_*`
* `Dokkan_Gallery_Settings` — زیرمنوی «هنرمند منتخب» با `CSF::createOptions` (سطح دسترسی `edit_others_posts`)؛ option با کلید پایدار `dokkan_gallery_settings` (هنرمند منتخب، مرز فروشگاه، صفحهٔ آثار و صفحهٔ هنرمندان)
* `Dokkan_Artwork_Product` — فیلد سال اثر (`_dokkan_artwork_year`) و هنرمند (`_dokkan_artist_id`) روی محصول ووکامرس؛ هستهٔ WC دست‌نخورده
* `Dokkan_Artwork_Shop` — تفکیک کوئری فروشگاه گالری از فروشگاه عادی + ریدایرکت آرشیو دستهٔ آثار به `/gallery/artworks/` + ستون «اثر هنری» در لیست محصولات + `flush_transients()` روی تغییر تنظیمات گالری
* `Dokkan_Artist_Products` — متاباکس «آثار قابل فروش» روی صفحهٔ هنرمند: محصولات همان هنرمند با قیمت/وضعیت/دسته + دکمهٔ «افزودن اثر»

ویجت = کلاس + template + CSS + JS جدا. کلاس بزرگ مشترک برای هر دو ویجت ممنوع. CPT مستقل از Elementor ثبت می‌شود.

نسخهٔ رایگان Codestar کلاس `CSF_Metabox` ندارد؛ همان فیلدهای CSF داخل متاباکس وردپرس رندر می‌شوند تا repeater/media همان ظاهر Codestar را داشته باشد.

## جریان داده

1. کاربر ویجت را در Elementor می‌گذارد و Controls را پر می‌کند.
2. Elementor تنظیمات را با سند صفحه ذخیره می‌کند.
3. در فرانت، `render()` ویجت داده را sanitize/escape می‌کند و template را چاپ می‌کند.
4. Elementor از `get_style_depends()` / `get_script_depends()` فقط asset همان ویجت را enqueue می‌کند.
5. JS فقط به root همان ویجت bind می‌شود (چند نمونه در یک صفحه مجاز).

مگامنو: Control انتخاب menu ID → `wp_nav_menu()` + Walker. تصویر/آیکون از post meta `_dokkan_menu_image` و `_dokkan_menu_icon`.

Lightbox گالری: پیش‌فرض permalink محصول. اگر Control لایت‌باکس روشن باشد، لینک فایل تصویر + `Widget_Base::add_lightbox_data_attributes()`.

ویجت گالری دو ستون دارد:

* **پرده اول** (ستون تصویر): تصویر از Control المنتور، پردهٔ شیشه‌ای (`background-color` + `backdrop-filter`)، عنوان/متن/دکمه و لینک اختیاری. همه از Controls می‌آید، نه از دیتابیس.
* **ستون هنرمند**: نام و حرفهٔ هنرمند منتخب (یا انتخاب دستی در Control) + کروسل Owl از آثار همان هنرمند + نوار ناوبری با عنوان/سال/توضیح اثر جاری.

منبع آثار سه حالت دارد: `artist` (پیش‌فرض، از `dokkan_query_artist_artwork_products()` روی متای `_dokkan_artist_id` محصول)، `manual` (انتخاب محصول) و `catalog` (دسته). هر سه به `dokkan_query_artwork_products()` می‌رسند و ردیف نرمال‌شده (`dokkan_get_artwork_from_product()`) می‌دهند. اثر برجسته = Featured خود ووکامرس؛ خواندن با `dokkan_query_featured_artwork_products()`. سال اثر: post meta `_dokkan_artwork_year`.

دو منبع بازنشسته (`artist_profile` و `artist_products`) هنوز در فهرست مجاز `query_artworks()` می‌مانند و به `artist` نگاشت می‌شوند، وگرنه ویجت‌هایی که با آن مقدارها ذخیره شده‌اند خالی رندر می‌شدند.

## دو فروشگاه، یک سبد

آثار هنری همان `product` ووکامرس‌اند؛ مرز با یک دستهٔ محصول مشخص می‌شود، نه با پست‌تایپ یا نوع محصول جدید. دستهٔ انتخاب‌شده و زیردسته‌هایش «فروشگاه گالری»اند و بقیه «فروشگاه عادی». همهٔ هلپرها روی همان فهرست گسترش‌یافته کار می‌کنند: `dokkan_get_artwork_category_ids()`، `dokkan_is_artwork_product()`، `dokkan_artwork_tax_query()`، `dokkan_filter_artwork_product_ids()`.

تا وقتی `artwork_category_id` انتخاب نشده، همهٔ این‌ها بی‌اثرند و سایت دقیقاً مثل قبل رفتار می‌کند؛ این باعث می‌شود فعال‌سازی افزونه روی یک فروشگاه موجود چیزی را پنهان نکند.

کوئری‌های ویجت گالری در سطح خود کوئری محدود می‌شوند نه با فیلتر خروجی، وگرنه `limit` می‌شکست: حالت `include` شناسه‌ها را از قبل غربال می‌کند، بقیه حالت‌ها `category` را روی همان شاخه می‌بندند. انتخاب دستهٔ بیرون از شاخه به کل شاخه برمی‌گردد تا کالای عادی به کروسل نشت نکند.

`Dokkan_Artwork_Shop` فقط سطح مرور را جدا می‌کند؛ سبد، پرداخت، کوپن و موجودی مشترک می‌مانند. روی آرشیو خود دستهٔ آثار هیچ شرطی اضافه نمی‌شود، وگرنه آن آرشیو خالی می‌شد. جستجوی اختصاصی محصول به `woocommerce_product_query` سپرده شده تا دو بار شرط نخورد.

**اثر فقط محصول است.** ریپیتر «فهرست آثار» روی پروفایل هنرمند برداشته شد چون دو منبعِ موازی برای یک چیز بود. حالا پست `dokkan_gallery` فقط هویت هنرمند است (حرفه، تماس، بیو، عکس) و آثارش با `_dokkan_artist_id` + دستهٔ آثار از ووکامرس خوانده می‌شوند.

`_dokkan_works` و `_dokkan_works_count` دیگر نوشته نمی‌شوند ولی ممکن است در دیتابیس قدیمی بمانند. `works_count` پروفایل از `dokkan_count_artist_artworks()` می‌آید که محصول می‌شمارد (نتیجه در transient `dokkan_artist_artwork_counts` کش می‌شود).

پیوند ردیف قدیمی با محصولی که از آن ساخته شده روی **محصول** ذخیره می‌شود (`_dokkan_work_key`، هش `artist_id|image_id|title|year`)، نه روی ردیف. `dokkan_get_artist_work_product_map()` این نگاشت را با یک کوئری به‌ازای هر هنرمند می‌خواند و در حافظهٔ همان درخواست نگه می‌دارد؛ هرکس محصول می‌سازد یا پیوند را عوض می‌کند باید `dokkan_flush_artist_work_product_cache()` (همراه با `dokkan_flush_artwork_transients()` برای پاک‌سازی transientهای شمارش و بازهٔ قیمت) را صدا بزند.

فیلدهای «سال اثر» و «هنرمند» روی تب General محصول داخل `div.dokkan-artwork-fields` می‌نشینند و فقط وقتی محصول در دستهٔ آثار است دیده می‌شوند. حالت اولیه سمت سرور تعیین می‌شود و `assets/js/product-admin.js` با گوش‌دادن به چک‌باکس‌های `#product_catchecklist` آن را بدون رفرش هم‌گام نگه می‌دارد.

دکمهٔ سبد کارت گالری همان لینک `?add-to-cart=` می‌ماند و JS آن را به مسیر `wc-ajax=add_to_cart` خود ووکامرس ارتقا می‌دهد؛ endpoint تازه‌ای ثبت نمی‌شود.

آپشن‌های Owl در PHP ساخته و به‌صورت JSON در `data-owl` روی `.dokkan-gallery__carousel` چاپ می‌شوند. مقادیر ریسپانسیو (`items` / `margin` / `stagePadding`) از سه دستگاه المنتور خوانده و به `responsive` اول‌کروسل با بریک‌پوینت‌های فعال المنتور نگاشت می‌شوند. `margin` منفی هم مجاز است.

دکمه‌های قبل/بعد به جهت حرکت نوار بایند می‌شوند نه به ترتیب لیست: در RTL دکمهٔ «بعد» فلش چپ دارد و حرکت نوار به چپ در Owl همان `prev` است، پس در حالت RTL دو تریگر جابه‌جا می‌شوند.

کلیک روی کارت غیرمرکزی لینک را باز نمی‌کند؛ اول همان کارت وسط می‌آید (`focusItem`). جابه‌جایی با فاصلهٔ روی صفحه (`relative(current) + delta`) انجام می‌شود نه با ایندکس خود کارت.

Owl کلاس `center` را بعد از پایان حرکت جابه‌جا می‌کند؛ `gallery.js` روی `changed.owl.carousel` (property = `position`) همان کلاس را زودتر روی آیتم مقصد می‌گذارد تا اسکیل هم‌زمان با حرکت اجرا شود.

ارتفاع کل ویجت با `--dokkan-gallery-shell-height` روی `min-block-size` و `--dokkan-gallery-shell-max` روی `max-block-size` کنترل می‌شود. `.dokkan-gallery__layout` با `flex: 1` فضای اضافه را می‌گیرد و کل زنجیره `min-block-size: 0` دارد. حالت پیش‌فرض «تا پایین صفحه» است: `calc(100dvh - var(--dokkan-gallery-shell-top) - var(--dokkan-gallery-shell-trim))`. مقدار `shell-top` را `gallery.js` اندازه می‌گیرد.

بلوک `.dokkan-gallery__artist` یک flex افقی با دو فرزند است: `__artist-head` (شامل `__artist-photo` و `__artist-info`) و `__artist-bio` هم‌سطح آن. `bindBio()` مقدار را به `on` می‌برد و کلیک بین `on`/`off` سوییچ می‌کند. متن قبل/بعد از نام هنرمند با دو span واقعی (`__artist-name-before` / `__artist-name-after`) رندر می‌شود.

فیلتر آرشیو آثار (T33) endpoint ندارد: `artist`، `price_min` / `price_max` و `sort` از `$_GET` با `dokkan_get_artwork_archive_filters()` whitelist می‌شوند. `assets/js/gallery-cpt.js` همان URL را با پارامتر جدید fetch می‌کند، `[data-dokkan-results]` همان نمونه را جایگزین می‌کند و `history.pushState` می‌زند؛ بدون JS، فرم GET submit می‌شود.

## نقاط ورود (هوک‌ها)

ثبت‌شده:

* `plugins_loaded` — `Dokkan_Plugin::instance()`
* `register_activation_hook` / `register_deactivation_hook` — `flush_rewrite_rules`
* `init` — `dokkan_gallery` حتی اگر Elementor نباشد؛ rewrite آرشیو آثار
* `query_vars` — `dokkan_artwork_archive`
* `template_include` (۲۰) / `pre_get_posts` — قالب‌های CPT داخل افزونه
* `wp_enqueue_scripts` — سینگل هنرمند، آرشیو هنرمندان، آرشیو آثار
* `woocommerce_product_data_store_cpt_get_products_query` — ترجمهٔ کلیدهای سفارشی به `meta_query`/`orderby`
* `template_redirect` — جلوگیری از ۴۰۴؛ ریدایرکت آرشیوها
* `redirect_canonical` — آرشیو آثار را جابه‌جا نکند
* `wp_unique_post_slug` — اسلاگ رزروشدهٔ هنرمند
* `document_title_parts` / `body_class` — عنوان و کلاس آرشیوها
* `add_meta_boxes` / `save_post_dokkan_gallery` — متای هنرمند
* `init` (۱۱) — `CSF::createOptions` زیرمنوی هنرمند منتخب
* `update_option_dokkan_gallery_settings` — `Dokkan_Artwork_Shop::flush_transients()` پاک‌سازی transientهای کش پس از تغییر تنظیمات گالری
* `woocommerce_product_options_general_product_data` / `woocommerce_process_product_meta` — سال اثر روی محصول
* `woocommerce_product_query` / `pre_get_posts` / `woocommerce_related_products` — حذف آثار از فروشگاه عادی
* `manage_product_posts_columns` / `manage_product_posts_custom_column` — ستون «اثر هنری»
* `admin_notices` — اگر `elementor/loaded` نباشد
* `elementor/elements/categories_registered` — دسته
* `elementor/widgets/register` — ویجت‌ها (هوک قدیمی `widgets_registered` استفاده نشود)
* `elementor/frontend/after_register_styles` — register استایل ویجت‌ها
* `elementor/frontend/after_register_scripts`
* `wp_nav_menu_item_custom_fields` / `wp_update_nav_menu_item` — فیلد آیتم منو
* `admin_enqueue_scripts` — `nav-menus.php`، ویرایش CPT، زیرمنوی هنرمند منتخب

عمداً ثبت نمی‌شود:

* `wp_enqueue_scripts` سراسری فرانت
* هیچ `astra_*` / `astra_header`
* `rest_api_init` / `wp_ajax_*`
* Settings API وردپرس

## بیلد و دارایی‌ها

```bash
cd wp-content/plugins/dokkan-addons
npm.cmd run build
```

* منبع را ویرایش کن؛ خروجی `assets/css/*.css` را دستی عوض نکن.
* `@import "tailwindcss"` کامل (با Preflight) ممنوع.
* Tailwind CLI فایل‌های `src/*.css` را minify می‌کند.
* کلاس HTML ریشه: `dokkan-widget dokkan-gallery` / `dokkan-widget dokkan-mega-menu` / `dokkan-cpt` / `dokkan-widget dokkan-spotlight`.
* BEM با prefix: `dokkan-gallery__item` / `dokkan-spotlight__item`
* JS: vanilla؛ نسخه فایل: `filemtime()`.
* روی PowerShell اگر `npm` بلاک شد از `npm.cmd` / `npx.cmd` استفاده کن.

## تعامل اسکرول (گالری)

* مجاز: IntersectionObserver، `requestAnimationFrame` محدود به ویجتِ در دید، Owl Carousel برای اسلایدر آثار.
* ممنوع: listener اسکرول بدون throttle روی document؛ Swiper Elementor.
* `prefers-reduced-motion` یا Control انیمیشن خاموش: حالت استاتیک؛ `autoplay` و `smartSpeed` اول‌کروسل هم خاموش می‌شوند.

## مگامنو

* markup و state داخل root ویجت (`data-` attributes).
* باز/بسته با کلاس روی همان root؛ CSS متغیرها از Controls.
* موبایل جدا از دسکتاپ (breakpoint از Control).
* z-index و isolation داخل ویجت؛ نه `z-index` سراسری روی `body`.
* کیبورد: فوکوس، Escape، `aria-expanded` / `aria-controls`.

## ذخیره داده

* ستون، gap، انتخاب محصول/دسته گالری، رنگ، تایپ: JSON سند Elementor
* انتخاب WP Menu: Control ویجت (term ID)
* تصویر/آیکون آیتم مگامنو: post meta روی `nav_menu_item`
* هنرمند: پست `dokkan_gallery` + post meta `_dokkan_*`؛ `show_in_rest` خاموش
* هنرمند این مناسبت: option `dokkan_gallery_settings` فیلد `featured_artist_id`
* صفحهٔ آثار / هنرمندان: همان option، فیلدهای `artworks_page_id` و `artists_page_id`
* اثر قابل فروش: محصول `product` + `_dokkan_artwork_year` + `_dokkan_artist_id`
* مرز فروشگاه گالری: همان option، فیلدهای `artwork_category_id` و `artwork_hide_from_shop`
* پیوند ردیف نمونه‌کار به محصول: post meta `_dokkan_work_key` روی محصول

## تداخل

* Elementor Pro: نام ویجت جدا؛ بدون کلاس `.e-n-menu` / `.elementor-nav-menu`؛ carousel با Owl، نه Swiper Pro.
* Astra: ویجت هدر Astra را عوض نمی‌کند.
* WooCommerce: Photoswipe محصول دست‌نخورده؛ سبد و پرداخت بین دو فروشگاه مشترک است.

## تصمیم‌های معماری

* تنها کد قابل تغییر: افزونه سفارشی.
* مرجع Zoumboulakis / Heron ایده است، نه مشخصات پیاده‌سازی.
* دیزاین کامل را کاربر مشخص می‌کند؛ ایجنت ساختار و رفتار را می‌سازد.
* بدون جدول DB، بدون REST، مگر `TASKS.md` خلافش را بگوید.
* Elementor Core را برای باگ افزونه پچ نکن.
