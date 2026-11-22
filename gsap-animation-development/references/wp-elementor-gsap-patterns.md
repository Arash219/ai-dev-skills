# WordPress, Elementor & ScrollTrigger GSAP v3 Patterns

Copy-ready patterns for implementing GSAP v3 and ScrollTrigger in WordPress plugins, Elementor widgets, Tailwind CSS v4 builds, and Persian/RTL layouts.

## Table of Contents
- [1. WordPress Asset Registration & Elementor Widget Dependencies (PHP)](#1-wordpress-asset-registration--elementor-widget-dependencies-php)
- [2. Elementor Frontend & Editor Lifecycle with `gsap.context()` & `gsap.matchMedia()` (JS)](#2-elementor-frontend--editor-lifecycle-with-gsapcontext--gsapmatchmedia-js)
- [3. ScrollTrigger Patterns: Batch Grid & RTL-Aware Horizontal Pin Scroll](#3-scrolltrigger-patterns-batch-grid--rtl-aware-horizontal-pin-scroll)
- [4. Advanced Reveal & High-Frequency Hover Patterns](#4-advanced-reveal--high-frequency-hover-patterns)
- [5. Debugging & Refresh Diagnostics](#5-debugging--refresh-diagnostics)

---

## 1. WordPress Asset Registration & Elementor Widget Dependencies (PHP)

Register self-hosted GSAP dist files centrally on `wp_enqueue_scripts` and `elementor/frontend/after_register_scripts` (never enqueue site-wide unless required globally). Guard canonical handles so sibling plugins or themes do not load duplicate GSAP runtimes.

```php
<?php
if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

/**
 * Register shared GSAP handles and widget motion script once.
 *
 * Hook to both `wp_enqueue_scripts` (non-Elementor templates/shortcodes)
 * and `elementor/frontend/after_register_scripts` (Elementor editor & frontend).
 */
function prefix_register_gsap_assets() {
	$gsap_version = '3.12.5'; // Match the self-hosted vendor dist version.
	$vendor_url   = PREFIX_PLUGIN_URL . 'assets/vendor/gsap/';
	$script_args  = array(
		'in_footer' => true,
		'strategy'  => 'defer',
	);

	// 1. Canonical GSAP core handle (avoids duplicate GSAP instances across plugins).
	if ( ! wp_script_is( 'gsap', 'registered' ) ) {
		wp_register_script(
			'gsap',
			$vendor_url . 'gsap.min.js',
			array(),
			$gsap_version,
			$script_args
		);
	}

	// 2. Canonical ScrollTrigger plugin handle depending on `gsap`.
	if ( ! wp_script_is( 'gsap-scrolltrigger', 'registered' ) ) {
		wp_register_script(
			'gsap-scrolltrigger',
			$vendor_url . 'ScrollTrigger.min.js',
			array( 'gsap' ),
			$gsap_version,
			$script_args
		);
	}

	// 3. Feature/widget script registered with plugin version for cache busting.
	wp_register_script(
		'prefix-motion-showcase',
		PREFIX_PLUGIN_URL . 'assets/js/motion-showcase.js',
		array( 'gsap', 'gsap-scrolltrigger' ),
		PREFIX_VERSION,
		$script_args
	);
}
add_action( 'wp_enqueue_scripts', 'prefix_register_gsap_assets', 5 );
add_action( 'elementor/frontend/after_register_scripts', 'prefix_register_gsap_assets', 5 );
```

### Elementor Widget Declaration & Safe Control Output

```php
<?php
if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

class Prefix_Motion_Showcase_Widget extends \Elementor\Widget_Base {

	public function get_name() {
		return 'prefix-motion-showcase';
	}

	public function get_script_depends() {
		// Elementor loads these handles only when this widget renders on the page.
		return array( 'prefix-motion-showcase' );
	}

	protected function register_controls() {
		$this->start_controls_section(
			'section_motion',
			array(
				'label' => esc_html__( 'Motion Settings', 'prefix-textdomain' ),
				'tab'   => \Elementor\Controls_Manager::TAB_CONTENT,
			)
		);

		$this->add_control(
			'enable_animation',
			array(
				'label'        => esc_html__( 'Enable GSAP Animation', 'prefix-textdomain' ),
				'type'         => \Elementor\Controls_Manager::SWITCHER,
				'label_on'     => esc_html__( 'Yes', 'prefix-textdomain' ),
				'label_off'    => esc_html__( 'No', 'prefix-textdomain' ),
				'return_value' => 'yes',
				'default'      => 'yes',
			)
		);

		$this->end_controls_section();
	}

	protected function render() {
		$settings         = $this->get_settings_for_display();
		$animation_active = ( isset( $settings['enable_animation'] ) && 'yes' === $settings['enable_animation'] ) ? 'yes' : 'no';
		?>
		<div class="prefix-motion-showcase" data-gsap-enabled="<?php echo esc_attr( $animation_active ); ?>">
			<!-- Widget markup; never force opacity: 0 in static CSS without a JS-ready guard -->
		</div>
		<?php
	}
}
```

---

## 2. Elementor Frontend & Editor Lifecycle with `gsap.context()` & `gsap.matchMedia()` (JS)

Handles multiple instances on the same page, live control re-renders inside Elementor Editor (`frontend/element_ready/<widget>.default`), non-Elementor standalone pages, and mandatory `prefers-reduced-motion` compliance.

```javascript
(function () {
    'use strict';

    const WIDGET_NAME = 'prefix-motion-showcase';

    function initShowcaseMotion(scopeEl) {
        if (!scopeEl || typeof window.gsap === 'undefined') {
            return;
        }

        const root = scopeEl.matches('.prefix-motion-showcase')
            ? scopeEl
            : scopeEl.querySelector('.prefix-motion-showcase');

        if (!root || root.dataset.gsapEnabled !== 'yes') {
            return;
        }

        if (typeof window.ScrollTrigger !== 'undefined') {
            window.gsap.registerPlugin(window.ScrollTrigger);
        }

        // Prevent duplicate timelines/pin-spacers when Elementor Editor re-renders the widget.
        if (root._gsapMm) {
            root._gsapMm.revert();
            root._gsapMm = null;
        }

        const items = window.gsap.utils.toArray('.prefix-motion-item', root);
        if (!items.length) {
            return;
        }

        // Passing `root` to gsap.matchMedia(root) scopes selector text and auto-creates a revertible context.
        const mm = window.gsap.matchMedia(root);
        root._gsapMm = mm;

        mm.add(
            {
                isDesktop: '(min-width: 1024px) and (prefers-reduced-motion: no-preference)',
                isMobile: '(max-width: 1023px) and (prefers-reduced-motion: no-preference)',
                reduceMotion: '(prefers-reduced-motion: reduce)'
            },
            (context) => {
                const { isDesktop, isMobile, reduceMotion } = context.conditions;

                if (reduceMotion) {
                    // Immediately ensure full visibility without spatial motion.
                    window.gsap.set(items, { autoAlpha: 1, clearProps: 'transform' });
                    return;
                }

                window.gsap.from('.prefix-motion-item', {
                    autoAlpha: 0,
                    y: isDesktop ? 36 : 20,
                    duration: isDesktop ? 0.7 : 0.45,
                    stagger: isMobile ? 0.05 : 0.09,
                    ease: 'power3.out',
                    clearProps: 'transform',
                    scrollTrigger: {
                        trigger: root,
                        start: 'top 82%',
                        once: true
                    }
                });
            }
        );
    }

    // Elementor Editor & Frontend hook (handles dynamic re-renders without relying on global `$`).
    window.addEventListener('elementor/frontend/init', function () {
        if (!window.elementorFrontend || !window.elementorFrontend.hooks) {
            return;
        }

        window.elementorFrontend.hooks.addAction(
            'frontend/element_ready/' + WIDGET_NAME + '.default',
            function ($scope) {
                const scopeEl = $scope && $scope[0] ? $scope[0] : $scope;
                initShowcaseMotion(scopeEl);
            }
        );
    });

    // Fallback for standalone WordPress templates/shortcodes outside Elementor.
    document.addEventListener('DOMContentLoaded', function () {
        if (window.elementorFrontend) {
            return;
        }
        document.querySelectorAll('.prefix-motion-showcase').forEach(initShowcaseMotion);
    });
})();
```

---

## 3. ScrollTrigger Patterns: Batch Grid & RTL-Aware Horizontal Pin Scroll

### Pattern A: `ScrollTrigger.batch()` for Repeating Grids (WooCommerce / Archives)

Use `ScrollTrigger.batch()` instead of attaching individual ScrollTriggers to dozens of cards. Do **not** pass `scrub`, `pin`, `toggleActions`, or `invalidateOnRefresh` into the `batch()` config object; trigger tweens inside `onEnter`.

```javascript
function initCardGridBatch(root) {
    const cards = gsap.utils.toArray('.prefix-product-card', root);
    if (!cards.length) {
        return;
    }

    gsap.set(cards, { autoAlpha: 0, y: 24 });

    ScrollTrigger.batch(cards, {
        interval: 0.1,
        batchMax: 4,
        start: 'top 88%',
        once: true,
        onEnter: (batch) => {
            gsap.to(batch, {
                autoAlpha: 1,
                y: 0,
                duration: 0.55,
                stagger: 0.08,
                ease: 'power2.out',
                overwrite: 'auto',
                clearProps: 'transform'
            });
        }
    });
}
```

### Pattern B: RTL-Aware Horizontal Pinned Scroll Section

In RTL pages (`dir="rtl"`), horizontal flex tracks flow from right to left, so advancing through off-screen cards requires translating **positively** (`+distance`), whereas LTR translates **negatively** (`-distance`). Use `invalidateOnRefresh: true` with functional values so resize recalculates accurately.

```javascript
function initHorizontalTrack(root) {
    const viewport = root.querySelector('.prefix-h-viewport');
    const track = root.querySelector('.prefix-h-track');
    if (!viewport || !track) {
        return;
    }

    const isRtl =
        root.closest('[dir]')?.getAttribute('dir') === 'rtl' ||
        document.documentElement.dir === 'rtl' ||
        document.body.classList.contains('rtl');

    const getTravelDistance = () => {
        const overflow = Math.max(0, track.scrollWidth - viewport.clientWidth);
        return isRtl ? overflow : -overflow;
    };

    if (track.scrollWidth <= viewport.clientWidth) {
        return;
    }

    gsap.to(track, {
        x: getTravelDistance,
        ease: 'none',
        scrollTrigger: {
            trigger: viewport,
            pin: true,
            scrub: 1,
            anticipatePin: 1,
            start: 'top top',
            end: () => '+=' + Math.max(1, track.scrollWidth - viewport.clientWidth),
            invalidateOnRefresh: true
        }
    });
}
```

---

## 4. Advanced Reveal & High-Frequency Hover Patterns

### Persian-Safe Line/Word Masked Text Reveal

Never wrap individual Arabic/Persian characters in `<span>` tags (breaks glyph connections). Wrap lines or whole words inside `overflow: hidden` masks:

```javascript
function initLineReveal(root) {
    const lines = gsap.utils.toArray('.prefix-line-mask > .prefix-line-inner', root);
    if (!lines.length) {
        return;
    }

    gsap.from(lines, {
        yPercent: 105,
        autoAlpha: 0,
        duration: 0.75,
        stagger: 0.1,
        ease: 'power3.out',
        clearProps: 'transform',
        scrollTrigger: {
            trigger: root,
            start: 'top 85%',
            once: true
        }
    });
}
```

### Image Clip-Path & Counter-Scale Reveal

```javascript
function initImageReveal(frameEl) {
    const media = frameEl.querySelector('img');
    if (!media) {
        return;
    }

    const tl = gsap.timeline({
        scrollTrigger: {
            trigger: frameEl,
            start: 'top 82%',
            once: true
        }
    });

    tl.fromTo(
        frameEl,
        { clipPath: 'inset(0% 0% 100% 0%)' },
        { clipPath: 'inset(0% 0% 0% 0%)', duration: 0.85, ease: 'power3.inOut' }
    ).from(
        media,
        { scale: 1.14, duration: 1.05, ease: 'power3.out', clearProps: 'transform' },
        '<'
    );
}
```

### Magnetic / Pointer-Tracked Button (`gsap.quickTo`)

Use `gsap.quickTo()` only on pointer-capable devices (`(hover: hover) and (pointer: fine)`) inside `gsap.matchMedia()`, returning a cleanup function so DOM listeners detach automatically on `mm.revert()` or device change:

```javascript
function initMagneticButton(btn) {
    const mm = gsap.matchMedia();

    mm.add('(hover: hover) and (pointer: fine) and (prefers-reduced-motion: no-preference)', () => {
        const xTo = gsap.quickTo(btn, 'x', { duration: 0.35, ease: 'power3.out' });
        const yTo = gsap.quickTo(btn, 'y', { duration: 0.35, ease: 'power3.out' });

        const onMove = (e) => {
            const rect = btn.getBoundingClientRect();
            const relX = (e.clientX - rect.left - rect.width / 2) * 0.25;
            const relY = (e.clientY - rect.top - rect.height / 2) * 0.25;
            xTo(relX);
            yTo(relY);
        };

        const onLeave = () => {
            xTo(0);
            yTo(0);
        };

        btn.addEventListener('pointermove', onMove);
        btn.addEventListener('pointerleave', onLeave);

        // Runs automatically when mm.revert() executes or media query stops matching.
        return () => {
            btn.removeEventListener('pointermove', onMove);
            btn.removeEventListener('pointerleave', onLeave);
        };
    });

    return mm;
}
```

---

## 5. Debugging & Refresh Diagnostics

1. **Font & Dynamic Layout Refresh:** Refresh ScrollTrigger once web fonts settle or after a custom accordion/filter mutates document height:
   ```javascript
   if (document.fonts && document.fonts.ready) {
       document.fonts.ready.then(() => {
           if (window.ScrollTrigger) {
               window.ScrollTrigger.refresh();
           }
       });
   }
   ```
2. **Duplicate Instance Check (DevTools Console):**
   - Run `ScrollTrigger.getAll().length` before and after changing an Elementor widget control in the Editor. If the count increases on each control change, `mm.revert()` / `ctx.revert()` is missing or not stored on the widget root.
3. **Tailwind v4 Collision Audit:**
   - Inspect computed CSS on any GSAP-animated node: `transition-duration` must be `0s` and Tailwind `translate-*` / `scale-*` utility classes must not coexist with GSAP `x`/`y`/`scale` tweens on the same element.
