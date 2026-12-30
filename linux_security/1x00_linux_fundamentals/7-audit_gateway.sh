#!/bin/bash
set -euo pipefail

AUDITOR="${1:-auditor}"
WRAPPER="/usr/local/bin/audit-read-secret"
TARGET="/var/www/html/secret_config.php"
SUDOERS_FILE="/etc/sudoers.d/audit-read-secret"

cat <<'WRAP' > "$WRAPPER"
#!/bin/sh
exec /bin/cat /var/www/html/secret_config.php
WRAP

chown root:root "$WRAPPER"
chmod 0750 "$WRAPPER"

printf '%s ALL=(root) NOPASSWD: %s\n' "$AUDITOR" "$WRAPPER" > "$SUDOERS_FILE"
chown root:root "$SUDOERS_FILE"
chmod 0440 "$SUDOERS_FILE"

visudo -cf "$SUDOERS_FILE"
