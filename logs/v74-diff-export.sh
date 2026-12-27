D=/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/out/logs/lp-v74-vs-7310
mkdir -p $D
for f in sound/soc/codecs/wcd934x.c sound/soc/qcom/sdm845.c drivers/net/wireless/ath/ath10k/snoc.c arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts drivers/power/supply/bq27xxx_battery.c drivers/power/supply/qcom_smbx.c; do
  out="$D/$(echo "$f" | tr '/' '_').diff"
  diff -u "/opt/linux-perpetua-740/$f" "/opt/linux-perpetua-7310/$f" > "$out" || true
done
ls -l $D | tail -8