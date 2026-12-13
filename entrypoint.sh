#!/bin/sh
set -eu

: "${PORT:=10000}"
: "${RCLONE_CONFIG_B64:?RCLONE_CONFIG_B64 is required}"
: "${WEBDAV_USER:?WEBDAV_USER is required}"
: "${WEBDAV_PASSWORD:?WEBDAV_PASSWORD is required}"

CONFIG_FILE="/tmp/rclone.conf"
CACHE_DIR="/tmp/rclone-cache"

umask 077
mkdir -p "$CACHE_DIR"

# Restore the Google Drive configuration.
if ! printf '%s' "$RCLONE_CONFIG_B64" | base64 -d >"$CONFIG_FILE"; then
  echo "ERROR: RCLONE_CONFIG_B64 is not valid base64"
  exit 1
fi

# Validate the decoded config without echoing malformed lines, which may contain credentials.
if ! REMOTES=$(rclone listremotes --config "$CONFIG_FILE" 2>/dev/null); then
  echo "ERROR: RCLONE_CONFIG_B64 decoded, but it is not a valid rclone config. Encode the complete rclone.conf file."
  exit 1
fi

# Verify that the expected remote exists.
if ! printf '%s\n' "$REMOTES" | grep -qx 'gdrive:'; then
  echo "ERROR: Google Drive remote 'gdrive:' not found in rclone.conf"
  exit 1
fi

# Expose the dedicated Zotero folder.
REMOTE="gdrive:${RCLONE_DRIVE_PATH:-ZoteroWebDAV}"

echo "Starting WebDAV server on port ${PORT}"
echo "Serving remote: ${REMOTE}"

exec rclone --config "$CONFIG_FILE" \
  serve webdav "$REMOTE" \
  --addr "0.0.0.0:${PORT}" \
  --user "$WEBDAV_USER" \
  --pass "$WEBDAV_PASSWORD" \
  --vfs-cache-mode writes \
  --vfs-write-back 1s \
  --cache-dir "$CACHE_DIR" \
  --dir-cache-time 5m \
  --log-level INFO
