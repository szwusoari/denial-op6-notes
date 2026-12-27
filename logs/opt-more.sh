echo '=== critical chain ==='; systemd-analyze critical-chain --no-pager 2>/dev/null | head -35
echo '=== running services ==='; systemctl list-units --type=service --state=running --no-legend --plain | awk '{print $1}' | tr '\n' ' '; echo
echo '=== enabled unit files count/big list ==='; systemctl list-unit-files --state=enabled --no-legend --plain | wc -l; systemctl list-unit-files --state=enabled --no-legend --plain | awk '{print $1}' | grep -vE '\.(target|socket|timer)$' | tr '\n' ' '; echo
echo '=== non-kernel warnings this boot ==='; journalctl -b -p warning --no-pager | grep -v ' kernel:' | tail -15 | cut -c1-240
echo '=== orphans ==='; pacman -Qdtq 2>/dev/null | tr '\n' ' '; echo
echo '=== old modules sizes ==='; du -sh /lib/modules/* 2>/dev/null
echo '=== old logs ==='; ls -lh /var/log/last-initramfs-boot.log /var/log/pacman.log 2>/dev/null | head
echo '=== optional services ==='; for u in droidloomd phonewave-droidloom calls-manager denial-portal denial-polkit-agent droidloom-adb-server messages-notifier phonewave-pushd weatherd steinerd hexagonrpcd; do printf '%s=%s ' "$u" "$(systemctl is-active $u 2>/dev/null)"; done; echo