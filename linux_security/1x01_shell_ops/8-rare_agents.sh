#!/bin/bash
set -euo pipefail

if [ "$#" -lt 1 ] || [ ! -f "$1" ]; then
    echo "Usage: $0 <access.log>" >&2
    exit 1
fi

awk -F'"' 'NF >= 6 { print $(NF-1) }' "$1" \
    | sort \
    | uniq -c \
    | awk '$1 < 10 { $1=""; sub(/^ /, ""); print }'
