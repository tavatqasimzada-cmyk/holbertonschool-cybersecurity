#!/bin/bash

USERNAME="$1"
SUDO_FILE="/etc/sudoers.d/junior"

if [ -z "$USERNAME" ]; then
    echo "Usage: $0 <username>"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: Run with sudo"
    exit 1
fi

if ! id "$USERNAME" >/dev/null 2>&1; then
    echo "Error: User does not exist"
    exit 1
fi

printf '%s ALL=(root) /usr/bin/systemctl restart apache2, /usr/bin/journalctl\n' "$USERNAME" > "$SUDO_FILE"

chmod 440 "$SUDO_FILE"

if visudo -c -f "$SUDO_FILE"; then
    echo "Sudo configuration created successfully"
else
    rm -f "$SUDO_FILE"
    echo "Invalid sudoers configuration"
    exit 1
fi
