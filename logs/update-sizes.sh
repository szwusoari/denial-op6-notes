echo '=== partial file ==='
ls -l /var/cache/pacman/pkg/download-yozoPd/ 2>/dev/null
echo '=== droidloom-image info ==='
pacman -Si droidloom-image 2>/dev/null | grep -E '^(Version|Download Size|Installed Size|Repository)'
echo '=== pending sizes ==='
for p in $(pacman -Qu 2>/dev/null | awk '{print $1}'); do sz=$(pacman -Si "$p" 2>/dev/null | awk -F: '/^Download Size/{gsub(/^ +/,"",$2); print $2}'); printf '%s | %s\n' "$p" "$sz"; done
echo '=== parent chain of pacman ==='
ps -o pid,ppid,args -p 1550,1525 2>/dev/null | cut -c1-220