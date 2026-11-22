# Modern Client-Server JS & AJAX Interaction Patterns

Standards for implementing modern, performant, and secure client-side communication in WordPress widgets and web applications.

## Table of Contents
- [1. Native Fetch with AbortController & Timeout](#1-native-fetch-with-abortcontroller--timeout)
- [2. Server-to-Client Nonce & Configuration Passing](#2-server-to-client-nonce--configuration-passing)
- [3. Safe DOM Manipulation (No `innerHTML`)](#3-safe-dom-manipulation-no-innerhtml)
- [4. Scoped Event Delegation & Multi-Instance Widget Initialization](#4-scoped-event-delegation--multi-instance-widget-initialization)

---

## 1. Native Fetch with AbortController & Timeout

Avoid legacy `jQuery.ajax()` for new components. Use the native `fetch()` API with an `AbortController` to prevent orphaned background requests when users navigate quickly or filter repeatedly:

```javascript
class ApiClient {
    constructor(baseUrl, nonce) {
        this.baseUrl = baseUrl;
        this.nonce = nonce;
        this.activeController = null;
    }

    async getFilteredItems(params = {}, timeoutMs = 8000) {
        // Abort previous pending request if a new filter was triggered
        if (this.activeController) {
            this.activeController.abort();
        }

        this.activeController = new AbortController();
        const timeoutId = setTimeout(() => this.activeController.abort(), timeoutMs);

        const url = new URL(this.baseUrl);
        Object.entries(params).forEach(([key, val]) => url.searchParams.append(key, val));

        try {
            const response = await fetch(url.toString(), {
                method: 'GET',
                headers: {
                    'X-WP-Nonce': this.nonce,
                    'Accept': 'application/json'
                },
                signal: this.activeController.signal
            });

            clearTimeout(timeoutId);

            if (!response.ok) {
                throw new Error(`HTTP Error ${response.status}: ${response.statusText}`);
            }

            return await response.json();
        } catch (error) {
            if (error.name === 'AbortError') {
                console.log('Previous request cancelled by user interaction.');
                return null;
            }
            console.error('Fetch operation failed:', error);
            throw error;
        } finally {
            this.activeController = null;
        }
    }
}
```

---

## 2. Server-to-Client Nonce & Configuration Passing

Never hardcode REST URLs or nonces in client JavaScript files.

### Standard Pattern via `wp_localize_script()` or `wp_add_inline_script()`:
- **WP REST API requests:** Pass `wp_create_nonce( 'wp_rest' )` and send it in the `'X-WP-Nonce'` header.
- **WordPress `admin-ajax.php` requests:** Pass an action-specific nonce (`wp_create_nonce( 'prefix_filter_action' )`) and send `action` + `security` in `FormData` or `URLSearchParams` (verified server-side with `check_ajax_referer( 'prefix_filter_action', 'security' )`).

```php
// In central assets registration method:
wp_register_script(
    'prefix-widget-runtime',
    $plugin_url . 'assets/js/widget-runtime.js',
    array(),
    PREFIX_VERSION,
    array(
        'in_footer' => true,
        'strategy'  => 'defer',
    )
);

wp_localize_script(
    'prefix-widget-runtime',
    'prefixConfig',
    array(
        'restUrl'   => esc_url_raw( rest_url( 'prefix/v1/' ) ),
        'restNonce' => wp_create_nonce( 'wp_rest' ),
        'ajaxUrl'   => esc_url_raw( admin_url( 'admin-ajax.php' ) ),
        'ajaxNonce' => wp_create_nonce( 'prefix_filter_action' ),
        'strings'   => array(
            'loading' => esc_html__( 'Loading items…', 'text-domain' ),
            'error'   => esc_html__( 'Failed to load content.', 'text-domain' ),
        ),
    )
);
```

---

## 3. Safe DOM Manipulation (No `innerHTML`)

When rendering dynamically fetched API results into widgets:
- **Do not use `innerHTML`:**
  ```javascript
  // ❌ VULNERABLE TO XSS
  container.innerHTML = `<h3>${item.title}</h3><p>${item.bio}</p>`;
  ```
- **Use DOM construction or template fragments:**
  ```javascript
  // ✅ SECURE PATTERN
  function renderItemCard(item) {
      const card = document.createElement('article');
      card.className = 'prefix-item-card';

      const title = document.createElement('h3');
      title.className = 'prefix-item-title';
      title.textContent = item.title; // Safe text assignment

      const bio = document.createElement('p');
      bio.className = 'prefix-item-bio';
      bio.textContent = item.bio;

      card.appendChild(title);
      card.appendChild(bio);
      return card;
  }
  ```

---

## 4. Scoped Event Delegation & Multi-Instance Widget Initialization

Attach one delegated listener per widget root container instead of binding individual listeners to every child button or relying on global document state:

```javascript
function initPrefixWidget(root) {
    if (!root || root.dataset.prefixInitialized === 'true') {
        return;
    }
    root.dataset.prefixInitialized = 'true';

    root.addEventListener('click', (event) => {
        const trigger = event.target.closest('[data-prefix-filter]');
        if (!trigger || !root.contains(trigger)) {
            return;
        }
        // Handle action scoped strictly to this `root` instance
    });
}

document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('.prefix-widget-root').forEach(initPrefixWidget);
});

// Re-initialize inside Elementor Editor / Preview without duplicate listeners
window.addEventListener('elementor/frontend/init', () => {
    if (window.elementorFrontend?.hooks) {
        window.elementorFrontend.hooks.addAction(
            'frontend/element_ready/prefix-widget.default',
            ($scope) => {
                const root = $scope[0]?.querySelector('.prefix-widget-root') || $scope[0];
                initPrefixWidget(root);
            }
        );
    }
});
```
