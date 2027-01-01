#!/bin/bash

CONFIG="$1"

if [ -z "$CONFIG" ] || [ ! -f "$CONFIG" ]; then
    echo "Error: Configuration file not found"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: Run with sudo"
    exit 1
fi

BACKUP="${CONFIG}.bak"
cp -p "$CONFIG" "$BACKUP" || exit 1

TEMP=$(mktemp) || exit 1

sed -E '/^[[:space:]]*#?[[:space:]]*(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication)([[:space:]]|$)/Id' "$CONFIG" > "$TEMP" || exit 1

{
    echo "PermitRootLogin no"
    echo "PasswordAuthentication no"
    echo "PubkeyAuthentication yes"
    cat "$TEMP"
} > "$CONFIG"

rm -f "$TEMP"

if sshd -t -f "$CONFIG"; then
    systemctl reload ssh
    echo "SSH configuration hardened successfully"
else
    cp -p "$BACKUP" "$CONFIG"
    echo "Invalid SSH configuration. Original restored."
    exit 1
fi
