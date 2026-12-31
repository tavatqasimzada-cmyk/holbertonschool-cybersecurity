#!/bin/bash
set -euo pipefail

LOG_FILE="${1:-/var/log/analysis/auth.log}"

if [ ! -f "$LOG_FILE" ]; then
    echo "Usage: $0 [auth.log]" >&2
    exit 1
fi

grep -F "Failed password" "$LOG_FILE" |
awk '{ for (i=1; i<NF; i++) if ($i=="from") print $(i+1) }' |
sort |
uniq -c |
sort -nr |
awk '{print $1, $2}'
