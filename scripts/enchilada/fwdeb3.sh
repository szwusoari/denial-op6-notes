#!/bin/bash
set -e
cd /opt/work/fwdeb
rm -rf fw2; mkdir -p fw2
cp x2/lib/firmware/qcom/a630_gmu.bin.zst x2/lib/firmware/qcom/a630_sqe.fw.zst fw2/
cp x2/lib/firmware/qcom/sdm845/a630_zap.mbn.zst fw2/
cd fw2
for z in *.zst; do zstd -d -f "$z" -o "${z%.zst}" >/dev/null; done
ls -l
for f in a630_zap.mbn a630_sqe.fw a630_gmu.bin; do cp -v "$f" /opt/work/fw/; done
file /opt/work/fw/*
