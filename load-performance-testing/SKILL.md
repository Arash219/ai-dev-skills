---
name: load-performance-testing
description: Comprehensive performance, load, stress, and spike testing guidelines for web projects, APIs, and WordPress/WooCommerce plugins. Covers 6 test methodologies (Smoke, Baseline, Load, Stress, Spike, Soak), VU concurrency vs throughput calculations, k6 modular architecture, test data isolation, crash-resilient cleanup journals, server telemetry monitoring, and formal benchmark reporting. Use when planning, executing, or analyzing load and performance tests.
---

# Load & Performance Testing Guidelines

A rigorous engineering protocol for conducting performance, capacity, and load benchmarks across web applications, REST/AJAX endpoints, and eCommerce systems.

---

## 1. When to Execute (Triggers)

Full load testing should **NOT** be executed routinely during standard everyday development tasks. Execute full test cycles only under these specific triggers:

1. **Prior to initial public launch** or major version release of an application, store, or portal.
2. **Prior to or immediately following major architectural, database, or infrastructure overhaul**.
3. **Following major modifications to caching, heavy search/filter queries, or asset pipelines**.
4. **Upon explicit request from the project owner**.

> **Everyday Development Tasks:** Measure only the specific isolated component touched (e.g. single query execution time, memory usage via Query Monitor, or bundled CSS/JS file size). Do not run full multi-user load benchmarks unasked.

---

## 2. Concurrency Fundamentals: Virtual Users vs. Concurrent Requests

A **Virtual User (VU)** is an independent execution thread that loops through a user journey scenario. 

- **VU is NOT equal to Concurrent In-Flight Requests:**
  Because real users pause to read, interact, and scroll (**Think Time** / `sleep()`), a pool of 100 Virtual Users does **NOT** generate 100 simultaneous requests hitting the web server in the exact same millisecond.
- **Iteration Cycle Calculation ($T_{\text{cycle}}$):**
  $$T_{\text{cycle}} = \sum T_{\text{response}} + T_{\text{think}}$$
  If a scenario executes $N$ requests per iteration, the estimated sustained throughput is:
  $$\text{Estimated RPS} \approx \frac{\text{VU} \times N}{T_{\text{cycle}}}$$
- **Empirical Measurement Principle:**
  Formulas and estimations provide rough planning baselines only. **Actual RPS, Throughput (KB/s), and response times (P50, P95, P99) must be extracted directly from the engine telemetry output (e.g. k6 summary reports), never fabricated or guessed.**

---

## 3. Six Core Test Methodologies

Every performance evaluation must be classified into one of six distinct testing disciplines:

| Test Type | Primary Objective | Concurrency Profile | Key Metric Focus |
|---|---|---|---|
| **1. Smoke Test** | Verify script integrity, nonces, and end-to-end connectivity | Minimal (1–2 VUs, 1–2 minutes) | Zero 4xx/5xx errors, valid assertion checks |
| **2. Baseline Test** | Measure best-case latency under completely isolated conditions | Single user (1 VU, 2–3 minutes) | P50 response time, database query execution times |
| **3. Load Test** | Evaluate system stability under expected peak business traffic | Gradual ramp to target capacity (e.g. 100 VUs) | P95/P99 latency stability, sustained RPS |
| **4. Stress Test** | Determine system breaking point and saturation behavior | Incremental scaling past target capacity | Saturation ceiling, worker exhaustion, error cliff |
| **5. Spike Test** | Evaluate survival and recovery during sudden surges | Immediate 0 to peak jump in seconds | MTTR (Mean Time to Recovery), edge cache resilience |
| **6. Soak Test** | Identify memory leaks, connection exhaustion, and disk creep | Moderate steady load over extended duration | Linear RAM growth, MySQL sleeping connections |

Detailed execution runbook: See Section 8 for load test runbook reference.

---

## 4. Safety Safeguards, Shared Hosting & Live Service Protection

- **Default Environments:** Local development (e.g. Laragon) or an isolated, disposable Staging environment mirroring production configurations.
- **Production Testing Strictly Prohibited (`NO_OP_ON_PRODUCTION`):** Never execute load, stress, spike, or soak tests against a live production website or production database.
- **Maintenance Page Fallacy:** Never assume putting a site behind a WordPress maintenance page isolates it; database connections, PHP workers, cron/Action Scheduler queues, and shared hosting LVE limits remain shared and vulnerable.
- **External Side Effects Cannot Be Rolled Back by DB Restore:** Database snapshots or CRUD deletes never unsend emails/SMS, undo outbound webhooks, or reverse live payment gateway captures. Outbound network calls must be blocked at the firewall/proxy and short-circuited in code (`pre_wp_mail`, mock gateways) prior to testing.
- **Shared Hosting Restrictions:** On shared hosting environments with CloudLinux LVE limits (Entry Processes, CPU %, I/O throttling), excessive concurrency can trigger account suspension or degrade neighboring sites. **Stress and Spike tests are strictly BLOCKED on shared hosting without dedicated infrastructure.**
- **Prerequisite Monitoring Rule:** If live server resource telemetry (CPU, RAM, or worker status) is not accessible, aggressive Stress and Spike tests must **NOT** be executed.
- **Network Isolation Gate:** Keep real network load execution `BLOCKED` until dual-layer network isolation (loopback proxy IP pinning) and staging authorization are independently verified.

---

## 5. Test Data Isolation, WooCommerce Coverage & Crash-Resilient Cleanup

1. **Strict Data Isolation:** Test data must never overwrite, collide with, or leak into real customer or production records.
2. **Deterministic Run-ID Format:** Every test run must receive a deterministic UUID v4 Run-ID generated exclusively by the external runner prior to launch (e.g. `k6lt-<uuid>`; never `Date.now()`). Every created user, post, order, coupon, or form submission must embed `_k6lt_run_id` metadata.
3. **Pre-Test Disk Manifest:** The external runner writes `logs/manifest.json` **BEFORE** sending the first HTTP request, recording `run_id`, `target_host`, `total_planned_iterations`, `max_allowed_retries`, `logical_caps`, and `absolute_caps`.
4. **Mock & Sandbox Transactions:** Order creation and payment gateways must run in sandbox or mock mode. Never trigger live payment charges, SMS dispatch, customer emails, or expensive metered third-party APIs.
5. **Formal Lifecycle States:** Every test run tracks its progression in the manifest/journal:
   `STARTED` $\to$ `COMPLETED` / `INTERRUPTED` $\to$ `CLEANUP_PENDING` $\to$ `CLEANUP_COMPLETED` / `CLEANUP_FAILED`
6. **Cleanup Ownership & Authorization Gate:** Never execute cleanup without (a) verifying exact `_k6lt_run_id` ownership on every target record, (b) confirming matched record counts do not exceed manifest `logical_caps` / `absolute_caps`, and (c) obtaining explicit authorization. Never execute blind `TRUNCATE` or unconstrained `DELETE` statements.
7. **WooCommerce 10-Domain Isolation & 5-Step Recovery:**
   - **Transactional & Entity Domains:** Products/Inventory (revert stock or CRUD delete), Orders (HPOS-compatible `wc_get_order()->delete(true)`), Customers (`wp_delete_user()`), Coupons (`WC_Coupon`), Cart/Checkout sessions, Payments (mock gateway only), Webhooks (outbound firewall block + delivery log purge), Emails (`pre_wp_mail` short-circuit), and Action Scheduler (`ActionScheduler_Store::instance()->cancel_action()`).
   - **Analytics & Lookup Tables:** CRUD deletes do not cleanly revert aggregated WooCommerce Analytics (`wc_order_stats`) or lookup tables. Follow the 5-step recovery sequence: pre-test DB+FS snapshot $\to$ execute test $\to$ bounded Run-ID cleanup $\to$ authoritative DB+FS snapshot restoration $\to$ post-restoration checksum verification.

Detailed k6 architecture and cleanup routines: See Section 8 for k6 modular architecture reference.

---

## 6. Tooling Matrix

| Tool | Role & Scope | When to Select |
|---|---|---|
| **k6** | Primary HTTP/HTTPS load generation engine | First choice for concurrent load, throughput, latency profiling, and API benchmarking |
| **Playwright** | E2E browser automation & interactive rendering | Evaluating client-side JavaScript hydration, Elementor widget interactions, and DOM responsiveness |
| **Lighthouse** | Core Web Vitals & asset payload budgeting | Auditing LCP, CLS, INP, and unminified payloads on cached pages |
| **Query Monitor** | WordPress runtime profiling | Profiling query counts, slow queries, object cache hit ratios, and hook runtimes |

---

## 7. Dynamic Abort Conditions

Do not enforce arbitrary, fixed abort percentages across all projects. Abort criteria must be defined prior to execution, tailored to the project's hosting capacity:

- **HTTP 5xx Spikes:** Stop immediately if 5xx errors exceed the agreed project tolerance threshold.
- **Resource Saturation:** Stop immediately if server CPU or RAM exceeds safety ceilings (or if hosting entry process limits are reached).
- **Database Starvation:** Stop immediately if database connections exhaust pool limits (`Too many connections`) or queries dead-lock.

---

## 8. Deep Reference Index

- [references/load-test-types-and-runbook.md](./references/load-test-types-and-runbook.md) - When to read: consult for the 6 load testing methodologies (Smoke, Baseline, Load, Stress, Spike, Soak) and scenario parameters.
- [references/k6-modular-architecture.md](./references/k6-modular-architecture.md) - When to read: consult for k6 script structure, reverse proxy connection pinning, and WooCommerce test data cleanup runbooks.
- [references/server-telemetry-monitoring.md](./references/server-telemetry-monitoring.md) - When to read: consult for real-time target server CPU/RAM/MySQL connection telemetry collection commands.
- [references/report-template.md](./references/report-template.md) - When to read: consult for the formal load test benchmark report deliverable structure.
