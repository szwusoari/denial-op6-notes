c=/opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi
e=/opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts
echo '=== lvs1 mentions ==='; grep -n 'lvs1' $c $e
echo '=== common 60-100 chosen ==='; sed -n '60,105p' $c
echo '=== common wcn3990 230-285 ==='; sed -n '230,285p' $c
echo '=== common regulators end 395-445 ==='; sed -n '395,445p' $c
echo '=== common haptics 660-695 ==='; sed -n '660,695p' $c
echo '=== common sound 755-805 ==='; sed -n '755,805p' $c
echo '=== enchilada 1-50 ==='; sed -n '1,50p' $e
echo '=== enchilada 215-260 ==='; sed -n '215,260p' $e