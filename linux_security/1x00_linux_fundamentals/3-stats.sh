#!/bin/bash
ls -l "$1" 2>/dev/null | awk 'NR>1 {print $3}' | sort | uniq -c | sort -rn | head -n 1 | awk '{$1=$1; print}'
