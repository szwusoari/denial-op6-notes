#!/bin/bash
set -u
cd /opt/work
curl -sL -o APKINDEX.tar.gz https://dl-cdn.alpinelinux.org/alpine/v3.20/main/aarch64/APKINDEX.tar.gz
ls -l APKINDEX.tar.gz
tar -xzf APKINDEX.tar.gz -C /opt/work APKINDEX 2>/dev/null
ver=$(awk '/^P:busybox-static$/{f=1} f&&/^V:/{print substr($0,3); exit}' APKINDEX)
echo "version: $ver"
base=https://dl-cdn.alpinelinux.org/alpine/v3.20/main/aarch64
code=$(curl -sL -o busybox-static.apk -w '%{http_code}' "$base/busybox-static-$ver.apk")
echo "$code $(wc -c < busybox-static.apk)"
rm -rf apkx && mkdir -p apkx && tar -xzf busybox-static.apk -C apkx 2>/dev/null
ls apkx/bin 2>/dev/null | head
if [ -f apkx/bin/busybox.static ]; then
  cp apkx/bin/busybox.static /opt/work/device-busybox
  chmod 755 /opt/work/device-busybox
fi
file /opt/work/device-busybox | head -1
