# Platform-Specific Server Telemetry & Monitoring Guide

Guidelines for capturing server-side metrics during load benchmarks across different hosting architectures.

---

## 1. Test Runner Host vs. Target Web Server Telemetry

When conducting benchmarks, the client machine generating load (k6 process) consumes CPU and memory.
- **Rule:** Telemetry reports must maintain separate observation tables for the **Test Runner Machine** and the **Target Web Server**.
- If the test runner's CPU hits 100%, k6 itself will artificially delay requests, generating false latency spikes. The test runner's CPU utilization must remain below 70% during valid benchmark runs.

---

## 2. Platform Telemetry Matrix

| Hosting Architecture | Available Metrics | Inspection Methodology | Fallback When Metric Missing |
|---|---|---|---|
| **Windows / Laragon** | CPU %, Local RAM, `php-cgi.exe` instances, MySQL threads | PowerShell counters / Task Manager | Record Unix worker metrics as `NOT APPLICABLE` |
| **Linux / PHP-FPM** | Active/Idle workers, listen queue, CPU, RAM, IO | PHP-FPM status page (`pm.status_path`), `systemd-cgtop` | Check `/var/log/php-fpm.log` for pool warnings |
| **LiteSpeed / LSAPI** | Active external app processes, LVE usage | LiteSpeed WebAdmin Console / cPanel Resource Usage | Record internal thread pools as `RESTRICTED` |
| **Shared Hosting** | Response times, Query Monitor stats, HTTP status | Application-level logging and Query Monitor plugin | System-level CPU/RAM recorded as `RESTRICTED` |
| **Dedicated / VPS** | Full kernel metrics, disk IOPS, network bandwidth | `htop`, `vmstat 1`, `iostat -xz 1`, `netstat` | N/A (Full metrics accessible) |

---

## 3. Platform-Specific Monitoring Commands

### A. Windows / Laragon Environment
In Windows PowerShell (run on local test machine):
```powershell
# Monitor php-cgi process count and memory consumption
Get-Process -Name "php-cgi", "mysqld", "httpd", "nginx" -ErrorAction SilentlyContinue |
    Select-Object ProcessName, Id, CPU, @{Name="WorkingSet_MB"; Expression={[math]::Round($_.WorkingSet / 1MB, 2)}}
```

### B. Linux / PHP-FPM Pool Monitoring
Query the PHP-FPM status page (e.g. `http://localhost/fpm-status?json`):
```bash
curl -s "http://127.0.0.1/fpm-status?json" | jq '{
    pool: .pool,
    active_processes: ."active processes",
    idle_processes: ."idle processes",
    listen_queue: ."listen queue",
    max_active_processes: ."max active processes"
}'
```
- **Alert Condition:** If `listen queue` > 0 or `active processes` reaches `pm.max_children`, the PHP-FPM worker pool is saturated and requests are queuing.

### C. MySQL / MariaDB Telemetry (All Environments)
Connect to MySQL CLI during test execution:
```sql
-- Check active database threads and slow queries
SHOW GLOBAL STATUS LIKE 'Threads_connected';
SHOW GLOBAL STATUS LIKE 'Threads_running';
SHOW GLOBAL STATUS LIKE 'Slow_queries';

-- Inspect running queries for lock contention
SHOW FULL PROCESSLIST;
```
- **Alert Condition:** If `Threads_connected` approaches `max_connections`, or multiple queries show `Locked` or `Waiting for table metadata lock`, database saturation is occurring.

### D. Object Cache Telemetry (Redis / Memcached)
*Only applicable if an object cache is installed; otherwise record as `NOT AVAILABLE`.*
```bash
redis-cli info stats | grep -E "instantaneous_ops_per_sec|keyspace_hits|keyspace_misses"
```
$$\text{Cache Hit Ratio} = \frac{\text{keyspace\_hits}}{\text{keyspace\_hits} + \text{keyspace\_misses}} \times 100$$
- Healthy production threshold: > 85% hit ratio on dynamic WordPress pages.
