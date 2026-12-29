#!/usr/bin/env bash
# Find Chromium or Chrome processes older than N hours and the systemd unit or scope that owns them.
# Read-only: it prints one stop command per user scope and runs none of them.
# Usage: ./orphan-browser-scopes.sh [hours]   (default 6)
set -euo pipefail
hours=${1:-6}
[[ $hours =~ ^[0-9]+$ ]] || { echo "usage: $0 [hours]" >&2; exit 2; }

[[ -r /proc/pressure/memory ]] && echo "memory pressure: $(grep '^full' /proc/pressure/memory)"

declare -A count=() rss=()
while read -r pid age kb comm; do
    [[ $comm =~ ^(chrome|chromium|headless_shell|chrome-headless) ]] || continue
    (( age >= hours * 3600 )) || continue
    cg=$(sed -n 's/^0:://p' "/proc/$pid/cgroup" 2>/dev/null) || continue
    [[ -n $cg ]] || continue
    count[$cg]=$(( ${count[$cg]:-0} + 1 ))
    rss[$cg]=$(( ${rss[$cg]:-0} + kb ))
done < <(ps -eo pid=,etimes=,rss=,comm=)

if (( ${#count[@]} == 0 )); then echo "No browser process older than $hours h."; exit 0; fi
for cg in "${!count[@]}"; do
    echo "${count[$cg]} processes, $(( ${rss[$cg]} / 1024 )) MB resident (shared pages counted several times): $cg"
    unit=${cg##*/}
    if [[ $unit == *.scope && $cg =~ user@([0-9]+)\.service ]]; then
        uid=${BASH_REMATCH[1]}
        echo "  as uid $uid: XDG_RUNTIME_DIR=/run/user/$uid systemctl --user stop '$unit'"
    fi
done
exit 1
