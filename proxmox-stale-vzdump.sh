#!/usr/bin/env bash
# List Proxmox VE containers that still carry a "vzdump" snapshot or a lock from a failed backup.
# Read-only: it prints the repair commands and runs none of them.
# Usage: ./proxmox-stale-vzdump.sh   (root on a Proxmox VE node)
set -euo pipefail
command -v pct >/dev/null || { echo "pct not found: run this on a Proxmox VE node" >&2; exit 2; }

found=0
while read -r id; do
    config=$(pct config "$id")
    lock=$(awk '$1 == "lock:" {print $2}' <<<"$config")
    snap=$(pct listsnapshot "$id" | grep -Ew 'vzdump' || true)
    [[ -z $lock && -z $snap ]] && continue
    found=1
    echo "CT $id: lock=${lock:-none} vzdump-snapshot=$([[ -n $snap ]] && echo yes || echo no)"
    [[ -n $lock ]] && echo "  after checking that no backup is running: pct unlock $id"
    [[ -n $snap ]] && echo "  pct delsnapshot $id vzdump --force"
done < <(pct list | awk 'NR > 1 {print $1}')

[[ $found -eq 0 ]] && echo "No container with a leftover vzdump snapshot or a lock."
exit "$found"
