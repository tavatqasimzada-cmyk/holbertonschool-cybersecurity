#!/bin/bash
set -euo pipefail

LOG_FILE="${1:-/var/log/analysis/auth.log}"

if [ ! -f "$LOG_FILE" ]; then
    echo "Usage: $0 [auth.log]" >&2
    exit 1
fi

sed -nE '/Failed password/ s/.* from ([0-9.]+) .*/\1/p' "$LOG_FILE" |
sort |
uniq -c |
sort -nr
