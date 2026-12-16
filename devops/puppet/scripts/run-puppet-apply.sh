#!/usr/bin/env bash
set -euo pipefail

MODULEPATH="/puppet/modules"
MANIFEST="/puppet/manifests/site.pp"

echo "=== 1. Puppet Version & Architecture ==="
puppet --version
uname -m

echo ""
echo "=== 2. Puppet Manifest & Module Syntax Validation ==="
puppet parser validate "$MANIFEST"
puppet parser validate "$MODULEPATH/lostfound/manifests/init.pp"
puppet parser validate "$MODULEPATH/lostfound/manifests/config.pp"
echo "Syntax validation passed."

echo ""
echo "=== 3. Puppet Dry Run (--noop) ==="
set +e
puppet apply --modulepath="$MODULEPATH" --noop --detailed-exitcodes "$MANIFEST"
NOOP_RC=$?
set -e
echo "Noop exit code: $NOOP_RC (2 = pending changes detected, 0 = already in sync)"
if [ "$NOOP_RC" -ne 0 ] && [ "$NOOP_RC" -ne 2 ]; then
  exit "$NOOP_RC"
fi

echo ""
echo "=== 4. First Puppet Apply (Enforce State) ==="
set +e
puppet apply --modulepath="$MODULEPATH" --detailed-exitcodes "$MANIFEST"
APPLY1_RC=$?
set -e
echo "First apply exit code: $APPLY1_RC (2 = changes applied, 0 = no changes)"
if [ "$APPLY1_RC" -ne 0 ] && [ "$APPLY1_RC" -ne 2 ]; then
  exit "$APPLY1_RC"
fi

echo ""
echo "=== 5. Second Puppet Apply (Idempotency Check) ==="
puppet apply --modulepath="$MODULEPATH" --detailed-exitcodes "$MANIFEST"
echo "Second apply exit code: $? (0 = idempotent, no additional changes)"

echo ""
echo "=== 6. Verify Enforced Configuration ==="
ls -la /etc/lostfound /opt/lostfound-puppet /opt/lostfound-puppet/config
cat /etc/lostfound/service-policy.conf
cat /opt/lostfound-puppet/config/service-baseline.conf
