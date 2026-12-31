#!/bin/bash
while IFS= read -r username || [ -n "$username" ]; do
    [ -z "$username" ] && continue
    if id "$username" >/dev/null 2>&1; then
        usermod -L "$username" 2>/dev/null || passwd -l "$username" >/dev/null 2>&1
        echo "User $username locked"
    else
        echo "User $username not found"
    fi
done < "$1"
