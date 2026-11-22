# WordPress & WooCommerce Security Threats Matrix

Threat modeling and code-level verification guidelines specific to WordPress and WooCommerce ecosystems.

## Table of Contents
- [1. WordPress Architecture Threat Patterns](#1-wordpress-architecture-threat-patterns)
- [2. WooCommerce Security & Payment Verification](#2-woocommerce-security--payment-verification)

---

## 1. WordPress Architecture Threat Patterns

### A. Missing File Guards
Every custom PHP file must prevent direct execution if accessed via web URL:
```php
if ( ! defined( 'ABSPATH' ) ) {
    exit;
}
```

### B. AJAX Endpoint Vulnerabilities
1. **Unregistered Action Exposure:**
   - Both `wp_ajax_<action>` (logged-in) and `wp_ajax_nopriv_<action>` (guests) register handlers.
   - Do NOT register sensitive operations under `wp_ajax_nopriv_*`.
2. **Missing Nonce & Capability Pair:**
   ```php
   add_action( 'wp_ajax_prefix_save_item', 'prefix_ajax_save_item' );
   function prefix_ajax_save_item() {
       check_ajax_referer( 'prefix_save_nonce', 'security' );
       if ( ! current_user_can( 'edit_posts' ) ) {
           wp_send_json_error( array( 'message' => 'Unauthorized' ), 403 );
       }
       // Process sanitized data...
   }
   ```

### C. REST API Permission Callbacks
- A `permission_callback` is **mandatory** for every route registered via `register_rest_route()`.
- Never omit `permission_callback` or default to `__return_true` on state-changing (`POST`, `PUT`, `DELETE`) routes.
- Validate capabilities explicitly:
  ```php
  register_rest_route( 'prefix/v1', '/settings', array(
      'methods'             => WP_REST_Server::EDITABLE,
      'callback'            => 'prefix_update_settings',
      'permission_callback' => function() {
          return current_user_can( 'manage_options' );
      },
  ) );
  ```

### D. Elementor Controls & Widget Security
- Controls allow administrators or editors to configure widget properties.
- **Whitelist Strict Comparison:** When a Control offers a select dropdown (e.g. alignment `left|center|right`), validate using `in_array( $setting, array( 'left', 'center', 'right' ), true )`.
- **CSS Variable Injection:** Never interpolate unsanitized strings directly into inline `<style>` blocks. Restrict CSS variables to numeric dimensions or hex colors.
- **Editor Preview Isolation:** Ensure editor rendering hooks (`frontend/element_ready`) cannot be exploited to execute arbitrary client script in the Elementor iframe.

---

## 2. WooCommerce Security & Payment Verification

> [!IMPORTANT]
> **Agent Safety Restriction:** The agent performs read-only code and architecture reviews. It must NEVER modify payment gateway credentials, change merchant keys, or switch gateways between Sandbox and Production modes.

### A. Order Tampering & Price Manipulation
- In custom checkout hooks, add-to-cart handlers, or REST endpoints, ensure item prices are computed server-side from product objects (`$product->get_price()`), NEVER from user-supplied `$_POST['price']` or client-side JSON.
- Validate quantity parameters: `absint( $qty )` with minimum 1. Prevent negative quantities that reduce cart totals.

### B. Insecure Direct Object Reference (IDOR) on Orders
- When displaying order details, custom invoice templates, or downloadable files:
  ```php
  $order = wc_get_order( $order_id );
  if ( ! $order ) {
      wp_die( esc_html__( 'Order not found.', 'text-domain' ) );
  }

  $current_user_id = get_current_user_id();
  $order_user_id   = $order->get_user_id();

  // Allow only the order owner or users with 'manage_woocommerce' capability
  if ( $order_user_id !== $current_user_id && ! current_user_can( 'manage_woocommerce' ) ) {
      wp_die( esc_html__( 'Access denied.', 'text-domain' ), '', array( 'response' => 403 ) );
  }
  ```

### C. Payment Callback & Webhook Verification
1. **Digital Signature Verification:**
   - Webhook listeners must verify incoming HMAC signatures (e.g., `hash_hmac( 'sha256', $payload, $secret )`) against the request signature header before parsing payment data.
2. **Idempotency (Duplicate Payment Prevention):**
   - Verify that callback handlers check order status before updating. If an order is already marked `processing` or `completed`, redundant callback hits must not re-trigger stock reductions, customer emails, or duplicate processing.
3. **Transaction ID Validation:**
   - Always store and check transaction IDs via `$order->set_transaction_id( $txn_id )` to prevent reuse of payment tokens.

### D. HPOS (High-Performance Order Storage) Compatibility
- Avoid direct SQL queries on `wp_postmeta` for order data.
- Use WooCommerce CRUD methods:
  - `$order->get_meta( '_custom_key' )`
  - `$order->update_meta_data( '_custom_key', $sanitized_value )`
  - `$order->save()`
- Verify HPOS compatibility declaration in custom extensions:
  ```php
  add_action( 'before_woocommerce_init', function() {
      if ( class_exists( \Automattic\WooCommerce\Utilities\FeaturesUtil::class ) ) {
          \Automattic\WooCommerce\Utilities\FeaturesUtil::declare_compatibility( 'custom_order_tables', __FILE__, true );
      }
  } );
  ```
