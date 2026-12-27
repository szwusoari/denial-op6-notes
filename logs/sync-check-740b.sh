echo '=== v7.4 kernel: msa-secure-size & cpuidle enchilada ==='
git -C /opt/linux-perpetua-740 grep -n 'msa-secure-size' -- arch/arm64/boot/dts/qcom drivers/net/wireless/ath 2>/dev/null | head -12
ls /opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/ | grep -i 'sdm845-oneplus'
grep -nE 'msa-secure|idle-state|residency|region-name|arm,psci-suspend-param' /opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts /opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi 2>/dev/null | head -20
echo '=== v7.4 AGENTS.md head ==='
sed -n '1,80p' /opt/linux-perpetua-740/AGENTS.md | cut -c1-200
echo '=== devices/enchilada files ==='
ls /opt/linux-perpetua-740/devices/enchilada 2>/dev/null | head -15
echo '=== phonewave our commits since upstream/main ==='
git -C /opt/phonewave-pr log --format='%h %s' upstream/main..devices/enchilada
echo '=== phonewave upstream changed paths overlapping ours? ==='
git -C /opt/phonewave-pr diff --stat upstream/main...devices/enchilada | tail -15
git -C /opt/phonewave-pr log --oneline upstream/main -n 20 | cut -c1-120