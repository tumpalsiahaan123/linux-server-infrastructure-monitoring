#!/usr/bin/env bash
# Verify the latest backup: checksum, then restore into a throwaway database.
set -euo pipefail
BACKUP_DIR="${BACKUP_DIR:-/var/backups/infra-lab}"
CONTAINER="${CONTAINER:-infra-postgres}"
LATEST=$(ls -1t "$BACKUP_DIR"/infra_lab_*.sql.gz | head -n 1)
echo "Testing: $(basename "$LATEST")"

( cd "$BACKUP_DIR" && sha256sum -c "$(basename "$LATEST").sha256" )

docker exec "$CONTAINER" sh -c 'dropdb -U "$POSTGRES_USER" --if-exists restore_test && createdb -U "$POSTGRES_USER" restore_test'
gunzip -c "$LATEST" | docker exec -i "$CONTAINER" sh -c 'psql -q -U "$POSTGRES_USER" -d restore_test' >/dev/null

SRC=$(docker exec "$CONTAINER" sh -c 'psql -tA -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT count(*) FROM assets"')
DST=$(docker exec "$CONTAINER" sh -c 'psql -tA -U "$POSTGRES_USER" -d restore_test -c "SELECT count(*) FROM assets"')
docker exec "$CONTAINER" sh -c 'dropdb -U "$POSTGRES_USER" restore_test'

echo "rows source=$SRC restored=$DST"
[ "$SRC" = "$DST" ] && echo "RESTORE TEST: PASS" || { echo "RESTORE TEST: FAIL"; exit 1; }
