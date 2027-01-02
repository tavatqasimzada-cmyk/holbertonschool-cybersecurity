#!/bin/bash

USERNAME="$1"
SUDO_FILE="/etc/sudoers.d/junior"

if [ -z "$USERNAME" ]; then
    echo "Usage: $0 <username>"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: Run as root"
    exit 1
fi

if ! [[ "$USERNAME" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]]; then
    echo "Error: Invalid username"
    exit 1
fi

printf '%s ALL=(root) /usr/bin/systemctl restart apache2, /usr/bin/journalctl\n' "$USERNAME" > "$SUDO_FILE"

chmod 440 "$SUDO_FILE"

if visudo -c -f "$SUDO_FILE"; then
    echo "Privilege configuration created successfully"
else
    rm -f "$SUDO_FILE"
    echo "Invalid configuration"
    exit 1
fi
