# k6 Modular Architecture, Proxy Pinning & Crash-Resilient Cleanup

Architectural patterns for implementing production-safe, modular load testing scripts with k6, reverse proxy connection pinning, and deterministic data cleanup.

## Table of Contents
- [1. Engine Constraints & Execution Model](#1-engine-constraints--execution-model)
- [2. Directory & Module Layout](#2-directory--module-layout)
- [3. Pre-Test Manifest & Run-ID Generation](#3-pre-test-manifest--run-id-generation)
- [4. Dual-Layer Network Isolation & Reverse Proxy Pinning](#4-dual-layer-network-isolation--reverse-proxy-pinning)
- [5. Concrete Dynamic Abort Thresholds & Telemetry](#5-concrete-dynamic-abort-thresholds--telemetry)
- [6. Standalone, Crash-Resilient Cleanup Routine](#6-standalone-crash-resilient-cleanup-routine)
- [7. Session & Nonce Extraction Pattern in k6](#7-session--nonce-extraction-pattern-in-k6)

---

## 1. Engine Constraints & Execution Model

1. **Filesystem Sandbox:** In standard k6 (Goja runtime), Virtual Users (VUs) execute in an isolated runtime and cannot perform arbitrary local file write operations during iterations. Built-in `open()` is restricted strictly to the init context for read-only fixture loading.
2. **Supported Telemetry Output:** All runtime metrics and execution traces must be written via official mechanisms:
   - CLI standard output streaming: `--out json=<file.json>`
   - Summary export: `handleSummary(data)`
   - External Runner orchestrator logging.
3. **Execution Separation:** Playwright handles client-side rendering, hydration, and UI checks. k6 handles high-concurrency HTTP/HTTPS load generation.

---

## 2. Directory & Module Layout

```text
k6-benchmarks/
├── runner.ps1                  # External Runner orchestrator (manifest generation & abort monitor)
├── scenarios/
│   ├── visitor-journey.js      # Anonymous catalog and search scenario
│   ├── auth-user-journey.js    # Logged-in profile and dynamic REST scenario
│   └── woocommerce-cart.js     # Add-to-cart, checkout, and mock payment scenario
├── modules/
│   ├── session-manager.js      # Cookie jars, login routines, Nonce extraction
│   ├── assertions.js           # Status code, payload, and response time checks
│   └── redirect-guard.js       # Explicit redirect validation (maxRedirects: 0)
├── cleanup/
│   └── cleanup-runner.php      # Standalone, idempotent teardown script reading manifest
└── logs/
    ├── manifest.json           # Pre-test run manifest written BEFORE first request
    └── proxy-audit.log         # Connection-pinned socket audit log from local proxy
```

---

## 3. Pre-Test Manifest & Run-ID Generation

1. **Deterministic Run-ID:** The Run-ID is generated exclusively by the external Runner prior to test launch:
   ```powershell
   $RUN_ID = 'k6lt-' + [guid]::NewGuid().ToString()
   ```
   Passed into k6 via environment variable: `-e RUN_ID=$RUN_ID`. Never use `Date.now()`.
2. **Pre-Test Disk Manifest:** The Runner creates `manifest.json` on disk **BEFORE** sending the first request:
   ```json
   {
     "run_id": "k6lt-770e46ee-eb0d-4e42-8930-38b87242a2b0",
     "target_host": "staging.example.local",
     "start_time_utc": "2026-11-09T01:00:00Z",
     "vu_count": 10,
     "iterations_per_vu": 5,
     "total_planned_iterations": 50,
     "max_allowed_retries": 5,
     "logical_caps": {
       "orders": 55,
       "action_scheduler": 110,
       "users": 10
     },
     "absolute_caps": {
       "orders": 60,
       "action_scheduler": 120,
       "users": 15
     }
   }
   ```

---

## 4. Dual-Layer Network Isolation & Reverse Proxy Pinning

Load generators must be strictly isolated to prevent accidental production traffic:

1. **Layer 1 — k6 Process Isolation:**
   - `k6.exe` executes under a dedicated unprivileged user account (`k6_runner_user`).
   - Outbound Windows Firewall rules restrict `k6_runner_user` strictly to loopback proxy `127.0.0.1:<proxy_port>`. All direct external outbound access is blocked.
2. **Layer 2 — Proxy Connection-Level IP Pinning:**
   - The local proxy resolves DNS and pins outbound sockets directly to approved destination IP addresses.
   - Validates TLS SNI and server certificate against `<target_host>`.
3. **Deterministic Redirect Handling:**
   - Set `maxRedirects: 0` in k6 script options.
   - 3xx redirects are returned to the script as-is; `Location` header is verified against allowlist before issuing a new request through the proxy.

---

## 5. Concrete Dynamic Abort Thresholds & Telemetry

| Monitored Metric | Warning Threshold | Abort Threshold | Sustained Duration & Sample Rule | Metric Source & Polling | Action on Warning / Abort |
|---|---|---|---|---|---|
| **HTTP 5xx Rate** | $> 1\%$ | $> 5\%$ | Rolling 30-sec window (min 100 requests) | k6 metrics stream (1s polling) | **Warn:** Alert.<br>**Abort:** Immediate Abort. |
| **P95 Latency** | $> 1500\text{ ms}$ | $> 3000\text{ ms}$ | Rolling 30-sec window (min 50 requests) | k6 metrics stream (1s polling) | **Warn:** Alert.<br>**Abort:** Graceful Ramp-Down ($> 10$s). |
| **Target Server CPU** | $> 75\%$ | $> 85\%$ | $> 5$ consecutive seconds | Authenticated OS telemetry (1s polling) | **Warn:** Alert.<br>**Abort:** Immediate Abort. |
| **Target Server RAM** | $> 80\%$ | $> 90\%$ | $> 5$ consecutive seconds | Authenticated OS telemetry (1s polling) | **Warn:** Alert.<br>**Abort:** Immediate Abort. |
| **MySQL Connections** | $> 60\%$ | $> 80\%$ of `max_connections` | $> 3$ consecutive checks | MySQL `Threads_connected` (1s polling) | **Warn:** Alert.<br>**Abort:** Immediate Abort. |
| **Runner CPU** | $> 60\%$ | $> 70\%$ | $> 5$ consecutive seconds | Local Runner telemetry (1s polling) | **Abort:** Abort active test & Invalidate benchmark. |

### Controlled Shutdown Semantics:
- **Graceful Ramp-Down:** Script sends `SIGINT` (Ctrl+C event) triggering k6's built-in graceful stop (`gracefulStop: '10s'`). k6 stops scheduling new iterations and allows in-flight requests up to 10 seconds to finish. Timeout: 15s.
- **Immediate Abort:** Executes forceful termination (`taskkill /F /PID <pid>`).

---

## 6. Standalone, Crash-Resilient Cleanup Routine

The cleanup routine enforces manifest cap bounds and exact `_k6lt_run_id` ownership via WooCommerce CRUD and WordPress APIs before purging entities:

```php
// Standalone cleanup worker pattern (requires explicit authorization & staging environment)
$manifest = json_decode( file_get_contents( $manifest_path ), true );
$run_id   = $manifest['run_id'] ?? '';

if ( ! preg_match( '/^k6lt-[0-9a-fA-F-]{36}$/', $run_id ) ) {
    exit( 1 ); // Abort on invalid Run-ID
}

// 1. Bounded HPOS Order Cleanup
$orders = wc_get_orders( array(
    'limit'        => $manifest['absolute_caps']['orders'] + 1,
    'meta_key'     => '_k6lt_run_id',
    'meta_value'   => $run_id,
    'meta_compare' => '=',
) );

if ( count( $orders ) > $manifest['logical_caps']['orders'] ) {
    error_log( "Cleanup aborted: matched orders exceed logical cap for {$run_id}." );
    exit( 1 );
}

foreach ( $orders as $order ) {
    if ( $order->get_meta( '_k6lt_run_id' ) === $run_id ) {
        $order->delete( true ); // HPOS-compatible permanent delete
    }
}

// 2. Synthetic Users, Coupons & Action Scheduler Tasks (tagged by Run-ID)
// - Users: get_users( [ 'meta_key' => '_k6lt_run_id', 'meta_value' => $run_id ] ) -> wp_delete_user()
// - Coupons: wc_get_coupon_id_by_code( 'K6LT_' . $run_id ) -> ( new WC_Coupon( $id ) )->delete( true )
// - Action Scheduler: ActionScheduler_Store::instance()->cancel_action( $action_id )
// - Analytics & Lookup Tables: Restore pre-test DB+FS snapshot to revert aggregated wc_order_stats cleanly.
```

---

## 7. Session & Nonce Extraction Pattern in k6

```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';
import { parseHTML } from 'k6/html';

export const options = {
    maxRedirects: 0, // Deterministic redirect handling
    scenarios: {
        staged_load: {
            executor: 'ramping-vus',
            startVUs: 1,
            stages: [
                { duration: '1m', target: 10 },
                { duration: '2m', target: 10 },
                { duration: '30s', target: 0 },
            ],
            gracefulRampDown: '10s',
            gracefulStop: '10s',
        },
    },
    thresholds: {
        http_req_failed: ['rate<0.01'],
        http_req_duration: ['p(95)<1500', 'p(99)<3000'],
    },
};

export default function () {
    const runId = __ENV.RUN_ID || '';
    const res = http.get('http://staging.example.local/contact-page/');
    check(res, { 'status is 200': (r) => r.status === 200 });

    const doc = parseHTML(res.body);
    const nonce = doc.find('input[name="prefix_nonce"]').attr('value');

    sleep(2);

    const payload = {
        action: 'prefix_submit_form',
        prefix_nonce: nonce,
        run_id: runId,
        email: 'test_vu_' + __VU + '@benchmark.test',
        message: 'Benchmark load entry'
    };

    const postRes = http.post('http://staging.example.local/wp-admin/admin-ajax.php', payload);
    check(postRes, {
        'submission accepted': (r) => r.status === 200 && r.body.includes('"success":true')
    });
}
```
