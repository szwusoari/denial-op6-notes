#!/bin/bash
set -eu
K=/opt/build-enchilada/arch/arm64/boot
dtc -I dtb -O dts -o /opt/work/our.dts "$K/dts/qcom/sdm845-oneplus-enchilada.dtb" 2>/dev/null
echo '== root compatible/model =='
sed -n '1,20p' /opt/work/our.dts
echo '== chosen =='
awk '/chosen \{/,/};/' /opt/work/our.dts | head -30
echo '== ufs / sdhci / usb nodes present =='
grep -nE 'ufshc|sdhc|usb@|dwc3|qcom,smb2|pmi8998|panel' /opt/work/our.dts | head -20
echo '== config: earlycon/debug =='
grep -E '^CONFIG_(SERIAL_QCOM_GENI_CONSOLE|SERIAL_EARLYCON|SERIAL_MSM_CONSOLE|DEBUG_LL|ARM64_PSEUDO_NMI|CMDLINE)' /opt/build-enchilada/.config
