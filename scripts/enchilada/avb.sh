#!/bin/bash
set -eu
cd /opt/work
if [ ! -f avbtool.py ]; then
  curl -sL -o avb.b64 'https://android.googlesource.com/platform/external/avb/+/refs/heads/main/avbtool?format=TEXT'
  base64 -d avb.b64 > avbtool.py
  chmod +x avbtool.py
fi
wc -l avbtool.py
python3 avbtool.py info_image --image boot_b.img | head -40
