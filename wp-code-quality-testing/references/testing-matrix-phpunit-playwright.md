# Testing Matrix: Unit Testing (PHPUnit & Brain Monkey) and E2E (Playwright)

Standards and boilerplate patterns for implementing automated unit tests and end-to-end browser tests in WordPress projects.

## Table of Contents
- [1. Unit Testing with PHPUnit & Brain Monkey](#1-unit-testing-with-phpunit--brain-monkey)
- [2. End-to-End (E2E) Browser Testing with Playwright](#2-end-to-end-e2e-browser-testing-with-playwright)

---

## 1. Unit Testing with PHPUnit & Brain Monkey

Unit testing in WordPress requires isolating custom plugin logic from the full WordPress database runtime. **Brain Monkey** provides lightweight mocking for WordPress hooks, options, and helper functions without needing MySQL.

### A. Composer Setup
```json
{
  "require-dev": {
    "phpunit/phpunit": "^9.5",
    "brain/monkey": "^2.6",
    "mockery/mockery": "^1.5"
  }
}
```

### B. Base TestCase Boilerplate
```php
namespace VendorPrefix\PluginName\Tests;

use PHPUnit\Framework\TestCase;
use Brain\Monkey;

abstract class UnitTestCase extends TestCase {
    protected function setUp(): void {
        parent::setUp();
        Monkey\setUp();
    }

    protected function tearDown(): void {
        Monkey\tearDown();
        parent::tearDown();
    }
}
```

### C. Testing a WordPress Helper with Mocked Functions
```php
namespace VendorPrefix\PluginName\Tests;

use Brain\Monkey\Functions;

class TextHelperTest extends UnitTestCase {
    public function test_safe_truncate_strips_tags_and_truncates() {
        // Mock WordPress built-in function
        Functions\when( 'wp_strip_all_tags' )->returnArg();

        $input    = "This is a long test string for truncation";
        $result   = prefix_safe_truncate( $input, 20 );

        $this->assertLessThanOrEqual( 22, mb_strlen( $result ) );
        $this->assertStringEndsWith( '…', $result );
    }
}
```

---

## 2. End-to-End (E2E) Browser Testing with Playwright

Playwright automates real browser sessions (Chromium, Firefox, WebKit) to verify UI rendering, Elementor widget previews, and client-side interactions.

### A. Package Configuration
```json
{
  "devDependencies": {
    "@playwright/test": "^1.42.0"
  },
  "scripts": {
    "test:e2e": "playwright test",
    "test:e2e:ui": "playwright test --ui"
  }
}
```

### B. Sample Playwright E2E Spec (`tests/e2e/widget-interaction.spec.js`)
```javascript
const { test, expect } = require('@playwright/test');

test.describe('Elementor Gallery Widget Interaction', () => {
    test('renders widget, triggers lightbox on click, closes on Escape', async ({ page }) => {
        // Navigate to staging or local test page
        await page.goto('http://localhost/gallery-showcase/');

        // Assert widget container exists and is visible
        const widget = page.locator('.dokkan-gallery-widget');
        await expect(widget).toBeVisible();

        // Click first artwork card
        const firstCard = widget.locator('.dokkan-artwork-card').first();
        await firstCard.click();

        // Assert modal overlay opens
        const modal = page.locator('.dokkan-lightbox-overlay');
        await expect(modal).toBeVisible();

        // Press Escape key and verify modal closes (Keyboard a11y test)
        await page.keyboard.press('Escape');
        await expect(modal).not.toBeVisible();
    });
});
```
