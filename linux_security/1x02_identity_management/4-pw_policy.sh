#!/bin/bash

PACKAGE="$1"
PAM_FILE="$2"

if [ -z "$PACKAGE" ] || [ -z "$PAM_FILE" ]; then
    echo "Usage: $0 <package> <pam-file>"
    exit 1
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: Run with sudo"
    exit 1
fi

if ! dpkg -s "$PACKAGE" >/dev/null 2>&1; then
    apt-get update
    apt-get install -y "$PACKAGE" || exit 1
fi

if [ ! -f "$PAM_FILE" ]; then
    echo "Error: PAM configuration file not found"
    exit 1
fi

cp -p "$PAM_FILE" "$PAM_FILE.bak"

if grep -q 'pam_pwquality.so' "$PAM_FILE"; then
    sed -i '/pam_pwquality.so/c\password requisite pam_pwquality.so retry=3 minlen=12 minclass=3' "$PAM_FILE"
else
    sed -i '/^password.*pam_unix.so/i password requisite pam_pwquality.so retry=3 minlen=12 minclass=3' "$PAM_FILE"
fi

if ! grep -q 'pam_pwquality.so.*minlen=12.*minclass=3' "$PAM_FILE"; then
    cp -p "$PAM_FILE.bak" "$PAM_FILE"
    echo "Error: PAM configuration failed"
    exit 1
fi

echo "Password policy configured successfully"
