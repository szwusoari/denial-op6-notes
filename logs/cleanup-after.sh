echo '=== removal log head ==='
BK=/root/backup-cleanup-20261227-1350
head -30 "$BK/pacman-remove-orphans.log"
echo '=== removed package list ==='
grep -E '^removing ' "$BK/pacman-remove-orphans.log" | sed 's/^removing //' | tr '\n' ' '; echo
echo '=== pacman DB check ==='
pacman -Dk 2>&1 | tail -5
echo '=== current state ==='
date -Is; uptime; systemctl is-system-running; systemctl --failed --no-legend --plain | head -3
for u in denial hapticd dmail NetworkManager systemd-timesyncd zram-swap sshd; do printf '%s=%s ' "$u" "$(systemctl is-active $u 2>/dev/null)"; done; echo
for u in pipewire pipewire-pulse wireplumber; do runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 systemctl --user is-active $u 2>/dev/null | tr '\n' ' '; done; echo
echo -n 'dpu_errors='; journalctl -b -k --no-pager | grep -c 'dpu error'
echo -n 'user_failed='; runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus systemctl --user --failed --no-legend --plain 2>/dev/null | wc -l
echo '=== denial/ffmpeg deps quick ==='
pacman -Qi denial 2>/dev/null | grep -E '^Depends On' | cut -c1-500