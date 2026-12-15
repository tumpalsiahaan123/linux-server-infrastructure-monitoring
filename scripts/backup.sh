#!/usr/bin/env bash
# PostgreSQL backup with checksum and retention.
set -euo pipefail
umask 027

BACKUP_DIR="${BACKUP_DIR:-/var/backups/infra-lab}"
LOG_FILE="${LOG_FILE:-/var/log/infra-lab/backup.log}"
CONTAINER="${CONTAINER:-infra-postgres}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
TS="$(date +%Y%m%d_%H%M%S)"
OUT="$BACKUP_DIR/infra_lab_${TS}.sql.gz"

log() { echo "$(date -Is) [$1] $2" | tee -a "$LOG_FILE"; }
trap 'log ERROR "backup failed at line $LINENO"; rm -f "$OUT.tmp"' ERR

log INFO "backup started"
docker inspect -f '{{.State.Health.Status}}' "$CONTAINER" | grep -qx healthy \
  || { log ERROR "$CONTAINER not healthy"; exit 1; }

# Credentials are read inside the container, so .env is never needed here.
docker exec "$CONTAINER" sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists' \
  | gzip -9 > "$OUT.tmp"
gzip -t "$OUT.tmp"
mv "$OUT.tmp" "$OUT"
( cd "$BACKUP_DIR" && sha256sum "$(basename "$OUT")" > "$(basename "$OUT").sha256" )

log INFO "backup ok file=$(basename "$OUT") size=$(du -h "$OUT" | cut -f1)"
DELETED=$(find "$BACKUP_DIR" -name 'infra_lab_*.sql.gz*' -mtime +"$RETENTION_DAYS" -print -delete | wc -l)
log INFO "retention removed=$DELETED files older than ${RETENTION_DAYS}d"
