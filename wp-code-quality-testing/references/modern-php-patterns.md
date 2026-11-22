# Modern PHP Architecture Patterns for WordPress Development

Architecture reference for writing maintainable, testable, and robust PHP code (PHP 7.4 / 8.0+) inside WordPress plugins.

## Table of Contents
- [1. PSR-4 Autoloading & Namespaces](#1-psr-4-autoloading--namespaces)
- [2. Dependency Injection & Service Container](#2-dependency-injection--service-container)
- [3. Strict Typing & Defensive Error Handling](#3-strict-typing--defensive-error-handling)
- [4. WordPress Hook Contracts, OOP Visibility & AJAX Routing](#4-wordpress-hook-contracts-oop-visibility--ajax-routing)

---

## 1. PSR-4 Autoloading & Namespaces

Modern plugins should avoid massive monolithic files or nested `require_once` statements. Use standard Composer PSR-4 autoloading:

```json
{
  "autoload": {
    "psr-4": {
      "VendorPrefix\\PluginName\\": "src/"
    }
  }
}
```

### File Hierarchy Pattern:
```text
my-plugin/
├── my-plugin.php               # Main plugin bootstrap & ABSPATH guard
├── composer.json               # Dependencies & PSR-4 mapping
└── src/
    ├── Plugin.php              # Central service container & hook coordinator
    ├── Admin/
    │   └── SettingsPage.php
    ├── Database/
    │   └── SchemaManager.php
    └── Services/
        ├── PaymentService.php
        └── NotificationService.php
```

---

## 2. Dependency Injection & Service Container

Avoid hardcoding dependencies with static calls inside business logic classes. Inject dependencies through constructors:

```php
namespace VendorPrefix\PluginName\Services;

class OrderProcessor {
    private PaymentGatewayInterface $gateway;
    private LoggerInterface $logger;

    public function __construct( PaymentGatewayInterface $gateway, LoggerInterface $logger ) {
        $this->gateway = $gateway;
        $this->logger  = $logger;
    }

    public function process( \WC_Order $order ): bool {
        try {
            $this->logger->info( "Processing order #{$order->get_id()}" );
            return $this->gateway->charge( $order );
        } catch ( PaymentException $e ) {
            $this->logger->error( "Payment failed: " . $e->getMessage() );
            return false;
        }
    }
}
```

---

## 3. Strict Typing & Defensive Error Handling

1. **Declare Strict Types:**
   Add `declare(strict_types=1);` at the top of domain service files to catch type mismatches at runtime.
2. **Explicit Custom Exceptions:**
   Create semantic exception classes instead of returning generic `false` or throwing raw `Exception`:
   ```php
   namespace VendorPrefix\PluginName\Exceptions;

   class InvalidOrderStateException extends \RuntimeException {}
   class GatewayTimeoutException extends \RuntimeException {}
   ```
3. **Graceful WordPress Error Boundary:**
   Catch domain exceptions before they reach the WordPress core loop, and translate them to `WP_Error` or user-friendly notices:
   ```php
   try {
       $processor->process( $order );
   } catch ( GatewayTimeoutException $e ) {
       wc_add_notice( __( 'Payment provider timed out. Please retry.', 'text-domain' ), 'error' );
   }
   ```

---

## 4. WordPress Hook Contracts, OOP Visibility & AJAX Routing

```php
namespace VendorPrefix\PluginName\Hooks;

class FilterAndAjaxController {
    public function register(): void {
        add_filter( 'prefix_query_args', array( $this, 'filter_query_args' ) );
        add_action( 'wp_ajax_prefix_save_note', array( $this, 'handle_save_note' ) );
        // Only expose wp_ajax_nopriv_* for strictly read-only or intentionally public actions
    }

    // Hook callbacks must be public; filters must ALWAYS return $args on every path
    public function filter_query_args( array $args ): array {
        if ( empty( $args['post_type'] ) ) {
            return $args;
        }
        $args['post_status'] = 'publish';
        return $args;
    }

    public function handle_save_note(): void {
        check_ajax_referer( 'prefix_save_note', 'security' );

        if ( ! is_user_logged_in() || ! current_user_can( 'edit_posts' ) ) {
            wp_send_json_error( array( 'message' => __( 'Unauthorized.', 'text-domain' ) ), 403 );
        }

        $note = sanitize_text_field( wp_unslash( $_POST['note'] ?? '' ) );
        wp_send_json_success( array( 'note' => $note ) );
    }
}
```
