---
name: dokkan-database
description: >-
  ساختار داده‌های افزونه dokkan-addons: CPT، post meta، options، روابط. فعال کن
  وقتی می‌خواهی با meta کلیدها کار کنی، query بنویسی، یا ساختار ذخیره‌سازی را بفهمی.
---

# DATABASE.md

## موتور و اتصال

موتور پیش‌فرض وردپرس (بدون جدول سفارشی).

## جداول سفارشی

-

## CPT / Taxonomy / Meta

پست‌تایپ: `dokkan_gallery`

* عمومی، آرشیو با slug `gallery`
* `supports`: `title`, `thumbnail`
* `show_in_rest`: خیر

Post meta (`dokkan_gallery`):

| کلید | نوع | توضیح |
|------|-----|--------|
| `_dokkan_profession` | string | حرفه یا زمینهٔ فعالیت هنرمند |
| `_dokkan_phone` | string | تلفن |
| `_dokkan_email` | string | ایمیل |
| `_dokkan_bio` | kses HTML | بیوگرافی |

متاهای بازنشسته (`_dokkan_works`، `_dokkan_works_count`) دیگر نوشته نمی‌شوند (آثار فقط به‌عنوان محصول ووکامرس ذخیره می‌شوند).

عکس هنرمند: featured image (`_thumbnail_id`).

خواندن: `dokkan_get_artist_profile()`، `dokkan_query_artists()`، `dokkan_get_featured_artist()`، `dokkan_count_artist_artworks()`.

محصول ووکامرس (`product`) — هستهٔ WC دست‌نخورده؛ فقط متای افزونه:

| کلید | نوع | توضیح |
|------|-----|--------|
| `_dokkan_artist_id` | int | شناسهٔ پست هنرمند (`dokkan_gallery`) مالک اثر |
| `_dokkan_artwork_year` | string | سال/تاریخ ساخت اثر (جدا از تاریخ انتشار محصول) |
| `_dokkan_work_key` | string | هش پیوند مهاجرت ردیف قدیمی به محصول |

تصویر اثر: تصویر شاخص محصول. عنوان/قیمت/توضیح از خود محصول. اثر برجسته: Featured ووکامرس (`featured`).

خواندن: `dokkan_get_artwork_from_product()`، `dokkan_query_artwork_products()`، `dokkan_query_artist_artwork_products()`، `dokkan_query_featured_artwork_products()`.

## Options و Transients

* Option: `dokkan_gallery_settings` (`featured_artist_id`، `artwork_category_id`، `artwork_hide_from_shop`، `artworks_page_id`، `artists_page_id`).
* Transients (اعتبار ۱۵ دقیقه‌ای): `dokkan_artwork_price_bounds` (حداقل/حداکثر قیمت آثار) و `dokkan_artist_artwork_counts` (تعداد آثار هر هنرمند)؛ پاک‌سازی با `dokkan_flush_artwork_transients()` هنگام ذخیرهٔ محصول یا تنظیمات گالری.

## روابط

هر محصول ووکامرس در دستهٔ آثار (`artwork_category_id` و زیردسته‌ها) از طریق `_dokkan_artist_id` به پست هنرمند `dokkan_gallery` متصل است.

ویجت گالری و آرشیو آثار به محصول `product` وصل‌اند (نه به repeater قدیمی هنرمند).

## مهاجرت / تغییرات اسکیما

فعال‌سازی افزونه `flush_rewrite_rules` می‌کند. جدول DB جدیدی ساخته نمی‌شود.
