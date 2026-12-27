echo '=== now ==='; date -Is; uptime; systemctl is-system-running; systemctl --failed --no-legend --plain | head -3
echo '=== geoclue autostart ==='; ls -la /etc/xdg/autostart/geoclue* 2>&1; sed -n '1,12p' /etc/xdg/autostart/geoclue-demo-agent.desktop.disabled 2>/dev/null
echo '=== orphans detail ==='
for p in $(pacman -Qdtq 2>/dev/null); do pacman -Qi "$p" | grep -E '^(Name|Version|Installed Size|Required By|Optional For|Description)' | tr '\n' ' '; echo; done
echo '=== paccache ==='; command -v paccache || echo no-paccache; pacman -Q paccache 2>&1 | head -2
echo '=== cache breakdown ==='; du -sh /var/cache/pacman/pkg 2>/dev/null; ls -l /var/cache/pacman/pkg | wc -l