#!/bin/bash
cd /opt/linux-perpetua
for sym in SDM_GCC_845 SDM_DISPCC_845 SDM_GPUCC_845 SDM_LPASSCC_845 SDM_VIDEOCC_845 SDM_VIDEOCC_845 PINCTRL_SDM845 INTERCONNECT_QCOM_SDM845 PHY_QCOM_QMP_UFS PHY_QCOM_QUSB2 DRM_PANEL_SAMSUNG_SOFEF00 BACKLIGHT_QCOM_WLED RMI4_I2C RMI4_F12 BATTERY_BQ27XXX BATTERY_BQ27XXX_I2C CHARGER_PMI8998 QCOM_SMB2 MFD_WCD9340 SND_SOC_SDM845 SND_SOC_WCD934X QCOM_Q6V5_PAS QCOM_CLK_RPMH QCOM_RPMH QCOM_COMMAND_DB QCOM_SMEM VIRTIO_PMEM_DEV RPMH_RSC SDM845_LLCC QCOM_LLCC; do
  hit=$(grep -rln "^config $sym\$" drivers/ arch/ sound/ 2>/dev/null | head -1)
  printf '%-28s %s\n' "$sym" "${hit:-MISSING}"
done
echo '== power supply qcom files =='
ls drivers/power/supply | grep -i qcom
echo '== Kconfig names containing PMI8998 =='
grep -rn "PMI8998" drivers/power/supply/Kconfig drivers/iio/adc/Kconfig drivers/mfd/Kconfig 2>/dev/null | head
echo '== smb2 Kconfig =='
grep -rn "SMB2\|smb2" drivers/power/supply/Kconfig | head
