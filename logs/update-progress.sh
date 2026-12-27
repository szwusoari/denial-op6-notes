echo '=== process tree / wchan ==='
ps -eo pid,ppid,stat,wchan:28,etimes,args | grep -E 'pacman -Syu|sudo pacman|curl|wget|aria2|alpm' | grep -v grep | cut -c1-260
for p in 1550 1559 1560 1613; do [ -d /proc/$p ] && echo "--- $p: $(tr '\0' ' ' < /proc/$p/cmdline | cut -c1-160)" && cat /proc/$p/wchan 2>/dev/null && echo && grep -E 'State|Threads' /proc/$p/status | head -2; done
echo '=== partial downloads / cache recent ==='
find /var/cache/pacman/pkg -maxdepth 1 -type f -mmin -20 -printf '%TY-%Tm-%Td %TH:%TM %s %f\n' 2>/dev/null | sort | tail -15
ls -la /var/cache/pacman/pkg/*.part 2>&1 | head -10
echo '=== network connections ==='
ss -tpn 2>/dev/null | head -12
echo '=== mirror list head ==='
head -12 /etc/pacman.d/mirrorlist 2>/dev/null | cut -c1-200
echo '=== pending updates (pacman -Qu) ==='
timeout 20 pacman -Qu 2>&1 | cut -c1-200 | head -60