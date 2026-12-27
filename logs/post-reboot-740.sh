echo '=== POST-REBOOT ==='; date -Is; uptime; uname -r; systemctl is-system-running; echo '--- failed:'; systemctl --failed --no-legend --plain | head -10
echo '=== boot info ==='; uptime -s; systemd-analyze time 2>/dev/null | head -2
echo '=== services ==='; for u in denial hapticd dmail NetworkManager systemd-timesyncd zram-swap sshd; do printf '%s=%s ' "$u" "$(systemctl is-active $u 2>/dev/null)"; done; echo
echo '=== user audio ==='; for u in pipewire pipewire-pulse wireplumber; do runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 systemctl --user is-active $u 2>/dev/null | tr '\n' ' '; done; echo
echo '=== dpu ==='; echo -n 'dpu_errors='; journalctl -b -k --no-pager | grep -c 'dpu error'; journalctl -b -k --no-pager -p err | tail -5 | cut -c1-240
echo '=== battery/net/slot ==='; cat /sys/class/power_supply/bq27411-0/capacity /sys/class/power_supply/bq27411-0/status; ip -br a | grep -E 'wlan0'; slot-success status 2>&1 | head -2
echo '=== zram/ucm ==='; zramctl 2>/dev/null | head -2; md5sum /usr/share/alsa/ucm2/Qualcomm/sdm845/HiFi.conf 2>/dev/null
echo '=== audio errors ==='; journalctl -b -k --no-pager | grep -iE 'SLIM_TX.*busy|SLIM_RX.*busy' | tail -3