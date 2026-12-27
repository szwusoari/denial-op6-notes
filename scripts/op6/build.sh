#!/usr/bin/env bash
# Build the Perpetua 7.3.10 kernel for the OnePlus 6 (enchilada) inside WSL2 (distro: DSH).
# Usage:  wsl -d DSH -- bash /mnt/c/.../tools/op6/build.sh
# Env:    SRC=/opt/linux-perpetua-7310  BUILD=/opt/build-enchilada7310  JOBS=18
#         OUT=/opt/work/boot_b-perpetua-7310.img
# Note: the kernel version comes from the source tree (7.3.10 + local patches); the
#       DTB is built-in (CONFIG_BUILTIN_DTB_NAME), so Image must be rebuilt for DTS changes.
set -euo pipefail
WS=$(ls -d /mnt/c/Users/szwusoari/Downloads/*/deepseek-harness/default-workspace | head -1)
SRC=${SRC:-/opt/linux-perpetua-7310}
BUILD=${BUILD:-/opt/build-enchilada7310}
JOBS=${JOBS:-18}
OUT=${OUT:-/opt/work/boot_b-perpetua-7310.img}

# 1) config: reuse the existing 7.3.10 config if present, otherwise seed from the
#    previous build's .config and refresh with olddefconfig. (Do NOT overwrite
#    with enchilada/patch/kernel.config: that fragment is the pre-7.3.10 one.)
mkdir -p "$BUILD"
if [ ! -f "$BUILD/.config" ]; then
  cp /opt/build-enchilada/.config "$BUILD/.config"
fi
cd "$SRC"
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
make O="$BUILD" olddefconfig >/opt/build.log 2>&1
grep -E '^CONFIG_(SND_SOC_SDM845|QCOM_LMH|INPUT_QCOM_PMI8998_HAPTICS|SND_SOC_WCD934X|SND_SOC_MAX98927|ATH10K_SNOC|BUILTIN_DTB_NAME)=' "$BUILD/.config" || true

# 2) kernel + dtbs + modules
make -j"$JOBS" O="$BUILD" Image dtbs modules 2>&1 | tail -5
ls -l "$BUILD/arch/arm64/boot/Image" || exit 1

# 3) boot.img (kernel + builtin dtb + initramfs), see enchilada/scripts/buildimg.sh
KDIR="$BUILD" OUTIMG="$OUT" bash "$WS/enchilada/scripts/buildimg.sh"
sha256sum "$OUT"
# Do not overwrite the known-good images in out/artifacts; write the new build under a fresh name.
cp -f "$OUT" "$WS/out/artifacts/boot_b-perpetua-new.img"
( cd "$WS/out/artifacts" && sha256sum boot_b-perpetua-new.img > SHA256SUMS.new )
echo "done -> out/artifacts/boot_b-perpetua-new.img (verify hash; known-good images untouched)"
