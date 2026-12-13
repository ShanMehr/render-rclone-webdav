#!/bin/sh
set -eu

: "${PORT:=10000}"
: "${RCLONE_REMOTE:=myremote:}"

exec rclone serve webdav "$RCLONE_REMOTE" \
  --addr "0.0.0.0:${PORT}" \
  --user "${WEBDAV_USER:?WEBDAV_USER is required}" \
  --pass "${WEBDAV_PASSWORD:?WEBDAV_PASSWORD is required}" \
  --vfs-cache-mode writes
