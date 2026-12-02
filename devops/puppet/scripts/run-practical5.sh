#!/usr/bin/env bash
set -euo pipefail

MODULEPATH="/puppet/modules"
MANIFEST="/puppet/manifests/practical5.pp"

run_apply() {
  set +e
  puppet apply --modulepath="$MODULEPATH" --detailed-exitcodes "$@"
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
echo "=== 2. Validate Module & Entry Manifests ==="
puppet parser validate "$MODULEPATH/lostfound/manifests/init.pp"
puppet parser validate "$MODULEPATH/lostfound/manifests/config.pp"
puppet parser validate "$MANIFEST"
echo "All manifests passed syntax validation."

echo ""
echo "=== 3. Dry Run (--noop) with include lostfound ==="
set +e
puppet apply --modulepath="$MODULEPATH" --noop --detailed-exitcodes "$MANIFEST"
NOOP_RC=$?
set -e
echo "Noop exit code: $NOOP_RC"
if [ "$NOOP_RC" -ne 0 ] && [ "$NOOP_RC" -ne 2 ]; then
  exit "$NOOP_RC"
fi

echo ""
echo "=== 4. First Apply: practical5.pp (Default Parameters) ==="
run_apply "$MANIFEST"

echo ""
echo "=== 5. Verify Deployed Files, Permissions & Ownership ==="
id lostfound-svc
ls -ld /opt/lostfound-module
ls -l /opt/lostfound-module
cat /opt/lostfound-module/module-info.txt
cat /opt/lostfound-module/app.conf

echo ""
echo "=== 6. Second Apply: Idempotency Check (practical5.pp) ==="
puppet apply --modulepath="$MODULEPATH" --detailed-exitcodes "$MANIFEST"
echo "Idempotency exit code: $? (0 = idempotent, no changes)"

echo ""
echo "=== 7. Parameter Customization Demo (staging-lab, port 6002) ==="
run_apply -e "class { 'lostfound': environment => 'staging-lab', backend_port => 6002, config_dir => '/opt/lostfound-staging' }"
ls -ld /opt/lostfound-staging
cat /opt/lostfound-staging/app.conf
