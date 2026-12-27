#!/bin/bash
mkdir -p /opt/work/fw
cd /opt/work/fw || exit 1
BASE=https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/qcom
for f in a630_sqe.fw a630_zap.mbn a630_gmu.bin; do
  curl -sSL --max-time 90 -o "$f" "$BASE/$f"
  printf '%s %s\n' "$f" "$(stat -c%s "$f" 2>/dev/null)"
done
ls -l
