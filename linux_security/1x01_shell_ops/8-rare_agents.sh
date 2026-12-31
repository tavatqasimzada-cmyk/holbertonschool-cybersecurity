#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 1 ] || [ ! -f "$1" ]; then
    echo "Usage: $0 <access.log>" >&2
    exit 1
fi

awk -F'"' 'NF >= 6 { agents[$(NF-1)]++ } END { for (ua in agents) if (agents[ua] < 10) print agents[ua], ua }' "$1" \
    | sort -rn \
    | awk '{ $1=""; sub(/^ /, ""); print }'
