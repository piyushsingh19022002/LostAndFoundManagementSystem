#!/usr/bin/env bash
set -euo pipefail

MANIFEST="/puppet/manifests/practical3.pp"

echo "=== 1. Puppet Version, Architecture & Service Tools ==="
puppet --version
uname -m
which service update-rc.d invoke-rc.d

echo ""
echo "=== 2. Refresh APT Package Index ==="
apt-get update -qq
echo "APT index refreshed."

echo ""
echo "=== 3. Puppet Manifest Syntax Validation ==="
puppet parser validate "$MANIFEST"
echo "Syntax validation passed."

echo ""
echo "=== 4. Puppet Dry Run (--noop) ==="
set +e
puppet apply --noop --detailed-exitcodes "$MANIFEST"
NOOP_RC=$?
set -e
echo "Noop exit code: $NOOP_RC"
if [ "$NOOP_RC" -ne 0 ] && [ "$NOOP_RC" -ne 2 ]; then
  exit "$NOOP_RC"
fi

echo ""
echo "=== 5. First Puppet Apply (Install Nginx, Deploy Index, Start Service) ==="
set +e
puppet apply --detailed-exitcodes "$MANIFEST"
APPLY1_RC=$?
set -e
echo "First apply exit code: $APPLY1_RC"
if [ "$APPLY1_RC" -ne 0 ] && [ "$APPLY1_RC" -ne 2 ]; then
  exit "$APPLY1_RC"
fi

echo ""
echo "=== 6. Verify Nginx Process & HTTP Response ==="
service nginx status || true
ps aux | grep '[n]ginx'
curl -i -s http://127.0.0.1/

echo ""
echo "=== 7. Second Puppet Apply (Idempotency Check) ==="
puppet apply --detailed-exitcodes "$MANIFEST"
echo "Second apply exit code: $? (0 = idempotent, no changes)"

echo ""
echo "=== 8. Config Drift -> Service Refresh/Restart Demonstration ==="
echo "temporary-drift" > /var/www/html/index.html
set +e
puppet apply --detailed-exitcodes "$MANIFEST"
REFRESH_RC=$?
set -e
echo "Refresh apply exit code: $REFRESH_RC (2 = file restored & nginx refreshed)"
curl -s http://127.0.0.1/

echo ""
echo "=== 9. Stop & Disable Service (ensure => stopped, enable => false) ==="
puppet apply -e "service { 'nginx': ensure => stopped, enable => false, provider => 'debian', hasstatus => true }"
service nginx status || echo "nginx is stopped"

echo ""
echo "=== 10. Re-enable & Start Service via Manifest ==="
set +e
puppet apply --detailed-exitcodes "$MANIFEST"
START_RC=$?
set -e
echo "Re-start apply exit code: $START_RC (2 = service started & enabled)"
if [ "$START_RC" -ne 0 ] && [ "$START_RC" -ne 2 ]; then
  exit "$START_RC"
fi
service nginx status || true
curl -s -o /dev/null -w "final_nginx_http=%{http_code}\n" http://127.0.0.1/
