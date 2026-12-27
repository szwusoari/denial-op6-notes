#!/bin/bash
set -eu
# Build the ramdisk and pack the boot image. Environment selectable:
#   KDIR=/opt/build-enchilada7310 (default)   OUTIMG=/opt/work/boot_b-perpetua-7310.img
#   KDIR=/opt/build-rework OUTIMG=/opt/work/boot_b-rework.img
W=""
for d in /mnt/c/Users/szwusoari/Downloads/*/deepseek-harness/default-workspace; do
  [ -d "$d" ] && W="$d" && break
done
if [ -z "$W" ]; then echo "workspace not found"; exit 1; fi
SCRIPTS="$W/enchilada/scripts"
KDIR=${KDIR:-/opt/build-enchilada7310}
export KDIR
export OUT=${OUT:-$KDIR/initramfs}
bash "$SCRIPTS/mkinitramfs.sh"
K=${K:-$KDIR/arch/arm64/boot}
OUTIMG=${OUTIMG:-/opt/work/boot_b-perpetua-7310.img}
python3 "$SCRIPTS/pack_boot.py" \
  --template /opt/work/boot_b.img \
  --kernel "$K/Image" \
  --dtb "$K/dts/qcom/sdm845-oneplus-enchilada.dtb" \
  --ramdisk /opt/work/initramfs.cpio.gz \
  --cmdline "console=ttyGS0 console=tty0 rdinit=/init panic=5 clk_ignore_unused pd_ignore_unused" \
  --name perpetua \
  --out "$OUTIMG"
ls -l "$OUTIMG"
echo '== sanity: header + component magics =='
python3 "$SCRIPTS/layout.py" "$OUTIMG"
