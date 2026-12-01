#!/usr/bin/env bash
# Forced SSH command for CI. Reads a gzipped `docker save` image named
# qrmonitor-api:<sha> on stdin; the requested command is the 40-char commit SHA.
set -euo pipefail
cd /opt/qrmonitor

TAG="${SSH_ORIGINAL_COMMAND:-${1:-}}"
[[ "$TAG" =~ ^[0-9a-f]{40}$ ]] || { echo "expected a commit SHA" >&2; exit 2; }
exec 9>/opt/qrmonitor/.deploy.lock
flock -n 9 || { echo "another deploy is running" >&2; exit 3; }

PREV="$(cat .current-tag 2>/dev/null || true)"
gunzip | docker load
docker image inspect "qrmonitor-api:$TAG" >/dev/null

./backup.sh
export IMAGE_TAG="$TAG"
docker compose run --rm --no-deps -T api node_modules/.bin/prisma migrate deploy </dev/null

if docker compose up -d --wait --wait-timeout 120 api </dev/null; then
  echo "$TAG" > .current-tag
  sed -i '/^IMAGE_TAG=/d' .env && echo "IMAGE_TAG=$TAG" >> .env
  docker image ls qrmonitor-api --format '{{.Tag}}' | grep -vxF -e "$TAG" -e "${PREV:-none}" \
    | xargs -r -I{} docker image rm "qrmonitor-api:{}" || true
  echo "deployed $TAG"
else
  docker compose logs --tail 50 api >&2
  if [ -n "$PREV" ]; then
    echo "health check failed; rolling back to $PREV (migrations are not reverted)" >&2
    IMAGE_TAG="$PREV" docker compose up -d --wait --wait-timeout 120 api </dev/null
  fi
  exit 1
fi
