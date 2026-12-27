#!/bin/bash
# Re-merge the device config into the existing build tree and rebuild
# incrementally (do not wipe ../build-enchilada).
set -eu
P=/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/enchilada/patch
T=/opt/linux-perpetua
cd "$T"
cp "$P/kernel.config" devices/enchilada/kernel.config
cp "$P/device" devices/enchilada/device
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
devices/config enchilada ../build-enchilada 2>&1 | tail -5
echo '== key symbols =='
grep -E '^CONFIG_(REGULATOR_QCOM_REFGEN|QCOM_SPMI_ADC5|MFD_WCD934X|SND_SOC_SDM845|U_SERIAL_CONSOLE|BUILTIN_DTB_NAME)' ../build-enchilada/.config
make -j"$(nproc)" O=../build-enchilada Image dtbs 2>&1 | tail -25
echo "EXIT=$?"
ls -la ../build-enchilada/arch/arm64/boot/Image
