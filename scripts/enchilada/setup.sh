#!/bin/bash
set -eu
P=/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/enchilada/patch
T=/opt/linux-perpetua
cd "$T"
mkdir -p devices/enchilada
cp "$P/device" devices/enchilada/device
cp "$P/kernel.config" devices/enchilada/kernel.config
cp "$P/sdm845.config" arch/arm64/configs/sdm845.config
python3 /mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/enchilada/scripts/patch_dts.py
echo '== files =='
cat devices/enchilada/device
echo '== config merge =='
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
rm -rf ../build-enchilada
devices/config enchilada ../build-enchilada
echo 'CONFIG DONE'
grep -E '^CONFIG_BUILTIN_DTB_NAME|^CONFIG_DRM_PANEL_SAMSUNG_SOFEF00|^CONFIG_PHY_QCOM_QMP_UFS|^CONFIG_SDM_GCC_845' ../build-enchilada/.config
