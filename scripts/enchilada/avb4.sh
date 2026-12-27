#!/bin/bash
set -u
cd /opt/work
for u in \
  https://raw.githubusercontent.com/aosp-mirror/platform_external_avb/master/avbtool \
  https://raw.githubusercontent.com/aosp-mirror/platform_external_avb/main/avbtool \
  https://raw.githubusercontent.com/cubinator/avbtool/master/avbtool ; do
  code=$(curl -sL -o avbtool.py -w '%{http_code}' "$u")
  size=$(wc -c < avbtool.py)
  echo "$code $size $u"
  if [ "$code" = "200" ] && [ "$size" -gt 50000 ]; then break; fi
done
head -3 avbtool.py
python3 avbtool.py version 2>&1 | head -3
echo '== info boot_b =='
python3 avbtool.py info_image --image boot_b.img 2>&1 | head -40
