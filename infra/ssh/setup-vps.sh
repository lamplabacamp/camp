#!/usr/bin/env bash
# Создаёт unix-юзеров для команд практики, выводит JSON с паролями.
# Запуск: sudo ./setup-vps.sh team-alpha team-beta team-gamma

set -euo pipefail

YEAR="26"
TMPFILE=$(mktemp)
echo "[]" > "$TMPFILE"

for TEAM_NAME in "$@"; do
  USERNAME="camp${YEAR}-${TEAM_NAME}"
  PASSWORD=$(openssl rand -base64 12 | tr -d '/+=' | head -c 16)

  if id "$USERNAME" &>/dev/null; then
    echo "User $USERNAME already exists, skipping creation" >&2
  else
    useradd -m -s /bin/bash "$USERNAME"
    echo "$USERNAME:$PASSWORD" | chpasswd
    chmod 700 "/home/$USERNAME"
    echo "Created user $USERNAME" >&2
  fi

  python3 - "$TMPFILE" "$TEAM_NAME" "$USERNAME" "$PASSWORD" <<'PYEOF'
import sys, json
tmpfile, team, user, pwd = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
with open(tmpfile) as f: data = json.load(f)
data.append({"teamName": team, "vpsUser": user, "vpsPassword": pwd})
with open(tmpfile, 'w') as f: json.dump(data, f, indent=2)
PYEOF
done

cat "$TMPFILE"
rm "$TMPFILE"
