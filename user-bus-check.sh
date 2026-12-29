#!/usr/bin/env bash
# Explain "Failed to connect to bus: No medium found" for a system unit that calls systemd-run --user or
# systemctl --user. Prints the drop-in to add. Read-only.
# Usage: ./user-bus-check.sh <unit.service>
set -euo pipefail
unit=${1:-}
[[ -n $unit ]] || { echo "usage: $0 <unit.service>" >&2; exit 2; }
[[ $(systemctl show -p LoadState --value "$unit") == loaded ]] || { echo "$unit is not loaded" >&2; exit 2; }

user=$(systemctl show -p User --value "$unit"); user=${user:-root}
uid=$(id -u "$user")
env=$(systemctl show -p Environment --value "$unit")
bus=/run/user/$uid/bus
ok=1
echo "unit $unit runs as $user (uid $uid)"
if [[ -S $bus ]]; then echo "ok      $bus exists"
else ok=0; echo "missing $bus: start the user manager with: loginctl enable-linger $user"; fi
if [[ $env == *XDG_RUNTIME_DIR=* ]]; then echo "ok      XDG_RUNTIME_DIR is set in the unit"
else
    ok=0
    cat <<DROPIN
missing XDG_RUNTIME_DIR. Run "systemctl edit $unit" and add:

[Unit]
Wants=user@$uid.service
After=user@$uid.service

[Service]
Environment=XDG_RUNTIME_DIR=/run/user/$uid
Environment=DBUS_SESSION_BUS_ADDRESS=unix:path=$bus
DROPIN
fi
exit $(( 1 - ok ))
