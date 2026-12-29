# sysadmin-field-checks

Small read-only checks written after real incidents on our own Linux and Proxmox hosts.
Each script prints what it finds and the repair command. None of them changes the system.

| Script | Question it answers | Full guide |
|---|---|---|
| `proxmox-stale-vzdump.sh` | Which containers still carry a `vzdump` snapshot or a lock after a failed backup? | [Proxmox backups that stopped saving](https://neticslabs.com/en/guides/proxmox-backups-stopped-saving-stuck-vzdump-snapshot) |
| `orphan-browser-scopes.sh` | Which old Chromium processes hold the RAM, and which systemd scope owns them? | [Reclaiming the RAM a headless Chromium keeps](https://neticslabs.com/en/guides/headless-chromium-ram-reclaim-systemd-scope) |
| `user-bus-check.sh` | Why does this unit fail with `Failed to connect to bus: No medium found`? | [Adding the user bus to a system unit](https://neticslabs.com/en/guides/systemd-run-user-bus-environment-drop-in) |

Exit codes: 0 nothing found, 1 something to repair, 2 usage error.

Requirements: bash 4 or later, systemd, cgroup v2. The Proxmox check runs as root on a Proxmox VE node.

License: MIT
