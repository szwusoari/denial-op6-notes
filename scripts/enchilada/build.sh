#!/bin/bash
set -eu
cd /opt/linux-perpetua
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
JOBS=$(nproc)
echo "building with $JOBS jobs"
make -j"$JOBS" O=../build-enchilada Image dtbs 2>&1 | tee /opt/build.log | grep -E 'error|Error|warning: .*dtb|Image|DTB ' | tail -40
echo "EXIT=$?"
ls -la ../build-enchilada/arch/arm64/boot/Image ../build-enchilada/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dtb 2>/dev/null || true
