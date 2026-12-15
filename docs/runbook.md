# Runbook

## Stack

    docker compose --env-file .env -f docker/docker-compose.yml up -d     # start
    docker compose --env-file .env -f docker/docker-compose.yml ps        # status
    docker compose --env-file .env -f docker/docker-compose.yml logs -f grafana
    ./scripts/health-check.sh                                             # full health report

## Backup and restore

    sudo systemctl start infra-backup.service      # manual backup
    systemctl list-timers infra-backup.timer       # next scheduled run
    tail /var/log/infra-lab/backup.log
    ./scripts/restore-test.sh                      # verify latest backup

Backups: `/var/backups/infra-lab` (mode 2750, owner backupsvc:infraops, 7-day retention).

## Monitoring
- Grafana: `http://<server>:8080/grafana/` (Dashboards > Infra Lab > Node Exporter Full)
- Prometheus (localhost only): `ssh -L 9090:127.0.0.1:9090 tumpal@<server>`, then open `http://localhost:9090`
- Reload Prometheus config: `curl -X POST http://127.0.0.1:9090/-/reload`

## Security
- Grafana password rotation: `docker exec infra-grafana grafana cli admin reset-admin-password <new>`, then update `.env`.
- fail2ban status: `sudo fail2ban-client status sshd`
