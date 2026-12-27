echo '=== pkg cache recent ==='
ls -lat /var/cache/pacman/pkg | head -12
find /var/cache/pacman /tmp -maxdepth 2 -newermt '2026-12-27 13:23' -type f -printf '%TY-%Tm-%Td %TH:%TM %s %p\n' 2>/dev/null | sort | tail -12
echo '=== fd of pacman child 1613 ==='
ls -l /proc/1613/fd 2>/dev/null | tail -15
echo '=== IO sample 5s ==='
cat /proc/1613/io 2>/dev/null | grep -E 'rchar|wchar|read_bytes|write_bytes'
cat /proc/net/dev | grep wlan0
sleep 5
cat /proc/1613/io 2>/dev/null | grep -E 'rchar|wchar|read_bytes|write_bytes'
cat /proc/net/dev | grep wlan0
echo '=== repos ==='
grep -nE '^\[|^Server|^Include' /etc/pacman.conf | tail -30
echo '=== status now ==='; date -Is; tail -3 /var/log/pacman.log | cut -c1-260