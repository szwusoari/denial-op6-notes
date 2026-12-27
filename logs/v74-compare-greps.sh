echo '=== v7.4 wcd934x relevant ==='
grep -nE 'ch_num = 144|ch_num = 128|AIF1 CAP|INIT_LIST_HEAD\(&wcd->rx_chs|INIT_LIST_HEAD\(&wcd->tx_chs|PORT is busy|tx_port_value' /opt/linux-perpetua-740/sound/soc/codecs/wcd934x.c | head -30
echo '--- function locations ---'
grep -nE 'static int wcd934x_set_channel_map|slim_tx_mixer_put|slim_rx_mixer_put|wcd934x_slim_hw_params' /opt/linux-perpetua-740/sound/soc/codecs/wcd934x.c | head -20
echo '=== v7.4 sdm845.c get_channel_map snippet ==='
grep -nE 'get_channel_map|failed to get codec chan map|tx_ch\[0\] = 135|rx_ch\[0\] = 144' /opt/linux-perpetua-740/sound/soc/qcom/sdm845.c | head -20
echo '=== v7.4 DTS chosen/haptics/audio ==='
grep -nE 'bootargs|fdt-handoff|stock-compatible|&pmi8998_haptics|audio-routing|model = "OnePlus 6"|energy-full-design' /opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi /opt/linux-perpetua-740/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts | head -30
echo '=== v7.4 ath10k snoc early power / qmi ==='
grep -nE 'ath10k_hw_power_on|ath10k_qmi_init|msa-secure|qmi_init' /opt/linux-perpetua-740/drivers/net/wireless/ath/ath10k/snoc.c | tail -20
echo '=== v7.4 bq27xxx is_full ==='
grep -n 'bq27xxx_battery_is_full(di, flags)' /opt/linux-perpetua-740/drivers/power/supply/bq27xxx_battery.c | head
echo '=== v7.4 smbx INHIBIT ==='
grep -n 'INHIBIT_CHARGE_AWAKE' /opt/linux-perpetua-740/drivers/power/supply/qcom_smbx.c | head