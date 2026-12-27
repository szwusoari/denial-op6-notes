#!/bin/bash
set -eu
# The Windows user directory name is non-ASCII (鏂囨。), which bash cannot be
# trusted to receive verbatim; resolve the workspace through a glob instead.
W=""
for d in /mnt/c/Users/szwusoari/Downloads/*/deepseek-harness/default-workspace; do
  [ -d "$d" ] && W="$d" && break
done
if [ -z "$W" ]; then
  echo "workspace not found"
  exit 1
fi
SRC="$W/enchilada/initramfs"
KDIR=${KDIR:-/opt/build-enchilada7310}
OUT=${OUT:-$KDIR/initramfs}
CPIO=/opt/work/ramdisk_b.cpio
BUSY=/opt/work/device-busybox

if [ ! -s "$CPIO" ]; then
  echo "missing $CPIO"
  exit 1
fi
if [ ! -s "$BUSY" ]; then
  rm -rf /opt/work/rdx && mkdir -p /opt/work/rdx
  ( cd /opt/work/rdx && cpio -id --quiet usr/bin/busybox < "$CPIO" )
  cp /opt/work/rdx/usr/bin/busybox "$BUSY"
  chmod 755 "$BUSY"
fi
file "$BUSY" | head -1

rm -rf "$OUT"
mkdir -p "$OUT"/bin "$OUT"/sbin "$OUT"/dev "$OUT"/proc "$OUT"/sys "$OUT"/newroot "$OUT"/tmp "$OUT"/run "$OUT"/etc
cp "$BUSY" "$OUT"/bin/busybox
chmod 755 "$OUT"/bin/busybox
cp "$SRC/init" "$OUT"/init
chmod 755 "$OUT"/init
mknod -m 600 "$OUT"/dev/console c 5 1
mknod -m 666 "$OUT"/dev/null c 1 3
mknod -m 666 "$OUT"/dev/tty c 5 0
printf '/dev/sda18 /newroot ext4 defaults 0 0\n' > "$OUT"/etc/fstab
# Firmware the built-in drivers need during their probe: the initramfs is the
# root filesystem at that point, so drop the blobs in the standard location.
mkdir -p "$OUT"/lib/firmware/qcom "$OUT"/lib/firmware/qcom/sdm845/OnePlus/enchilada
cp /opt/work/fw/a630_sqe.fw /opt/work/fw/a630_gmu.bin "$OUT"/lib/firmware/qcom/
# The zap shader on retail sdm845 is only accepted by this device's TrustZone
# when it is the stock, device-signed MDT image => ship the split segments as a
# group, qcom_mdt_load() fetches a630_zap.b00/.b01/.b02 from the same directory.
# Ship both names: the PR branch DTS uses a630_zap.mbn, the camera tree .mdt.
cp /opt/work/fwstock/a630_zap.mdt /opt/work/fwstock/a630_zap.b00 \
   /opt/work/fwstock/a630_zap.b01 /opt/work/fwstock/a630_zap.b02 \
   "$OUT"/lib/firmware/qcom/sdm845/OnePlus/enchilada/
cp /opt/work/fwstock/a630_zap.mdt "$OUT"/lib/firmware/qcom/sdm845/OnePlus/enchilada/a630_zap.mbn
ls -lR "$OUT"/lib/firmware
# WCN3990 SNOC glue only; ath10k_core/cfg80211/mac80211 are built into Image.
# It is loaded by /init after the rootfs firmware tree has been bind-mounted.
KREL=$(cat "$KDIR"/include/config/kernel.release 2>/dev/null || echo 7.3.10)
mkdir -p "$OUT"/lib/modules/"$KREL"/extra
src="$KDIR/drivers/net/wireless/ath/ath10k/ath10k_snoc.ko"
if [ -n "$src" ]; then
  cp "$src" "$OUT"/lib/modules/"$KREL"/extra/
  echo "wifi-mod: $(basename "$src")"
else
  echo "warn: ath10k_snoc.ko not found (CONFIG_ATH10K_SNOC=m expected)"
fi
# DSP/QRTR stack: modules, because their .mbn firmwares only appear once the
# rootfs firmware tree is bind-mounted (done by /init right before loading them).
for f in reset-qcom-pdc qrtr qrtr-smd qcom_common qcom_glink_smem qcom_pd_mapper qcom_q6v5 qcom_sysmon qcom_pil_info qmi_tmd qcom_q6v5_pas qcom_q6v5_adsp qcom_q6v5_mss; do
  src=$(find "$KDIR" -name "$f.ko" -not -path "*/initramfs/*" | head -1)
  if [ -n "$src" ]; then
    cp "$src" "$OUT"/lib/modules/"$KREL"/extra/
  else
    echo "warn: missing $f.ko"
  fi
done

# audio stack (built-in SOUND/SND_SOC/QDSP6; these four stay modules)
for f in slim-qcom-ngd-ctrl snd-soc-wcd-classh snd-soc-wcd-mbhc snd-soc-wcd-common snd-soc-rl6231 snd-soc-rt5663 snd-soc-rt5682 snd-soc-qcom-common snd-soc-qcom-sdw snd-soc-wcd934x snd-soc-max98927 snd-soc-sdm845 soundwire-bus; do
  src=$(find "$KDIR" -name "$f.ko" -not -path "*/initramfs/*" | head -1)
  if [ -n "$src" ]; then cp "$src" "$OUT"/lib/modules/"$KREL"/extra/; else echo "warn: missing $f.ko"; fi
done

# WCN3990 Bluetooth over UART (serdev "qcom,wcn3990-bt" on uart6):
# btqca/hci_uart are modules; bluetooth needs crypto ECDH (ecc + ecdh_generic)
# and hci_uart references the generic btbcm helpers at link time.
for f in ecc ecdh_generic bluetooth btbcm btrtl btqca hci_uart rfcomm bnep hidp; do
  src=$(find "$KDIR" -name "$f.ko" -not -path "*/initramfs/*" | head -1)
  if [ -n "$src" ]; then cp "$src" "$OUT"/lib/modules/"$KREL"/extra/; else echo "warn: missing $f.ko"; fi
done
# BT firmware: the DT firmware-name "OnePlus/enchilada/crnv21.bin" is resolved
# under qca/ by hci_qca; the rampatch stays qca/crbtfw21.tlv.
mkdir -p "$OUT"/lib/firmware/qca/OnePlus/enchilada
cp /opt/work/btfw/crnv21.bin "$OUT"/lib/firmware/qca/OnePlus/enchilada/
cp /opt/work/btfw/crbtfw21.tlv "$OUT"/lib/firmware/qca/

depmod -b "$OUT" "$KREL" 2>&1 | head -5 || true
# Drop debug info: the unstripped bluetooth.ko is ~20 MB raw and would push the
# boot image close to the bootloader's limit.
if command -v aarch64-linux-gnu-strip >/dev/null 2>&1; then
  aarch64-linux-gnu-strip --strip-debug "$OUT"/lib/modules/"$KREL"/extra/*.ko 2>/dev/null || true
fi
ls "$OUT"/lib/modules/"$KREL"/extra
cd "$OUT"
find . -print0 | cpio --null -o -H newc --quiet | gzip -9 > /opt/work/initramfs.cpio.gz
ls -l /opt/work/initramfs.cpio.gz
gzip -t /opt/work/initramfs.cpio.gz && echo gzip-ok
