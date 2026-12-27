#!/bin/bash
cd /opt/linux-perpetua
echo "=== enchilada dts: display related ==="
grep -n 'display_panel\|mdss_dsi0\|mdss:' arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts | head -30
echo "=== enchilada dts full ==="
cat arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts
echo "=== built dtb: panel node ==="
/usr/bin/dtc -I dtb -O dts ../build-enchilada/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dtb 2>/dev/null | grep -A8 'panel@0' | head -24
echo "=== built dtb: dsi status ==="
/usr/bin/dtc -I dtb -O dts ../build-enchilada/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dtb 2>/dev/null | grep -A3 'dsi@ae94000 {' | head -12
