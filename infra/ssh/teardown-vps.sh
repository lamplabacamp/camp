#!/usr/bin/env bash
# Удаляет unix-юзеров после окончания практики.
# Запуск: sudo ./teardown-vps.sh team-alpha team-beta team-gamma

set -euo pipefail

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 team1 team2 ..." >&2
  exit 1
fi

YEAR="26"

for TEAM_NAME in "$@"; do
  USERNAME="camp${YEAR}-${TEAM_NAME}"
  if id "$USERNAME" &>/dev/null; then
    userdel -r "$USERNAME" 2>/dev/null || true
    echo "Deleted user $USERNAME"
  else
    echo "User $USERNAME not found, skipping"
  fi
done

echo ""
echo "Done. Remaining manual tasks:"
echo "  1. Revoke AI proxy tokens for each team in CLIProxyAPI admin"
echo "  2. Archive or delete team repos in lamp-labs2026 org"
echo "  3. Remove team members from lamp-labs2026 org"
echo "  4. Run pg_dump to save bot DB before shutdown"
