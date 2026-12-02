#!/usr/bin/env bash
set -euo pipefail

COMPOSE_FILE="devops/nagios/docker-compose.yml"
TARGET_SERVICE="nagios-test-target"
NAGIOS_CONTAINER="lostfound_nagios"
HOST_NAME="lostfound-test-target"
SERVICE_DESC="Test Target HTTP Availability"
TIMEOUT_SECS=150

cleanup() {
  docker compose -f "$COMPOSE_FILE" start "$TARGET_SERVICE" >/dev/null 2>&1 || true
}
trap cleanup EXIT

get_service_state() {
  docker exec "$NAGIOS_CONTAINER" cat /var/lib/nagios4/status.dat | python3 -c "
import sys
blocks = sys.stdin.read().split('servicestatus {')
for b in blocks[1:]:
    if 'host_name=$HOST_NAME' in b and 'service_description=$SERVICE_DESC' in b:
        state = output = ''
        for line in b.splitlines():
            s = line.strip()
            if s.startswith('current_state='):
                state = s.split('=', 1)[1]
            elif s.startswith('plugin_output='):
                output = s.split('=', 1)[1]
        print(f'{state}|{output}')
        break
"
}

wait_for_state() {
  local expected_state="$1"
  local label="$2"
  local elapsed=0
  while [ "$elapsed" -lt "$TIMEOUT_SECS" ]; do
    local res
    res="$(get_service_state || true)"
    local st="${res%%|*}"
    local out="${res#*|}"
    if [ "$st" = "$expected_state" ] && [ -n "$out" ]; then
      echo "Observed $label: current_state=$st | plugin_output=$out (after ${elapsed}s)"
      return 0
    fi
    sleep 5
    elapsed=$((elapsed + 5))
  done
  echo "TIMEOUT waiting for $label (expected current_state=$expected_state). Last seen: $(get_service_state || true)" >&2
  return 1
}

echo "=== 1. Confirm Test Target Is Running ==="
docker compose -f "$COMPOSE_FILE" ps "$TARGET_SERVICE"

echo ""
echo "=== 2. Confirm Nagios Reports Initial OK (state=0) ==="
wait_for_state "0" "INITIAL OK"

echo ""
echo "=== 3. Stop Only the Dedicated Test Target ==="
docker compose -f "$COMPOSE_FILE" stop "$TARGET_SERVICE"

echo ""
echo "=== 4. Wait for Scheduled Nagios Check -> CRITICAL (state=2) ==="
wait_for_state "2" "CRITICAL"

echo ""
echo "=== 5. Start the Dedicated Test Target Again ==="
docker compose -f "$COMPOSE_FILE" start "$TARGET_SERVICE"

echo ""
echo "=== 6. Wait for Scheduled Nagios Recovery Check -> OK (state=0) ==="
wait_for_state "0" "RECOVERY OK"

echo ""
echo "=== 7. Verify MERN Stack Remained Untouched & Healthy ==="
docker compose ps
