#!/usr/bin/env bash
# Custom-format pg_dump; keeps 14 days. Run nightly by cron and before each deploy.
set -euo pipefail
umask 077
cd /opt/qrmonitor
mkdir -p backups
OUT="backups/qrmonitor-$(date -u +%Y%m%dT%H%M%SZ).dump"
docker compose exec -T db pg_dump -U qrmonitor -Fc qrmonitor </dev/null > "$OUT.tmp"
mv "$OUT.tmp" "$OUT"
find backups -name '*.dump' -mtime +14 -delete
