#!/bin/bash
set -euo pipefail

if [ "$#" -lt 3 ]; then
    echo "Usage: $0 <access.log> <pattern> <output.csv>" >&2
    exit 1
fi

LOG_FILE="$1"
PATTERN="$2"
OUT_FILE="$3"

if [ ! -f "$LOG_FILE" ]; then
    echo "Error: log file not found: $LOG_FILE" >&2
    exit 1
fi

grep -iF "$PATTERN" "$LOG_FILE" | awk '{ ts = substr($4, 2) " " substr($5, 1, length($5)-1); print ts "," $1 }' | sort -t',' -k2,2 > "$OUT_FILE"
