#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/lib/nagios4/notifications"
LOG_FILE="${LOG_DIR}/alerts.log"

mkdir -p "$LOG_DIR"

SCOPE="${1:-unknown}"
TIMESTAMP="${2:-$(date -u +"%Y-%m-%dT%H:%M:%SZ")}"
NOTIFY_TYPE="${3:-UNKNOWN}"
HOST_NAME="${4:-unknown-host}"

if [ "$SCOPE" = "service" ]; then
  SERVICE_DESC="${5:-unknown-service}"
  STATE="${6:-UNKNOWN}"
  OUTPUT="${7:-No plugin output}"
else
  SERVICE_DESC="HOST"
  STATE="${5:-UNKNOWN}"
  OUTPUT="${6:-No plugin output}"
fi

# Sanitize newlines to keep one structured record per line
SAFE_OUTPUT="${OUTPUT//$'\n'/ }"

printf '[%s] type=%s scope=%s host=%s service="%s" state=%s output="%s"\n' \
  "$TIMESTAMP" "$NOTIFY_TYPE" "$SCOPE" "$HOST_NAME" "$SERVICE_DESC" "$STATE" "$SAFE_OUTPUT" >> "$LOG_FILE"
