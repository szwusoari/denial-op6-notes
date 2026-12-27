#!/bin/bash
set -e
cd /opt/work/fwdeb
apt-get download linux-firmware-qualcomm-graphics 2>&1 | tail -2
ls -l *.deb
rm -rf q x2; mkdir -p q x2
for d in linux-firmware-qualcomm-graphics_*.deb; do dpkg-deb -x "$d" x2; done
find x2 -name 'a630*' -o -name 'a615*' | head -10
for f in a630_zap.mbn a630_sqe.fw a630_gmu.bin; do
  p=$(find x2 -name "$f" | head -1)
  if [ -n "$p" ]; then cp -v "$p" /opt/work/fw/; fi
done
ls -l /opt/work/fw
file /opt/work/fw/*
