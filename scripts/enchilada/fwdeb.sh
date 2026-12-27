#!/bin/bash
set -e
mkdir -p /opt/work/fwdeb
cd /opt/work/fwdeb
if [ ! -f linux-firmware_*.deb ]; then
  apt-get download linux-firmware 2>&1 | tail -2
fi
ls -l *.deb
rm -rf x
mkdir x
dpkg-deb -x linux-firmware_*.deb x
ls -l x/lib/firmware/qcom/ | head -20
for f in a630_zap.mbn a630_sqe.fw a630_gmu.bin; do
  if [ -f "x/lib/firmware/qcom/$f" ]; then cp -v "x/lib/firmware/qcom/$f" /opt/work/fw/; fi
done
ls -l /opt/work/fw
file /opt/work/fw/*
