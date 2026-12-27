echo '=== before kill ==='; pgrep -a -x pacman; date -Is
for p in $(pgrep -x pacman); do kill -TERM "$p" 2>/dev/null; done
sleep 2
echo '=== after kill ==='; pgrep -a -x pacman || echo 'no pacman process'
ps -eo pid,stat,args | grep -E 'sudo pacman -Syu|pacman -Syu' | grep -v grep | head -5
echo '=== lock ==='; ls -l /var/lib/pacman/db.lck 2>&1
if ! pgrep -x pacman >/dev/null; then rm -f /var/lib/pacman/db.lck; echo removed-lock-if-any; fi
if [ -d /var/cache/pacman/pkg/download-yozoPd ] && ! pgrep -x pacman >/dev/null; then mv /var/cache/pacman/pkg/download-yozoPd /tmp/old-download-yozoPd.$$ && echo moved-old-download-dir; fi
ls -l /var/cache/pacman/pkg/droidloom-image-0.1.0-74-aarch64.pkg.tar.zst
tail -4 /var/log/pacman.log | cut -c1-220
echo '=== pacman cache key packages ==='
ls /var/cache/pacman/pkg/ | grep -E '^(denial-0\.7\.12|denial-flutter-engine-.*0\.7\.12|denial-app-(camera|clock|files|gallery|packages|sensors)-.*r329)' | sort | head -30