#!/bin/bash
set -euo pipefail

LOG_FILE="${1:-/var/log/analysis/auth.log}"

if [ ! -f "$LOG_FILE" ]; then
    echo "Usage: $0 [auth.log]" >&2
    exit 1
fi

grep -F "Failed password" "$LOG_FILE" \
    | awk '{
        for (i = 1; i <= NF; i++) {
            if ($i == "from" && (i + 1) <= NF) {
                ip = $(i + 1)
                gsub(/[^0-9A-Fa-f.:]/, "", ip)
                if (ip != "") print ip
                break
            }
        }
    }' \
    | sort \
    | uniq -c \
    | sort -rn
