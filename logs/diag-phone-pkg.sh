echo '=== rerun log head ==='
head -35 /tmp/pacman-syu-rerun.log | cut -c1-260
echo '=== pacman log tail ==='
tail -8 /var/log/pacman.log | cut -c1-260
echo '=== phone package files ==='
ls -l /var/cache/pacman/pkg/denial-app-phone* 2>&1
file /var/cache/pacman/pkg/denial-app-phone* 2>/dev/null | cut -c1-220
sha256sum /var/cache/pacman/pkg/denial-app-phone* 2>/dev/null | head -2
echo '=== sync db info ==='
for db in /var/lib/pacman/sync/denial*.db; do if bsdtar -tf "$db" 2>/dev/null | grep -q 'denial-app-phone'; then echo "in $db"; n=$(bsdtar -tf "$db" | grep 'denial-app-phone.*desc$' | head -1); echo "$n"; bsdtar -xOf "$db" "$n" | grep -A1 -E '^%(FILENAME|CSIZE|SHA256SUM|VERSION)%'; fi; done
echo '=== processes ==='; pgrep -a -x pacman || echo no-pacman