# Linux Server Infrastructure & Monitoring Lab

Self-hosted infrastructure lab on Ubuntu Server 24.04: a containerized service stack with
monitoring, alerting, automated backups with verified restore, and security hardening.

## Stack
| Layer | Tools |
|---|---|
| OS | Ubuntu Server 24.04 LTS (VMware), systemd, journald |
| Containers | Docker, Docker Compose |
| Services | Nginx 1.27 (reverse proxy), PostgreSQL 16 |
| Monitoring | Prometheus 2.55, Grafana 11.3, Node Exporter 1.8 |
| Automation | Bash, systemd services and timers |
| Security | UFW, fail2ban, SSH hardening, least-privilege service account |

## Architecture

    Browser --> :8080 Nginx --+--> /         static page
                              +--> /grafana/ Grafana --> Prometheus (127.0.0.1:9090)
                                                             |-- node-exporter (host metrics)
                                                             |-- grafana, prometheus
    PostgreSQL (internal only) <-- infra-backup.timer (02:00 daily, user backupsvc)

Only Nginx is exposed. PostgreSQL has no published port; Prometheus listens on localhost only.

## Features
- **Docker Compose stack** with healthchecks, `init: true`, log rotation, secrets in `.env` (git-ignored).
- **Monitoring as code**: provisioned Grafana datasource and Node Exporter Full dashboard.
- **Alert rules**: TargetDown, HighCpuUsage, HighMemoryUsage, DiskSpaceLow (tested by stopping node-exporter).
- **Automated backup**: `pg_dump` + gzip + SHA256 checksum + 7-day retention, run by a systemd timer as a non-root service account.
- **Verified restore**: `restore-test.sh` checks the checksum, restores into a throwaway database, and compares row counts.
- **Health check**: `health-check.sh` checks real output (heartbeat age, backup age, scrape targets), not just running processes.
- **Hardening**: root SSH login disabled, MaxAuthTries 3, fail2ban, single firewall (UFW).

## Quick start

    cp .env.example .env   # then set strong passwords
    docker compose --env-file .env -f docker/docker-compose.yml up -d
    ./scripts/health-check.sh

## Documentation
- [Runbook](docs/runbook.md): daily operations, backup and restore
- [Troubleshooting](docs/troubleshooting.md): real incidents found and fixed while building this lab
