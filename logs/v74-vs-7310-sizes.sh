for f in sound/soc/codecs/wcd934x.c sound/soc/qcom/sdm845.c drivers/net/wireless/ath/ath10k/snoc.c arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts drivers/power/supply/bq27xxx_battery.c drivers/power/supply/qcom_smbx.c; do
 n=$(diff -u /opt/linux-perpetua-740/$f /opt/linux-perpetua-7310/$f | wc -l)
 printf '%6d %s\n' "$n" "$f"
done
echo '=== old 7310 set_channel_map ==='
grep -n 'static int wcd934x_set_channel_map' /opt/linux-perpetua-7310/sound/soc/codecs/wcd934x.c
sed -n '1880,1960p' /opt/linux-perpetua-7310/sound/soc/codecs/wcd934x.c | head -85