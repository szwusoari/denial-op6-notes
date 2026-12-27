#!/bin/bash
set -u
cd /opt/work
rm -f avb.b64 avbtool.py
for u in \
  https://raw.githubusercontent.com/LineageOS/android_external_avb/lineage-22.0/avbtool \
  https://raw.githubusercontent.com/LineageOS/android_external_avb/lineage-21.0/avbtool \
  https://raw.githubusercontent.com/AOSPA/android_external_avb/master/avbtool ; do
  code=$(curl -sL -o avbtool.py -w '%{http_code}' "$u")
  size=$(wc -c < avbtool.py)
  echo "$code $size $u"
  if [ "$code" = "200" ] && [ "$size" -gt 100000 ]; then
    break
  fi
done
head -3 avbtool.py
python3 avbtool.py version 2>&1 | head -3
