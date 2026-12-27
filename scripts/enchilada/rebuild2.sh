#!/bin/bash
# Apply pending DTS patches, rebuild, repack the boot image, copy it out.
set -eu
W="/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace"
cd "$W/enchilada/scripts"
python3 patch_ramoops.py
echo "== rebuild =="
bash rebuild.sh 2>&1 | tail -12
echo "== pack =="
bash buildimg.sh 2>&1 | tail -12
cp /opt/work/boot_b-perpetua.img "$W/out/boot_b-perpetua.img"
ls -l "$W/out/boot_b-perpetua.img"
sha256sum "$W/out/boot_b-perpetua.img"
echo "== dts check =="
grep -c 'ecc-size' /opt/linux-perpetua/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi || true
