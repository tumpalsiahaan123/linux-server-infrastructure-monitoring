# Troubleshooting Log

Real incidents found while building this lab: symptom, root cause, fix, lesson.

### 1. GitHub SSH push timed out
- **Cause:** outbound port 22 blocked by the network.
- **Fix:** `~/.ssh/config` with `HostName ssh.github.com` and `Port 443`.

### 2. Disk usage report was wrong
- **Symptom:** `du -sh /var/lib/docker 2>/dev/null` showed 4.0K.
- **Cause:** permission errors hidden by `2>/dev/null`. Real size with sudo: 2.3G.
- **Lesson:** never hide stderr while diagnosing.

### 3. Zombie processes
- **Diagnosis:** parent was a third-party container's Python process that did not reap children.
- **Fix in this project:** every service uses `init: true` in Compose.

### 4. journald using 593 MB
- **Fix:** drop-in `/etc/systemd/journald.conf.d/size-limit.conf` with `SystemMaxUse=200M`. Result: 132.8 MB.

### 5. Silent failure: service active but not working
- **Symptom:** after a broken log path, `systemctl status` still showed `active (running)`.
- **Diagnosis:** `journalctl` showed `No such file or directory`; heartbeat log age 55s (interval 30s).
- **Lesson:** monitor output freshness, not just process state. Implemented in `health-check.sh`.

### 6. Nginx container unhealthy, but curl from host worked
- **Cause:** in Alpine, `localhost` resolved to IPv6 `::1`; Nginx listened on IPv4 only.
- **Fix:** healthcheck uses `http://127.0.0.1/healthz`.

### 7. Prometheus target grafana down
- **Cause:** Grafana on sub-path `/grafana/` redirected `/metrics` to `localhost`, which is the Prometheus container itself.
- **Fix:** `metrics_path: /grafana/metrics`.

### 8. Config change ignored after reload
- **Cause:** `sed -i` creates a new inode; a single-file bind mount keeps the old one.
- **Fix:** restart the container; later switched to mounting the whole directory.

### 9. Grafana dashboard showed no data
- **Cause:** datasource placeholder was lowercase `${ds_prometheus}`; the replace targeted uppercase.
- **Fix:** inspect with `grep -o` first, then replace the correct string.

### 10. SSH "REMOTE HOST IDENTIFICATION HAS CHANGED"
- **Cause:** stale host key for the same IP from an older VM in Windows `known_hosts`.
- **Fix:** verified the server fingerprint, then `ssh-keygen -R <ip>`.

### 11. Backup health check passed for a stopped database
- **Cause:** `grep -q healthy` also matches `unhealthy`.
- **Fix:** `grep -qx healthy`. Retested: `[ERROR] infra-postgres not healthy`.

### 12. Leaked credential
- **Fix:** rotated the Grafana admin password via `grafana cli` and updated `.env`.
