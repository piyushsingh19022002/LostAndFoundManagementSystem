#!/usr/bin/env bash
set -euo pipefail

COMPOSE_FILE="devops/nagios/docker-compose.yml"
TARGET_SERVICE="nagios-test-target"
TARGET_CONTAINER="lostfound_nagios_test_target"
NAGIOS_CONTAINER="lostfound_nagios"
HOST_NAME="lostfound-test-target"
SERVICE_DESC="Test Target HTTP Availability"
ALERT_LOG="/var/lib/nagios4/notifications/alerts.log"
TIMEOUT_SECS=210

cleanup() {
  docker compose -f "$COMPOSE_FILE" start "$TARGET_SERVICE" >/dev/null 2>&1 || true
  docker exec "$TARGET_CONTAINER" nginx >/dev/null 2>&1 || true
}
trap cleanup EXIT

get_service_state() {
  docker exec "$NAGIOS_CONTAINER" cat /var/lib/nagios4/status.dat 2>/dev/null | python3 -c "
import sys
blocks = sys.stdin.read().split('servicestatus {')
for b in blocks[1:]:
    if 'host_name=$HOST_NAME' in b and 'service_description=$SERVICE_DESC' in b:
        state = hard = output = ''
        for line in b.splitlines():
            s = line.strip()
            if s.startswith('current_state='):
                state = s.split('=', 1)[1]
            elif s.startswith('state_type='):
                hard = s.split('=', 1)[1]
            elif s.startswith('plugin_output='):
                output = s.split('=', 1)[1]
        print(f'{state}|{hard}|{output}')
        break
"
}

get_log_count() {
  docker exec "$NAGIOS_CONTAINER" bash -c "test -f '$ALERT_LOG' && wc -l < '$ALERT_LOG' || echo 0" | tr -d ' '
}

wait_for_service_alert() {
  local start_line="$1"
  local expected_type="$2"
  local expected_state="$3"
  local elapsed=0
  while [ "$elapsed" -lt "$TIMEOUT_SECS" ]; do
    local match
    match="$(docker exec "$NAGIOS_CONTAINER" bash -c "test -f '$ALERT_LOG' && tail -n +$((start_line + 1)) '$ALERT_LOG' | grep 'scope=service' | grep 'host=$HOST_NAME' | grep 'type=$expected_type' | grep 'state=$expected_state' || true")"
    if [ -n "$match" ]; then
      echo "Observed service $expected_type ($expected_state) notification after ${elapsed}s:"
      echo "$match"
      return 0
    fi
    sleep 5
    elapsed=$((elapsed + 5))
  done
  echo "TIMEOUT waiting for scope=service type=$expected_type state=$expected_state in $ALERT_LOG. Service state: $(get_service_state || true)" >&2
  return 1
}

wait_for_initial_ok() {
  local elapsed=0
  while [ "$elapsed" -lt "$TIMEOUT_SECS" ]; do
    local res
    res="$(get_service_state || true)"
    local st="${res%%|*}"
    if [ "$st" = "0" ]; then
      echo "Initial service OK confirmed: $res (after ${elapsed}s)"
      return 0
    fi
    sleep 5
    elapsed=$((elapsed + 5))
  done
  echo "TIMEOUT waiting for initial OK. Last seen: $(get_service_state || true)" >&2
  return 1
}

echo "=== 1. Confirm Test Target Container Is Running ==="
docker compose -f "$COMPOSE_FILE" ps "$TARGET_SERVICE"

echo ""
echo "=== 2. Confirm Initial Service OK State ==="
wait_for_initial_ok
START_LINE="$(get_log_count)"
echo "Baseline alerts.log lines: $START_LINE"

echo ""
echo "=== 3. Stop Only Nginx Inside Test Target (Keep Host UP) & Wait for Service PROBLEM ==="
docker exec "$TARGET_CONTAINER" nginx -s quit
wait_for_service_alert "$START_LINE" "PROBLEM" "CRITICAL"

MID_LINE="$(get_log_count)"

echo ""
echo "=== 4. Start Nginx Inside Test Target & Wait for Service RECOVERY ==="
docker exec "$TARGET_CONTAINER" nginx
wait_for_service_alert "$MID_LINE" "RECOVERY" "OK"

echo ""
echo "=== 5. Verify MERN Stack Remained Untouched & Healthy ==="
docker compose ps
