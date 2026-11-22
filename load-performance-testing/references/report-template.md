# Project Performance & Load Test Report Template

Use this standardized structure when documenting and delivering benchmark findings:

```markdown
# Project Performance & Load Test Report

## 1. Executive Summary & Test Environment
- **Project Name:** [Repository / Project Name]
- **Target URL & Component:** [e.g. Plugin v1.2.3, Production Mirror URL]
- **Date & Execution Window:** [YYYY-MM-DD HH:MM UTC]
- **Environment:** [Local (Laragon) / Isolated Staging] (Production is strictly PROHIBITED)
- **Hosting Architecture:** [Windows Laragon / Linux PHP-FPM / LiteSpeed LSAPI / Shared / Dedicated]
- **Target Server Specs:** [CPU cores, RAM, PHP version, Worker Pool limit, Web Server, MySQL/MariaDB version]
- **Object Cache:** [None / Redis / Memcached / NOT AVAILABLE]

---

## 2. Test Configuration & Workload Profile
- **Tooling Engine:** [k6 v0.49.0 / Playwright v1.42 / Lighthouse]
- **Test Methodology:** [Smoke Test / Baseline Test / Load Test / Stress Test / Spike Test / Soak Test]
- **Run Identifier (Run-ID):** `k6lt-770e46ee-eb0d-4e42-8930-38b87242a2b0`
- **Workload Parameters:**
  - Peak Concurrent Virtual Users (VU): [e.g. 100 VUs]
  - Ramp-Up Duration: [e.g. 5 minutes across 5 stages]
  - Steady-State Hold Duration: [e.g. 5 minutes]
  - Ramp-Down Duration: [e.g. 1 minute]
  - Configured Think Time: [e.g. 2.0s – 4.0s uniform sleep per iteration]

---

## 3. Quantitative Results & Telemetry

### A. Per-Endpoint Performance Breakdown

| Target Endpoint / Scenario | Total Requests | Sustained RPS | Throughput (KB/s) | Min (ms) | P50 (ms) | P95 (ms) | P99 (ms) | Max (ms) | Error Rate (%) |
|---|---|---|---|---|---|---|---|---|---|
| `GET /` (Homepage Cached) | 12,450 | 41.5 | 820 | 45 | 62 | 110 | 185 | 320 | 0.0% |
| `GET /artworks/?artist=12` | 6,210 | 20.7 | 450 | 180 | 260 | 680 | 1,240 | 2,100 | 0.0% |
| `POST /?wc-ajax=add_to_cart` | 3,105 | 10.3 | 95 | 210 | 310 | 850 | 1,480 | 2,900 | 0.0% |
| `POST /checkout/order-mock` | 1,550 | 5.1 | 42 | 420 | 680 | 1,920 | 3,450 | 5,100 | 0.1% |

### B. Infrastructure Telemetry (Target Server vs. Test Runner)

| Monitored Metric | Target Server | Test Runner Machine (k6 Host) | Observation Notes |
|---|---|---|---|
| **Peak CPU Utilization** | 68.5% | 22.4% | Runner remained healthy (< 70% threshold) |
| **Peak RAM Utilization** | 3.2 GB / 8.0 GB | 180 MB | No memory exhaustion observed |
| **Active PHP Workers** | 24 / 32 max pool | NOT APPLICABLE | 75% pool utilization at 100 VU |
| **Active DB Threads** | 18 running | NOT APPLICABLE | Normal thread pool |
| **Slow Queries (> 1s)** | 3 queries logged | NOT APPLICABLE | Unindexed postmeta lookup |
| **Object Cache Hit Ratio** | 89.2% | NOT APPLICABLE | Redis active |

---

## 4. Test Data Cleanup Status
- **Journal / Manifest Path:** `logs/manifest.json`
- **Lifecycle Status:** `CLEANUP_COMPLETED`
- **Total Entities Created:** 100 test users, 100 mock orders
- **Total Entities Purged:** 200 entities safely deleted by Run-ID
- **Leftover Entities:** 0 (Zero orphan test records remaining)

---

## 5. Identified Bottlenecks & Findings

### Bottleneck [B-01]: [Concise Title, e.g. Catalog Filter Latency Degradation]
- **Severity:** [Critical / High / Medium / Low]
- **Target Component:** `GET /artworks/?artist=12&price_max=5000`
- **Observed Degradation:** P95 latency increased from 260ms at 25 VU to 1,850ms at 75 VU.
- **Telemetry Evidence:** Query Monitor captured a 1.2s query on `wp_postmeta` performing full table scan without composite index.
- **Recommended Remediation:** Add composite index on `(post_id, meta_key)` or store artist ID in a dedicated taxonomy rather than raw postmeta.
- **Retest Status:** [PENDING / VERIFIED]

---

## 6. Strategic Conclusions & Verdict

### Executive Verdict: [PASS / PASS WITH CONSTRAINT / FAIL / NOT TESTED / BLOCKED]
- **PASS:** Meets all project SLA targets with sustained stability and error rate < agreed threshold under target load.
- **PASS WITH CONSTRAINT:** Stable up to a verified traffic ceiling; requires specific optimizations before scaling further.
- **FAIL:** Exceeds latency SLA or produces 5xx errors under target workload.
- **BLOCKED:** Test could not be executed due to environmental limitations or lack of safety monitoring.

### Capacity Determination:
1. **Verified Safe Operational Capacity:** [e.g. 60 concurrent active users / 35 sustained RPS with P95 < 800ms]
2. **System Saturation Point:** [e.g. Degradation begins at 75 VUs due to PHP worker queueing]
3. **Primary System Bottleneck:** [e.g. Uncached dynamic postmeta query]
4. **Immediate High-Impact Optimization:** [List top remediation action]
5. **Launch Readiness:** [READY / NOT READY — state justification]
```
