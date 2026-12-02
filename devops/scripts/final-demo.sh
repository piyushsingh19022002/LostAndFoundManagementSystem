#!/usr/bin/env bash
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

PASS_COUNT=0
FAIL_COUNT=0

pass() {
  echo "[PASS] $1"
  PASS_COUNT=$((PASS_COUNT + 1))
}

fail() {
  echo "[FAIL] $1"
  FAIL_COUNT=$((FAIL_COUNT + 1))
}

echo "========================================================================"
echo "  Lost & Found DevOps Lab — Final Integrated Verification (Read-Only)"
echo "========================================================================"

echo ""
echo "=== A. Docker / MERN Stack ==="
if docker info >/dev/null 2>&1; then
  pass "Docker Engine is reachable"
else
  fail "Docker Engine is not reachable"
fi

for cname in lostfound_frontend_prod lostfound_backend_prod lostfound_mongo; do
  hstatus="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$cname" 2>/dev/null || echo "missing")"
  if [ "$hstatus" = "healthy" ]; then
    pass "Container $cname status=$hstatus"
  else
    fail "Container $cname status=$hstatus"
  fi
done

if curl -fsS --max-time 5 -o /dev/null http://localhost:5173/; then
  pass "Frontend HTTP http://localhost:5173/ returned 200 OK"
else
  fail "Frontend HTTP http://localhost:5173/ unreachable"
fi

BACKEND_BODY="$(curl -fsS --max-time 5 http://localhost:5002/ 2>/dev/null || true)"
if echo "$BACKEND_BODY" | grep -q "API is running"; then
  pass "Backend health endpoint http://localhost:5002/ returned: $BACKEND_BODY"
else
  fail "Backend health endpoint http://localhost:5002/ unexpected response: $BACKEND_BODY"
fi

if curl -fsS --max-time 5 http://localhost:5173/api/lost-items >/dev/null 2>&1; then
  pass "Nginx API proxy http://localhost:5173/api/lost-items succeeded"
else
  fail "Nginx API proxy http://localhost:5173/api/lost-items failed"
fi

MONGO_PING="$(docker exec lostfound_mongo mongosh lostandfound --quiet --eval "db.adminCommand('ping').ok" 2>/dev/null | tr -d '[:space:]' || echo "0")"
if [ "$MONGO_PING" = "1" ]; then
  pass "MongoDB lostandfound ping ok=1"
else
  fail "MongoDB lostandfound ping failed ($MONGO_PING)"
fi

echo ""
echo "=== B. Nagios Core Monitoring ==="
NAGIOS_HEALTH="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' lostfound_nagios 2>/dev/null || echo "missing")"
if [ "$NAGIOS_HEALTH" = "healthy" ]; then
  pass "Container lostfound_nagios status=$NAGIOS_HEALTH"
else
  fail "Container lostfound_nagios status=$NAGIOS_HEALTH"
fi

NAGIOS_UNAUTH="$(curl -s --max-time 5 -o /dev/null -w "%{http_code}" http://localhost:8081/nagios4/ || echo "000")"
if [ "$NAGIOS_UNAUTH" = "401" ] || [ "$NAGIOS_UNAUTH" = "200" ]; then
  if [ -f "devops/nagios/.env" ]; then
    NAGIOS_AUTH="$(python3 -c '
import base64, urllib.request
env = dict(l.strip().split("=", 1) for l in open("devops/nagios/.env") if "=" in l)
creds = base64.b64encode((env["NAGIOS_USER"] + ":" + env["NAGIOS_PASS"]).encode()).decode()
req = urllib.request.Request("http://localhost:8081/nagios4/cgi-bin/tac.cgi", headers={"Authorization": "Basic " + creds})
with urllib.request.urlopen(req, timeout=5) as r:
    print(r.status)
' 2>/dev/null || echo "000")"
    if [ "$NAGIOS_AUTH" = "200" ]; then
      pass "Nagios web UI http://localhost:8081/nagios4/ (unauth=$NAGIOS_UNAUTH, auth=$NAGIOS_AUTH)"
    else
      fail "Nagios authenticated UI check failed (http=$NAGIOS_AUTH)"
    fi
  else
    pass "Nagios web UI reachable on port 8081 (http=$NAGIOS_UNAUTH; devops/nagios/.env not present)"
  fi
else
  fail "Nagios web UI unreachable on port 8081 (http=$NAGIOS_UNAUTH)"
fi

if docker exec lostfound_nagios nagios4 -v /etc/nagios4/nagios.cfg 2>/dev/null | grep -q "Total Errors:   0"; then
  pass "Nagios configuration validation passed (Total Errors: 0)"
else
  fail "Nagios configuration validation failed"
fi

echo "--- Monitored Lost & Found Services (from status.dat) ---"
docker exec lostfound_nagios cat /var/lib/nagios4/status.dat 2>/dev/null | python3 -c '
import sys
blocks = sys.stdin.read().split("servicestatus {")
found = 0
for b in blocks[1:]:
    host = svc = st = out = ""
    for line in b.splitlines():
        s = line.strip()
        if s.startswith("host_name="): host = s.split("=", 1)[1]
        elif s.startswith("service_description="): svc = s.split("=", 1)[1]
        elif s.startswith("current_state="): st = s.split("=", 1)[1]
        elif s.startswith("plugin_output="): out = s.split("=", 1)[1]
    if host.startswith("lostfound-"):
        found += 1
        label = {"0": "OK", "1": "WARNING", "2": "CRITICAL", "3": "UNKNOWN"}.get(st, st)
        print(f"  - {host} | {svc} | {label} | {out}")
if found == 0:
    sys.exit(1)
' && pass "Displayed monitored Lost & Found services from Nagios status.dat" || fail "Could not read Lost & Found services from Nagios status.dat"

echo ""
echo "=== C. Terraform (Integrated Infrastructure) ==="
TF_DIR="devops/terraform"
if terraform -chdir="$TF_DIR" fmt -check -no-color >/dev/null 2>&1; then
  pass "Terraform configuration formatting check passed"
else
  fail "Terraform configuration formatting check failed"
fi

if terraform -chdir="$TF_DIR" validate -no-color >/dev/null 2>&1; then
  pass "Terraform configuration validation passed"
else
  fail "Terraform configuration validation failed"
fi

if [ ! -f "$TF_DIR/terraform.tfstate" ]; then
  fail "Terraform integrated state file missing at $TF_DIR/terraform.tfstate"
else
  STATE_LIST="$(terraform -chdir="$TF_DIR" state list 2>/dev/null || true)"
  MISSING_RES=0
  for expected in docker_network.mern docker_volume.mongo_data docker_volume.nagios_data docker_volume.nagios_logs; do
    if ! printf '%s\n' "$STATE_LIST" | grep -qx "$expected"; then
      fail "Terraform state missing expected resource: $expected"
      MISSING_RES=1
    fi
  done
  if [ "$MISSING_RES" -eq 0 ]; then
    pass "Terraform state tracks all 4 shared resources (mern network + 3 persistent volumes)"
  fi

  terraform -chdir="$TF_DIR" plan -detailed-exitcode -no-color >/dev/null 2>&1
  PLAN_RC=$?
  if [ "$PLAN_RC" -eq 0 ]; then
    pass "Terraform plan reports 0 drift (no changes)"
  else
    fail "Terraform plan exited with code $PLAN_RC (expected 0)"
  fi
fi

echo ""
echo "=== D. Ansible (Inventory & Ping Playbook Only) ==="
if (cd devops/ansible && ansible-inventory --list >/dev/null 2>&1); then
  pass "Ansible inventory parsed successfully"
else
  fail "Ansible inventory parsing failed"
fi

if (cd devops/ansible && ansible-playbook playbooks/ping.yml); then
  pass "Ansible ping playbook succeeded against ansible-practical1-target"
else
  fail "Ansible ping playbook failed"
fi

echo ""
echo "=== E. Puppet (Version & Read-Only Syntax Validation) ==="
PUPPET_VER="$(docker compose -f devops/puppet/docker-compose.yml run --rm puppet-lab puppet --version 2>/dev/null | tr -d '[:space:]' || true)"
if [ -n "$PUPPET_VER" ]; then
  pass "Puppet lab version: $PUPPET_VER"
else
  fail "Puppet lab version check failed"
fi

if docker compose -f devops/puppet/docker-compose.yml run --rm puppet-lab bash -c "
  puppet parser validate /puppet/manifests/site.pp &&
  puppet parser validate /puppet/manifests/practical2.pp &&
  puppet parser validate /puppet/manifests/practical3.pp &&
  puppet parser validate /puppet/manifests/practical4.pp &&
  puppet parser validate /puppet/manifests/practical4_subscribe.pp &&
  puppet parser validate /puppet/manifests/practical5.pp &&
  puppet parser validate /puppet/modules/lostfound/manifests/init.pp &&
  puppet parser validate /puppet/modules/lostfound/manifests/config.pp
" >/dev/null 2>&1; then
  pass "All Puppet manifests and module manifests passed syntax validation"
else
  fail "Puppet manifest syntax validation failed"
fi

echo ""
echo "========================================================================"
echo "  SUMMARY: PASS=$PASS_COUNT  FAIL=$FAIL_COUNT"
echo "========================================================================"

if [ "$FAIL_COUNT" -ne 0 ]; then
  exit 1
fi
