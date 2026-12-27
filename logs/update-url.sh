echo '=== droidloom repo ==='
cat /etc/pacman.d/droidloom.conf 2>/dev/null | cut -c1-220
echo '=== URL ==='
pacman -Sp droidloom-image 2>/dev/null | tail -2
echo '=== part now ==='; date -Is; ls -l /var/cache/pacman/pkg/download-yozoPd/*.part 2>/dev/null
echo '=== cached denial/etc? ==='; ls /var/cache/pacman/pkg/ | grep -E '^(denial-0\.7\.12|denial-flutter-engine|denial-app-camera|vector5)' | head -10
echo '=== uptime ==='; uptime