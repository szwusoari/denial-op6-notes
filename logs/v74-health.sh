echo '=== v7.4 health ==='
date -Is; uptime; uname -r; systemctl is-system-running
echo 'failed:'; systemctl --failed --no-legend --plain | head -5
echo -n 'dpu_errors='; journalctl -b -k --no-pager | grep -c 'dpu error'
for u in denial hapticd dmail NetworkManager systemd-timesyncd zram-swap neard sshd; do printf '%s=%s ' "$u" "$(systemctl is-active $u 2>/dev/null)"; done; echo
systemd-analyze time 2>/dev/null | head -2
echo '=== audio cards ==='
cat /proc/asound/cards 2>/dev/null | head -6
echo '=== df/mem ==='
df -h / | tail -1; free -h | head -2
echo '=== battery ==='
cat /sys/class/power_supply/bq27411-0/capacity /sys/class/power_supply/bq27411-0/status /sys/class/power_supply/bq27411-0/voltage_now
echo '=== net ==='
ip -br a | head -5