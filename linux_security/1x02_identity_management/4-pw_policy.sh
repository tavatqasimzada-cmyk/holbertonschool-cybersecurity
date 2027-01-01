#!/bin/bash
PACKAGE="$1"
PAM_FILE="$2"

if [ -z "$1" ] || [ -z "$2" ]; then
    echo "Usage: $0 <package> <pam-file>"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: Run with sudo"
    exit 1
fi

if ! dpkg -s "$1" >/dev/null 2>&1; then
    apt-get update
    apt-get install -y ${1} || exit 1
fi

if [ ! -f "$2" ]; then
    echo "Error: PAM configuration file not found"
    exit 1
fi

cp -p "$2" "$2.bak"

if grep -q 'pam_pwquality.so' "$2"; then
    sed -i '/pam_pwquality.so/c\password requisite pam_pwquality.so retry=3 minlen=12 minclass=3' "$2"
else
    sed -i '/^password.*pam_unix.so/i password requisite pam_pwquality.so retry=3 minlen=12 minclass=3' "$2"
fi

if ! grep -q 'pam_pwquality.so.*minlen=12.*minclass=3' "$2"; then
    cp -p "$2.bak" "$2"
    echo "Error: PAM configuration failed"
    exit 1
fi

echo "Password policy configured successfully"
