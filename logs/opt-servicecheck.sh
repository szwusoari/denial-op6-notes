echo '=== op6-modem / dmail ==='; systemctl is-active op6-modem.service; systemctl status op6-modem.service --no-pager -n 4 2>&1 | tail -8; timeout 5 dmailctl status 2>&1 | head -8; ls -l /sys/class/remoteproc/remoteproc*/state 2>/dev/null; for r in /sys/class/remoteproc/remoteproc*; do echo "$(cat $r/name) $(cat $r/state)"; done
echo '=== sysctl ==='; sysctl vm.swappiness vm.vfs_cache_pressure vm.dirty_ratio 2>/dev/null
echo '=== this boot lavender ==='; journalctl -b -k --no-pager | grep -c 'lavender' || true
echo '=== droidloom target wanted state ==='; systemctl is-enabled phonewave-droidloom.service op6-modem.service 2>&1 | head
echo '=== list autostart desktop ==='; ls /home/wusoari/.config/autostart 2>/dev/null | head -10