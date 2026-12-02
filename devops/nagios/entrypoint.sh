#!/usr/bin/env bash
set -euo pipefail

NAGIOS_USER="${NAGIOS_USER:-nagiosadmin}"
NAGIOS_PASS="${NAGIOS_PASS:?NAGIOS_PASS environment variable must be set}"

# Generate htpasswd file for Apache Basic Auth
htpasswd -bc /etc/nagios4/htpasswd.users "$NAGIOS_USER" "$NAGIOS_PASS" >/dev/null 2>&1
chmod 640 /etc/nagios4/htpasswd.users
chown root:www-data /etc/nagios4/htpasswd.users

# Ensure nagios4 runtime, log, and notification directories exist with group read access for www-data
mkdir -p /var/lib/nagios4/spool/checkresults /var/lib/nagios4/rw /var/lib/nagios4/notifications /var/log/nagios4/archives
chown -R nagios:nagios /var/lib/nagios4 /var/log/nagios4
chmod 750 /var/lib/nagios4 /var/log/nagios4

# Validate Nagios configuration before starting
nagios4 -v /etc/nagios4/nagios.cfg

# Start Nagios Core daemon in background, then Apache in foreground
nagios4 -d /etc/nagios4/nagios.cfg
exec apache2ctl -D FOREGROUND
