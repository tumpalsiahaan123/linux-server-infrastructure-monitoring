#!/usr/bin/env bash
# One-shot health report for the Infra Lab stack.
set -uo pipefail
FAIL=0
ok()   { printf "[ OK ] %s\n" "$1"; }
bad()  { printf "[FAIL] %s\n" "$1"; FAIL=1; }

for c in infra-nginx infra-postgres infra-prometheus infra-grafana; do
  s=$(docker inspect -f '{{.State.Health.Status}}' "$c" 2>/dev/null)
  [ "$s" = "healthy" ] && ok "$c healthy" || bad "$c status=${s:-missing}"
done

curl -sf http://127.0.0.1:8080/healthz >/dev/null && ok "nginx /healthz" || bad "nginx /healthz"

down=$(curl -s http://127.0.0.1:9090/api/v1/targets | grep -o '"health":"down"' | wc -l)
[ "$down" -eq 0 ] && ok "prometheus targets all up" || bad "$down prometheus targets down"

hb=/var/log/infra-lab/heartbeat.log
age=$(( $(date +%s) - $(stat -c %Y "$hb" 2>/dev/null || echo 0) ))
[ "$age" -lt 90 ] && ok "heartbeat fresh (${age}s)" || bad "heartbeat stale (${age}s)"

last=$(ls -1t /var/backups/infra-lab/*.sql.gz 2>/dev/null | head -n 1)
if [ -n "$last" ]; then
  bage=$(( ($(date +%s) - $(stat -c %Y "$last")) / 3600 ))
  [ "$bage" -lt 26 ] && ok "last backup ${bage}h ago" || bad "last backup ${bage}h ago"
else bad "no backup found"; fi

disk=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
[ "$disk" -lt 85 ] && ok "disk / ${disk}%" || bad "disk / ${disk}%"

[ "$FAIL" -eq 0 ] && echo "OVERALL: HEALTHY" || echo "OVERALL: DEGRADED"
exit "$FAIL"
