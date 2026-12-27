#!/bin/bash
set -e
cd /opt/linux-perpetua
echo '== compatibles in oneplus-common =='
grep -o 'compatible = "[^"]*"' arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi | sort -u
echo '== compatibles in enchilada =='
grep -o 'compatible = "[^"]*"' arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts | sort -u
echo '== Kconfig symbols =='
for sym in DRM_PANEL_SAMSUNG_SOFEF00 TOUCHSCREEN_STMFTS CHARGER_PMI8998 BATTERY_BQ27XXX_QCOM QCOM_SMB2_QCOM QCOM_SMB2 BQ27XXX_BATTERY QCOM_SPMI_RRADC QCOM_SPMI_HAPTICS; do
  printf '%s: ' "$sym"
  grep -rn "^config $sym\$" drivers/*/*/Kconfig drivers/*/Kconfig 2>/dev/null | head -1 || true
  echo
done
echo '== touchscreen drivers present =='
ls drivers/input/touchscreen | grep -i -E 'stmfts|synaptics|novatek|focaltech' | head
