# Load Test Types & Step-by-Step Execution Runbook

A guide for executing the 6 load test methodologies with realistic stepped concurrency.

---

## 1. Stepped Concurrency Profile (100 Virtual Users Target)

When executing a standard **Load Test** targeting 100 Virtual Users, never jump from 0 to 100 instantly. Concurrency must be stepped gradually across 5 distinct phases to pinpoint when and where degradation begins:

| Phase | Virtual Users (VU) | Suggested Duration | Objective | Key Observation |
|---|---:|---:|---|---|
| **Baseline** | 1 VU | 2 minutes | Establish best-case cold and warm response baselines | Minimum latency, baseline memory |
| **Stage 1** | 10 VUs | 3 minutes | Simulate light everyday visitor traffic | Edge cache hit ratios, worker stability |
| **Stage 2** | 25 VUs | 3 minutes | Introduce moderate concurrency | P50 latency drift, database query queue |
| **Stage 3** | 50 VUs | 5 minutes | Evaluate system under substantial concurrent load | P95 latency distribution, server CPU usage |
| **Stage 4** | 75 VUs | 5 minutes | Stress pool boundaries (PHP workers / LSAPI processes) | Worker saturation, active connections |
| **Stage 5** | **100 VUs** | **5 minutes** | **Target Capacity Verification** | **P99 latency, Throughput (RPS), Error Rate** |

---

## 2. Realistic User Personas (No Trivial GET Loops)

A valid benchmark must simulate real human interactions across diverse application paths:

### Persona A: Anonymous Visitor (Cache & Read Paths)
- Visits landing page (`GET /`).
- Sleeps 2–4 seconds (Think Time).
- Navigates to archive/catalog page (`GET /gallery/artworks/` or `/shop/`).
- Performs search or filter operation (`GET /?s=term` or `GET /catalog/?category=12`).
- Views single item or artwork detail page.

### Persona B: Authenticated User (Dynamic Session Paths)
- Authenticates via login endpoint (receives session cookie).
- Accesses account dashboard or restricted user profile.
- Fetches personalized content via authenticated REST endpoint (`GET /wp-json/prefix/v1/profile`).
- Modifies profile field or saves preference (POST with valid Nonce).

### Persona C: Interactive Form Submitter (Write & Transaction Paths)
- Fetches form page (extracts fresh CSRF nonce).
- Submits contact form or leaves comment.
- Validates response message and database insertion.

### Persona D: WooCommerce Shopper (eCommerce Transaction Flow)
- Browses product catalog.
- Adds product to cart (`POST /?wc-ajax=add_to_cart`).
- Views cart and recalculates totals.
- Proceeds to checkout (Mock / Sandbox gateway payment submission).
- Verifies order received confirmation screen.

---

## 3. Pre-Test Project Surface Mapping

Before executing any benchmark, document the target endpoints in this structure:

```text
Target Mapping:
1. Endpoint: GET /
   - Auth: None | Nonce: None | Cacheable: Yes | Type: Read
2. Endpoint: GET /artworks/?artist=5&price_max=1000
   - Auth: None | Nonce: None | Cacheable: Partial | Type: Dynamic Query (Postmeta)
3. Endpoint: POST /?wc-ajax=add_to_cart
   - Auth: Session Cookie | Nonce: Required | Cacheable: No | Type: Write (WooCommerce Session)
```

Never test arbitrary endpoints without verifying whether they perform write actions, trigger external services, or alter production state.
