# WooCommerce Architecture, CRUD & Development Standards

A specialized engineering reference for developing custom WooCommerce extensions, HPOS-compatible features, checkout flows, and payment integrations.

## Table of Contents
- [1. High-Performance Order Storage (HPOS) Compatibility](#1-high-performance-order-storage-hpos-compatibility)
- [2. WooCommerce CRUD Architecture](#2-woocommerce-crud-architecture)
- [3. Cart & Checkout Extension Architecture](#3-cart--checkout-extension-architecture)
- [4. Payment Gateway & Webhook Best Practices](#4-payment-gateway--webhook-best-practices)
- [5. Background Processing via Action Scheduler](#5-background-processing-via-action-scheduler)

---

## 1. High-Performance Order Storage (HPOS) Compatibility

WooCommerce HPOS migrates order data from the legacy `wp_posts` and `wp_postmeta` tables into dedicated database tables (`wp_wc_orders`, `wp_wc_order_addresses`, `wp_wc_order_operational_data`).

### Rules:
1. **Never use raw post functions:**
   - ❌ `get_post_meta( $order_id, '_billing_email', true );`
   - ❌ `update_post_meta( $order_id, 'custom_key', $val );`
   - ❌ `wp_insert_post()`, `get_posts()` with `post_type = 'shop_order'`.
2. **Always use WooCommerce CRUD getters and setters:**
   - ✅ `$order = wc_get_order( $order_id );`
   - ✅ `$email = $order->get_billing_email();`
   - ✅ `$order->update_meta_data( '_custom_tracking_id', $tracking_id );`
   - ✅ `$order->save();`
3. **Declare HPOS Compatibility in Plugin Header:**
   ```php
   add_action( 'before_woocommerce_init', function() {
       if ( class_exists( \Automattic\WooCommerce\Utilities\FeaturesUtil::class ) ) {
           \Automattic\WooCommerce\Utilities\FeaturesUtil::declare_compatibility( 'custom_order_tables', __FILE__, true );
       }
   } );
   ```

---

## 2. WooCommerce CRUD Architecture

Always interact with core eCommerce data entities via dedicated CRUD objects:

```php
// Product CRUD
$product = wc_get_product( $product_id );
$price   = $product->get_price();
$stock   = $product->get_stock_quantity();

// Order CRUD
$order = wc_create_order();
$order->add_product( $product, 2 );
$order->set_address( $address, 'billing' );
$order->calculate_totals();
$order->update_status( 'processing', __( 'Order placed via API.', 'text-domain' ) );
$order->save();
```

---

## 3. Cart & Checkout Extension Architecture

### A. Dynamic Cart Operations
- Always verify stock and price server-side before adding items:
  ```php
  add_action( 'woocommerce_add_to_cart', function( $cart_item_key, $product_id, $quantity ) {
      // Validate server-side constraints
  }, 10, 3 );
  ```
- Adding custom cart item fees or discounts:
  ```php
  add_action( 'woocommerce_cart_calculate_fees', function( $cart ) {
      if ( is_admin() && ! defined( 'DOING_AJAX' ) ) {
          return;
      }
      $discount = 50; // Computed discount
      $cart->add_fee( __( 'Loyalty Discount', 'text-domain' ), -$discount );
  } );
  ```

### B. Checkout Fields & Validation
- Validate custom fields during checkout submission:
  ```php
  add_action( 'woocommerce_checkout_process', function() {
      if ( empty( $_POST['billing_national_code'] ) ) {
          wc_add_notice( __( 'Please enter your National Code.', 'text-domain' ), 'error' );
      }
  } );
  ```
- Save custom checkout data on order creation:
  ```php
  add_action( 'woocommerce_checkout_create_order', function( $order, $data ) {
      if ( ! empty( $_POST['billing_national_code'] ) ) {
          $order->update_meta_data( '_billing_national_code', sanitize_text_field( $_POST['billing_national_code'] ) );
      }
  }, 10, 2 );
  ```

---

## 4. Payment Gateway & Webhook Best Practices

1. **Extend Base Gateway Class:** Always extend `WC_Payment_Gateway`.
2. **Callback Authentication:** Verify cryptographic signatures on payment return URLs (IPN / Webhooks) before touching order status:
   ```php
   $received_sig = $_SERVER['HTTP_X_SIGNATURE'] ?? '';
   $expected_sig = hash_hmac( 'sha256', $raw_payload, $gateway_secret );
   if ( ! hash_equals( $expected_sig, $received_sig ) ) {
       status_header( 401 );
       exit( 'Invalid Signature' );
   }
   ```
3. **Idempotency Guard:**
   ```php
   if ( $order->has_status( array( 'processing', 'completed' ) ) ) {
       // Order already handled; exit cleanly without duplicate processing
       exit( 'OK' );
   }
   ```

---

## 5. Background Processing via Action Scheduler

For heavy eCommerce operations (syncing stock with ERP, sending batched order exports):
- **Never run blocking processes during user checkout.**
- Use WooCommerce's built-in `as_schedule_single_action()` or `as_schedule_recurring_action()`:
  ```php
  as_schedule_single_action( time() + 60, 'prefix_sync_order_to_erp', array( 'order_id' => $order_id ) );
  ```
