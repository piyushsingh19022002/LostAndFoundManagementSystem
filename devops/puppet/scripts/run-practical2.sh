#!/usr/bin/env bash
set -euo pipefail

MANIFEST="/puppet/manifests/practical2.pp"

echo "=== 1. Puppet Version & Architecture ==="
puppet --version
uname -m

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
echo "=== 5. First Puppet Apply (Enforce Resources) ==="
set +e
puppet apply --detailed-exitcodes "$MANIFEST"
APPLY1_RC=$?
set -e
echo "First apply exit code: $APPLY1_RC (2 = changes applied)"
if [ "$APPLY1_RC" -ne 0 ] && [ "$APPLY1_RC" -ne 2 ]; then
  exit "$APPLY1_RC"
fi

echo ""
echo "=== 6. Second Puppet Apply (Idempotency Check) ==="
puppet apply --detailed-exitcodes "$MANIFEST"
echo "Second apply exit code: $? (0 = idempotent, no additional changes)"

echo ""
echo "=== 7. Verify Package, Group, User, Directory & Config File ==="
dpkg-query -W -f='${Package} ${Version} (${Architecture}) ${Status}\n' tree
getent group devops-lab
id devops-user
ls -ld /opt/devops-lab
ls -l /opt/devops-lab/config.conf
cat /opt/devops-lab/config.conf
