echo '=== before ==='; date -Is; pgrep -a -x pacman 2>/dev/null | head -5; ls -l /var/cache/pacman/pkg/download-yozoPd/*.part 2>/dev/null
cd /var/cache/pacman/pkg/download-yozoPd || exit 0
n=0
for f in *; do case "$f" in *.part) continue;; esac; if [ ! -e "../$f" ]; then cp -a "$f" ../ && n=$((n+1)); fi; done
echo "copied_to_main=$n"
echo '=== main cache new files ==='; ls -l /var/cache/pacman/pkg/ | grep -E '2026\.12\.2[456]|0\.1\.0-74|3\.2\.2|0\.8\.11' | tail -8