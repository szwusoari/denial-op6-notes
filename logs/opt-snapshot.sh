echo '=== BASIC ==='; date -Is; uptime; uname -r; systemctl is-system-running
echo '--- failed system units:'; systemctl --failed --no-legend --plain | head -10
echo '=== BOOT TIME ==='; systemd-analyze time 2>/dev/null | head -2
echo '--- blame top 15:'; systemd-analyze blame --no-pager 2>/dev/null | head -15
echo '=== USER FAILED ==='; runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus systemctl --user --failed --no-legend --plain 2>/dev/null | head -10
echo '=== RESOURCES ==='; free -h | head -2; cat /proc/loadavg; zramctl 2>/dev/null | head -3; swapon --show 2>/dev/null
df -h / | tail -1
du -sh /var/log/journal /var/cache/pacman/pkg /tmp 2>/dev/null
journalctl --disk-usage 2>/dev/null | tail -1
echo '=== TOP CPU ==='; ps -eo pid,pcpu,pmem,comm,args --sort=-pcpu | head -12 | cut -c1-200
echo '=== TOP RSS ==='; ps -eo pid,rss,comm --sort=-rss | head -12
echo '=== DPU / KERNEL ==='; echo -n 'dpu_errors='; journalctl -b -k --no-pager | grep -c 'dpu error'; echo -n 'kernel_warnings='; journalctl -b -k --no-pager -p warning | wc -l
journalctl -b -k --no-pager -p warning | sed -E 's/^.*kernel: //' | cut -c1-80 | sort | uniq -c | sort -rn | head -10
echo '=== NET / BATTERY ==='; ip -br a | grep wlan0; iw dev wlan0 link 2>/dev/null | head -4
for f in capacity status voltage_now current_now charge_full charge_full_design temp; do printf '%s=' "$f"; cat /sys/class/power_supply/bq27411-0/$f 2>/dev/null; done
echo '=== MISC ==='; systemctl is-active neard 2>&1; timeout 5 droidloomctl status 2>&1 | head -2; timeout 5 dmailctl status 2>&1 | head -6
echo -n 'pacman_orphans='; pacman -Qdtq 2>/dev/null | wc -l
ls /var/cache/pacman/pkg/*.pkg.tar.* 2>/dev/null | wc -l
cat /sys/devices/system/cpu/cpufreq/policy0/scaling_governor /sys/devices/system/cpu/cpufreq/policy4/scaling_governor 2>/dev/null | tr '\n' ' '; echo