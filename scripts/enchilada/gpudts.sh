#!/bin/bash
cd /opt/linux-perpetua || exit 1
echo "=== opp-level in sdm845.dtsi ==="
grep -n 'opp-level' arch/arm64/boot/dts/qcom/sdm845.dtsi | head -30
echo "=== gpu node ==="
grep -n 'gpu: gpu@5000000' arch/arm64/boot/dts/qcom/sdm845.dtsi
echo "=== gpu opp table block ==="
sed -n '/gpu_opp_table\|opp-table {/,/^\t\t};/p' arch/arm64/boot/dts/qcom/sdm845.dtsi | head -60
echo "=== gmu node ==="
grep -n 'gmu@506a000' -A12 arch/arm64/boot/dts/qcom/sdm845.dtsi
