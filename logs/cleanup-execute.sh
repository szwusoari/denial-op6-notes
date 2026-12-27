set -u
BK=/root/backup-cleanup-20261227-1350
mkdir -p "$BK"
echo '=== BEFORE ==='; systemctl is-system-running; systemctl --failed --no-legend --plain | head -5
echo '=== backup + remove autostart leftover ==='
cp -a /etc/xdg/autostart/geoclue-demo-agent.desktop.disabled "$BK/" && echo backed-up
rm -f /etc/xdg/autostart/geoclue-demo-agent.desktop.disabled && echo removed-autostart-leftover
pacman -Qdtq > "$BK/orphans-before.txt"
echo -n 'orphans before: '; cat "$BK/orphans-before.txt" | tr '\n' ' '; echo
for p in $(cat "$BK/orphans-before.txt"); do pacman -Qi "$p" > "$BK/$p.info" 2>&1 || true; done
echo '=== remove orphans ==='
if [ -s "$BK/orphans-before.txt" ]; then
  pacman -Rns --noconfirm $(cat "$BK/orphans-before.txt") > "$BK/pacman-remove-orphans.log" 2>&1
  echo "pacman_rc=$?"
  tail -25 "$BK/pacman-remove-orphans.log"
fi
echo '=== reset user failed autostart ==='
runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus systemctl --user daemon-reload 2>&1 | head -3
runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus systemctl --user reset-failed 2>&1 | head -5
echo '=== AFTER ==='; systemctl is-system-running; echo 'system failed:'; systemctl --failed --no-legend --plain | head -5
echo 'user failed:'; runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus systemctl --user --failed --no-legend --plain 2>&1 | head -5
echo -n 'orphans after: '; pacman -Qdtq 2>/dev/null | wc -l
ls /etc/xdg/autostart/ | grep -i geoclue || echo 'no geoclue autostart file'
echo '=== still healthy? ==='; echo -n 'dpu_errors='; journalctl -b -k --no-pager | grep -c 'dpu error'; uptime; ip -br a | grep wlan0