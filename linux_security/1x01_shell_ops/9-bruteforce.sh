#!/bin/bash
set -euo pipefail

LOG_FILE="${1:-/var/log/analysis/auth.log}"

if [ ! -f "$LOG_FILE" ]; then
    echo "Usage: $0 [auth.log]" >&2
    exit 1
fi

grep -F "Failed password" "$LOG_FILE" \
    | awk '{ print $(NF-3) }' \
    | sort \
    | uniq -c \
    | sort -nr
