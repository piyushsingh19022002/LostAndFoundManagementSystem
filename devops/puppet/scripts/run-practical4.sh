#!/usr/bin/env bash
set -euo pipefail

M_NOTIFY="/puppet/manifests/practical4.pp"
M_SUB="/puppet/manifests/practical4_subscribe.pp"

run_apply() {
  local manifest="$1"
  set +e
  puppet apply --detailed-exitcodes "$manifest"
  local rc=$?
  set -e
  if [ "$rc" -ne 0 ] && [ "$rc" -ne 2 ]; then
    exit "$rc"
  fi
  echo "Apply exit code: $rc"
}

echo "=== 1. Puppet Version & Architecture ==="
puppet --version
uname -m

echo ""
echo "=== 2. Refresh APT Package Index ==="
apt-get update -qq
echo "APT index refreshed."

echo ""
echo "=== 3. Syntax Validation (practical4.pp & practical4_subscribe.pp) ==="
puppet parser validate "$M_NOTIFY"
puppet parser validate "$M_SUB"
echo "Both manifests passed syntax validation."

echo ""
echo "=== 4. Dry Run (--noop) on practical4.pp ==="
set +e
puppet apply --noop --detailed-exitcodes "$M_NOTIFY"
NOOP_RC=$?
set -e
echo "Noop exit code: $NOOP_RC"
if [ "$NOOP_RC" -ne 0 ] && [ "$NOOP_RC" -ne 2 ]; then
  exit "$NOOP_RC"
fi

echo ""
echo "=== 5. First Apply: practical4.pp (require, before, notify) ==="
run_apply "$M_NOTIFY"

echo ""
echo "=== 6. Verify Ordering & Managed Files ==="
ls -ld /opt/puppet-relationship-lab /opt/puppet-relationship-lab/banner-dir
cat /opt/puppet-relationship-lab/app.conf
cat /opt/puppet-relationship-lab/banner-dir/banner.txt
curl -s http://127.0.0.1/notify-demo.html

echo ""
echo "=== 7. Simulate Drift on notify-demo.html & Verify Service Refresh ==="
echo "drifted-notify" > /var/www/html/notify-demo.html
run_apply "$M_NOTIFY"
curl -s http://127.0.0.1/notify-demo.html

echo ""
echo "=== 8. Idempotency Check on practical4.pp ==="
puppet apply --detailed-exitcodes "$M_NOTIFY"
echo "Idempotency exit code: $? (0 = no changes)"

echo ""
echo "=== 9. Apply practical4_subscribe.pp (Initial subscribe) ==="
run_apply "$M_SUB"
curl -s http://127.0.0.1/subscribe-demo.html

echo ""
echo "=== 10. Simulate Drift on subscribe-demo.html & Verify Service Refresh ==="
echo "drifted-subscribe" > /var/www/html/subscribe-demo.html
run_apply "$M_SUB"
curl -s http://127.0.0.1/subscribe-demo.html

echo ""
echo "=== 11. Idempotency Check on practical4_subscribe.pp ==="
puppet apply --detailed-exitcodes "$M_SUB"
echo "Subscribe idempotency exit code: $? (0 = no changes)"
