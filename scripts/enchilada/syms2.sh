#!/bin/bash
cd /opt/linux-perpetua
echo '== smbx compatibles =='
grep -n 'compatible' drivers/power/supply/qcom_smbx.c | head -20
echo '== smb2 Kconfig block =='
sed -n '1250,1275p' drivers/power/supply/Kconfig
echo '== WCD934X symbols =='
grep -rn '^config .*WCD934X' drivers/mfd/Kconfig sound/soc/codecs/Kconfig 2>/dev/null | head
echo '== fbcon/framebuffer console in defconfig =='
grep -n 'FRAMEBUFFER_CONSOLE\|FB=' arch/arm64/configs/defconfig | head
echo '== qcom rpmh symbols =='
grep -rn '^config QCOM_RPMH\|^config QCOM_CLK_RPMH\|^config QCOM_COMMAND_DB' drivers/soc/qcom/Kconfig drivers/clk/qcom/Kconfig
echo '== usb dwc3 core in defconfig =='
grep -n 'USB_DWC3\|USB_GADGET\|PHY_QCOM_QMP' arch/arm64/configs/defconfig | head
echo '== power supply bq27xxx in defconfig =='
grep -n 'BQ27\|CHARGER_QCOM' arch/arm64/configs/defconfig | head
