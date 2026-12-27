echo '=== AFTER UPDATE ==='; date -Is; uptime; uname -r; systemctl is-system-running
echo '--- failed:'; systemctl --failed --no-legend --plain | head -10
echo '=== pacman log ==='
grep '2026-12-27' /var/log/pacman.log | grep -E 'upgraded|installed|removed|transaction completed' | tail -35 | cut -c1-200
echo '=== key package versions ==='
pacman -Q denial denial-flutter-engine droidloom-runtime dmail alsa-ucm-phonewave braun 2>&1 | head
echo '=== audio services ==='
for u in wireplumber pipewire pipewire-pulse; do runuser -u wusoari -- env XDG_RUNTIME_DIR=/run/user/1000 systemctl --user is-active $u 2>/dev/null | tr '\n' ' '; done; echo
echo '=== UCM file ==='
ls -l /usr/share/alsa/ucm2/Qualcomm/sdm845/HiFi.conf /usr/share/alsa/ucm2/Qualcomm/sdm845/enchilada/HiFi.conf 2>&1
wc -c /usr/share/alsa/ucm2/Qualcomm/sdm845/HiFi.conf 2>/dev/null; md5sum /usr/share/alsa/ucm2/Qualcomm/sdm845/HiFi.conf 2>/dev/null
echo '=== braun ==='
ls -l /usr/bin/braun* 2>/dev/null | head
echo '=== modem-setup ==='
grep -nE '4080000|mba\.mbn|name.*modem' /usr/lib/dmail/modem-setup | head -8
echo '=== droidloom ==='
timeout 5 droidloomctl status 2>&1 | head -2
echo '=== kernel dpu/cur ==='
echo -n 'dpu_errors='; journalctl -b -k --no-pager | grep -c 'dpu error'
echo '=== battery ==='; cat /sys/class/power_supply/bq27411-0/capacity /sys/class/power_supply/bq27411-0/status