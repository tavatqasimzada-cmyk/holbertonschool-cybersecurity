#!/bin/bash

USERNAME="$1"
PUBLIC_KEY="$2"

if [ -z "$USERNAME" ] || [ -z "$PUBLIC_KEY" ]; then
    echo "Usage: $0 <username> <public_key>"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: Run with sudo"
    exit 1
fi

if ! [[ "$USERNAME" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]]; then
    echo "Error: Invalid username"
    exit 1
fi

if ! [[ "$PUBLIC_KEY" =~ ^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256)[[:space:]]+[A-Za-z0-9+/=]+ ]]; then
    echo "Error: Invalid SSH public key"
    exit 1
fi

if id "$USERNAME" >/dev/null 2>&1; then
    echo "Error: User already exists"
    exit 1
fi

useradd -m "$USERNAME" || exit 1
passwd -l "$USERNAME" || exit 1

USER_HOME=$(getent passwd "$USERNAME" | cut -d: -f6)

mkdir -p "$USER_HOME/.ssh"
chmod 700 "$USER_HOME/.ssh"

printf '%s\n' "$PUBLIC_KEY" > "$USER_HOME/.ssh/authorized_keys"
chmod 600 "$USER_HOME/.ssh/authorized_keys"

chown -R "$USERNAME:$USERNAME" "$USER_HOME/.ssh"

echo "User $USERNAME onboarded successfully"
