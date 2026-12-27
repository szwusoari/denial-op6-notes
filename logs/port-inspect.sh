echo '=== v7.4 already has? ==='
for f in drivers/input/misc/qcom-pmi8998-haptics.c include/dt-bindings/input/qcom,haptics.h Documentation/devicetree/bindings/input/qcom,pmi8998-haptics.yaml; do
  [ -e "/opt/linux-perpetua-740/$f" ] && echo "YES $f" || echo "no  $f"
done
echo '--- v7.4 dts haptics lines ---'
grep -nE 'pmi8998.haptics|haptics' /opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi | head -12
echo '--- compare local haptic files with v7.4 ---'
for f in drivers/input/misc/qcom-pmi8998-haptics.c include/dt-bindings/input/qcom,haptics.h arch/arm64/boot/dts/qcom/pmi8998.dtsi; do
  if [ -e "/opt/linux-perpetua-740/$f" ]; then cmp -s "/opt/linux-perpetua-7310/$f" "/opt/linux-perpetua-740/$f" && echo "SAME $f" || echo "DIFF $f $(diff -u /opt/linux-perpetua-740/$f /opt/linux-perpetua-7310/$f | wc -l) lines"; else echo "MISSING-v74 $f"; fi
done
echo '=== generate local diffs 7.3.10 vs pristine ==='
mkdir -p /tmp/lp-diffs
for f in Documentation/devicetree/bindings/mfd/qcom,spmi-pmic.yaml MAINTAINERS arch/arm64/boot/dts/qcom/pmi8998.dtsi arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts drivers/input/misc/Kconfig drivers/input/misc/Makefile drivers/net/wireless/ath/ath10k/snoc.c drivers/power/supply/bq27xxx_battery.c drivers/power/supply/qcom_smbx.c sound/soc/codecs/wcd934x.c sound/soc/qcom/sdm845.c; do
  out="/tmp/lp-diffs/$(echo "$f" | tr '/' '_').diff"
  diff -u "/opt/pristine-7310/$f" "/opt/linux-perpetua-7310/$f" > "$out" || true
  printf '%5d %s\n' "$(wc -l < "$out")" "$f"
done
ls -l /tmp/lp-diffs | tail -3