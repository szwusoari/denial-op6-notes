echo '=== v7.4 devices/enchilada/kernel.config ==='
cat /opt/linux-perpetua-740/devices/enchilada/kernel.config
echo '=== devices/config head ==='
sed -n '1,80p' /opt/linux-perpetua-740/devices/config 2>/dev/null | cut -c1-200
echo '=== old build config key values ==='
grep -E '^CONFIG_(LOCALVERSION|BUILTIN_DTB_NAME|ARM64_APPENDED_DTB|INITRAMFS_SOURCE|CMDLINE|DEFAULT_HOSTNAME|DEVTMPFS)' /opt/build-enchilada7310/.config | head -20
echo '=== files in /opt/build-enchilada7310 top ==='
ls /opt/build-enchilada7310 | head -20
echo '=== any build script for device in repo? ==='
ls /opt/linux-perpetua-740/devices/boot 2>/dev/null | head