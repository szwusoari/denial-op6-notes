echo '=== cache for orphans ==='
for p in libnewt librist libteam mobile-broadband-provider-info zenity; do ls -1 /var/cache/pacman/pkg/${p}-*.pkg.tar.* 2>/dev/null | grep -v '\.sig$' | tail -1; done
echo '=== references ==='
grep -rIl 'mobile-broadband-provider-info' /usr/lib/dmail /etc/dmail /usr/share/dmail /usr/lib/denial-apps /usr/local/bin /usr/bin 2>/dev/null | head -5
grep -rIl 'zenity' /usr/lib/droidloom /usr/lib/denial-apps /usr/local/bin /usr/bin/droidloomctl 2>/dev/null | head -5
echo '=== ownership of autostart file ==='
pacman -Qo /etc/xdg/autostart/geoclue-demo-agent.desktop.disabled 2>&1 | head -2