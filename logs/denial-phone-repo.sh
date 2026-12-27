echo '=== repo config ==='
grep -rn 'denial-phone' /etc/pacman.conf /etc/pacman.d/ 2>/dev/null | head -10 | cut -c1-240
for f in /etc/pacman.d/denial*.conf; do echo "--- $f"; grep -vE '^\s*#|^\s*$' "$f" | head -12 | cut -c1-200; done