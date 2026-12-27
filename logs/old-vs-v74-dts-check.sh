echo '=== old 7310 lvs1 mentions ==='
grep -n 'lvs1' /opt/linux-perpetua-7310/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi /opt/linux-perpetua-7310/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts
echo '=== old 7310 enchilada sound block ==='
grep -n -A10 '^&sound {' /opt/linux-perpetua-7310/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts
echo '=== old 7310 common sound block first 20 after &sound ==='
grep -n -A20 '^&sound {' /opt/linux-perpetua-7310/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi | head -24
echo '=== old 7310 enchilada -> includes status ==='
grep -n 'touchscreen-y-mm\|clip-x-high\|clip-y-high' /opt/linux-perpetua-7310/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi /opt/linux-perpetua-7310/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts