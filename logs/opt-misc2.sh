echo '=== droidloom unit ==='; systemctl is-active phonewave-droidloom.service; systemctl status phonewave-droidloom.service --no-pager -n 12 2>&1 | tail -16; journalctl -b -u phonewave-droidloom.service --no-pager -n 10 | cut -c1-240
echo '=== geoclue autostart files ==='; ls -la /etc/xdg/autostart 2>/dev/null | grep -i geoclue; ls -la /home/wusoari/.config/autostart 2>/dev/null | head -5
echo '=== lavender count ==='; journalctl -b -k --no-pager | grep 'lavender-trace' | head -2 | cut -c1-200
echo '=== bluetooth dir mode ==='; stat -c '%a %n' /var/lib/bluetooth 2>/dev/null
echo '=== uptime now ==='; uptime; date -Is