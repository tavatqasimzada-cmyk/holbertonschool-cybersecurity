#!/bin/bash
set -euo pipefail

mkdir -p "$1"
chown "root:$2" "$1"
chmod 2750 "$1"

cat <<LOGROTATE > /etc/logrotate.d/app
$1/*.log {
    weekly
    rotate 4
    missingok
    notifempty
    compress
    delaycompress
    create 0640 root $2
}
LOGROTATE
