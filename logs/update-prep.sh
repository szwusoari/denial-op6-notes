echo '=== download dir contents/size ==='
ls -la /var/cache/pacman/pkg/download-yozoPd | wc -l
du -sh /var/cache/pacman/pkg/download-yozoPd
echo '--- complete files only in temp dir (not in main cache) ---'
cd /var/cache/pacman/pkg/download-yozoPd || exit 1
for f in *; do case "$f" in *.part) continue;; esac; [ -e "../$f" ] || echo "ONLY_TEMP $f $(stat -c%s "$f")"; done | head -40
echo '--- temp files total (non-part) ---'
find . -maxdepth 1 -type f ! -name '*.part' -printf '%s\n' | awk '{s+=$1} END{print s}'
echo '=== sync db entry ==='
bsdtar -tf /var/lib/pacman/sync/droidloom.db 2>/dev/null | grep 'droidloom-image' | head
bsdtar -xOf /var/lib/pacman/sync/droidloom.db 'droidloom-image-0.1.0-74/desc' 2>/dev/null | head -40