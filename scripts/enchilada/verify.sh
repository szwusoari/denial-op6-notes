#!/bin/bash
set -u
cd /opt/work
K=/opt/build-enchilada/arch/arm64/boot
echo '== Image size =='
ls -l $K/Image
echo '== does Image embed our dtb? =='
grep -c 'oneplus,enchilada' $K/Image || true
grep -c 'fdt-handoff' $K/Image || true
echo '== dtb ours? =='
strings -a $K/dts/qcom/sdm845-oneplus-enchilada.dtb | grep -E 'oneplus,enchilada|fdt-handoff|rdinit' | head
echo '== avbtool info boot_b =='
ls -l avbtool.py 2>/dev/null || echo missing
python3 avbtool.py info_image --image boot_b.img 2>&1 | head -30
