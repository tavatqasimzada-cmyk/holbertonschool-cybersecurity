#!/bin/bash
set -euo pipefail

if [ "$#" -lt 3 ]; then
    echo "Usage: $0 <access.log> <pattern> <output_file>" >&2
    exit 1
fi

LOG_FILE="$1"
PATTERN="$2"
OUT_FILE="$3"

if [ ! -f "$LOG_FILE" ]; then
    echo "Error: log file not found: $LOG_FILE" >&2
    exit 1
fi

b64_cmd="$(
    grep -F "$PATTERN" "$LOG_FILE" \
        | grep -oE 'cmd=[A-Za-z0-9+/=_-]+' \
        | head -n 1 \
        | sed 's/^cmd=//'
)"

if [ -z "$b64_cmd" ]; then
    echo "Error: no cmd= parameter found for pattern '$PATTERN'" >&2
    exit 1
fi

normalized="$(printf '%s' "$b64_cmd" | tr '_-' '/+')"
pad_len=$(( ${#normalized} % 4 ))
if [ "$pad_len" -eq 2 ]; then
    normalized="${normalized}=="
elif [ "$pad_len" -eq 3 ]; then
    normalized="${normalized}="
fi

printf '%s' "$normalized" | base64 -d > "$OUT_FILE"
printf '\n' >> "$OUT_FILE"
