from pathlib import Path
R=Path('/opt/linux-perpetua-740')
def rep(path, old, new, count=1):
    p=R/path; t=p.read_text()
    n=t.count(old)
    if n!=count: raise SystemExit(f'{path}: expected {count} got {n}: {old[:80]!r}')
    p.write_text(t.replace(old,new)); print('patched',path,count)

# ---------------- wcd934x.c ----------------
rep('sound/soc/codecs/wcd934x.c',
 '\t{.port = p + WCD934X_RX_START, .shift = p,}',
 '\t{.ch_num = 144 + (p), .port = p + WCD934X_RX_START, .shift = p,}')
rep('sound/soc/codecs/wcd934x.c',
 '\t{.port = p, .shift = p,}',
 '\t{.ch_num = 128 + (p), .port = p, .shift = p,}')
rep('sound/soc/codecs/wcd934x.c',
 '\t\tif (list_empty(&wcd->rx_chs[port_id].list)) {\n\t\t\tlist_add_tail(&wcd->rx_chs[port_id].list,\n\t\t\t\t      &wcd->dai[aif_id].slim_ch_list);\n\t\t} else {\n\t\t\tdev_err(wcd->dev ,"SLIM_RX%d PORT is busy\\n", port_id);\n\t\t\treturn 0;\n\t\t}',
 '\t\tif (list_empty(&wcd->rx_chs[port_id].list)) {\n\t\t\tlist_add_tail(&wcd->rx_chs[port_id].list,\n\t\t\t\t      &wcd->dai[aif_id].slim_ch_list);\n\t\t} else {\n\t\t\tbool ok = false;\n\n\t\t\tlist_for_each_entry(ch, &wcd->dai[aif_id].slim_ch_list, list) {\n\t\t\t\tif (ch->port == port_id + WCD934X_RX_START) {\n\t\t\t\t\tok = true;\n\t\t\t\t\tbreak;\n\t\t\t\t}\n\t\t\t}\n\t\t\tif (!ok) {\n\t\t\t\tdev_err(wcd->dev, "SLIM_RX%d PORT is busy\\n", port_id);\n\t\t\t\treturn 0;\n\t\t\t}\n\t\t}')
rep('sound/soc/codecs/wcd934x.c',
 '\t{"SRC0", NULL, "IIR0"},\n\t{"SRC1", NULL, "IIR1"},\n};',
 '\t{"SRC0", NULL, "IIR0"},\n\t{"SRC1", NULL, "IIR1"},\n\n\t/*\n\t * The codec master clock and analog bias are only wired to the\n\t * playback path through RX_BIAS.  A capture-only stream (no active\n\t * playback) would leave the ADCs/decimators unclocked and deliver\n\t * all-zero data.  Keep them supplied while any capture AIF is active.\n\t */\n\t{"AIF1 CAP", NULL, "MCLK"},\n\t{"AIF2 CAP", NULL, "MCLK"},\n\t{"AIF3 CAP", NULL, "MCLK"},\n\t{"AIF1 CAP", NULL, "RX_BIAS"},\n\t{"AIF2 CAP", NULL, "RX_BIAS"},\n\t{"AIF3 CAP", NULL, "RX_BIAS"},\n};')
rep('sound/soc/codecs/wcd934x.c',
 '\tint ret, irq;\n\n\twcd = devm_kzalloc_obj(dev, *wcd);',
 '\tint ret, irq, i;\n\n\twcd = devm_kzalloc_obj(dev, *wcd);')
rep('sound/soc/codecs/wcd934x.c',
 '\tmemcpy(wcd->rx_chs, wcd934x_rx_chs, sizeof(wcd934x_rx_chs));\n\tmemcpy(wcd->tx_chs, wcd934x_tx_chs, sizeof(wcd934x_tx_chs));\n\n\tirq = regmap_irq_get_virq(data->irq_data, WCD934X_IRQ_SLIMBUS);',
 '\tmemcpy(wcd->rx_chs, wcd934x_rx_chs, sizeof(wcd934x_rx_chs));\n\tmemcpy(wcd->tx_chs, wcd934x_tx_chs, sizeof(wcd934x_tx_chs));\n\tfor (i = 0; i < WCD934X_RX_MAX; i++)\n\t\tINIT_LIST_HEAD(&wcd->rx_chs[i].list);\n\tfor (i = 0; i < WCD934X_TX_MAX; i++)\n\t\tINIT_LIST_HEAD(&wcd->tx_chs[i].list);\n\n\tirq = regmap_irq_get_virq(data->irq_data, WCD934X_IRQ_SLIMBUS);')

# ---------------- sdm845.c ----------------
rep('sound/soc/qcom/sdm845.c',
 '\tu32 rx_ch_cnt = 0, tx_ch_cnt = 0;\n\tint ret = 0, i;\n\n\tfor_each_rtd_codec_dais(rtd, i, codec_dai) {',
 '\tu32 rx_ch_cnt = 0, tx_ch_cnt = 0;\n\tint ret = 0, i;\n\n\tif (substream->stream == SNDRV_PCM_STREAM_CAPTURE) {\n\t\tfor_each_rtd_codec_dais(rtd, i, codec_dai) {\n\t\t\tret = snd_soc_dai_get_channel_map(codec_dai,\n\t\t\t\t\t&tx_ch_cnt, tx_ch, &rx_ch_cnt, rx_ch);\n\t\t\tif (ret != 0 && ret != -ENOTSUPP) {\n\t\t\t\tpr_err("failed to get codec chan map, err:%d\\n", ret);\n\t\t\t\treturn ret;\n\t\t\t}\n\t\t\tif (ret == -ENOTSUPP)\n\t\t\t\tcontinue;\n\n\t\t\tif (tx_ch_cnt) {\n\t\t\t\tret = snd_soc_dai_set_channel_map(cpu_dai,\n\t\t\t\t\t\ttx_ch_cnt, tx_ch, 0, NULL);\n\t\t\t\tif (ret != 0 && ret != -ENOTSUPP) {\n\t\t\t\t\tdev_err(rtd->dev, "failed to set cpu chan map, err:%d\\n", ret);\n\t\t\t\t\treturn ret;\n\t\t\t\t}\n\t\t\t}\n\t\t}\n\n\t\t/* ACP probes the capture PCM before any UCM device enables a\n\t\t * SLIM TX mixer; the codec map is empty then.  Fall back to\n\t\t * TX7 (main microphone, SLIM channel 135) so the open works. */\n\t\tif (!tx_ch_cnt) {\n\t\t\ttx_ch[0] = 135;\n\t\t\tret = snd_soc_dai_set_channel_map(cpu_dai, 1, tx_ch, 0, NULL);\n\t\t\tif (ret != 0 && ret != -ENOTSUPP) {\n\t\t\t\tdev_err(rtd->dev, "failed to set cpu chan map, err:%d\\n", ret);\n\t\t\t\treturn ret;\n\t\t\t}\n\t\t}\n\t\treturn 0;\n\t}\n\n\tfor_each_rtd_codec_dais(rtd, i, codec_dai) {')
rep('sound/soc/qcom/sdm845.c',
 '\t\tif (substream->stream == SNDRV_PCM_STREAM_PLAYBACK)\n\t\t\tret = snd_soc_dai_set_channel_map(cpu_dai, 0, NULL,\n\t\t\t\t\t\t\t  rx_ch_cnt, rx_ch);\n\t\telse\n\t\t\tret = snd_soc_dai_set_channel_map(cpu_dai, tx_ch_cnt,\n\t\t\t\t\t\t\t  tx_ch, 0, NULL);',
 '\t\tret = snd_soc_dai_set_channel_map(cpu_dai, 0, NULL,\n\t\t\t\t\t\t  rx_ch_cnt, rx_ch);')
rep('sound/soc/qcom/sdm845.c',
 '\t\tif (ret != 0 && ret != -ENOTSUPP) {\n\t\t\tdev_err(rtd->dev, "failed to set cpu chan map, err:%d\\n", ret);\n\t\t\treturn ret;\n\t\t}\n\t}\n\n\treturn 0;\n}\n\nstatic int sdm845_tdm_snd_hw_params',
 '\t\tif (ret != 0 && ret != -ENOTSUPP) {\n\t\t\tdev_err(rtd->dev, "failed to set cpu chan map, err:%d\\n", ret);\n\t\t\treturn ret;\n\t\t}\n\t}\n\n\t/* Keep the SLIM RX path usable even when the codec channel map is\n\t * empty (e.g. MCLK-only routes at boot). */\n\tif (!rx_ch_cnt) {\n\t\trx_ch[0] = 144;\n\t\trx_ch[1] = 145;\n\t\trx_ch_cnt = 2;\n\t\tret = snd_soc_dai_set_channel_map(cpu_dai, 0, NULL,\n\t\t\t\t\t\t  rx_ch_cnt, rx_ch);\n\t\tif (ret != 0 && ret != -ENOTSUPP) {\n\t\t\tdev_err(rtd->dev, "failed to set fallback cpu chan map, err:%d\\n", ret);\n\t\t\treturn ret;\n\t\t}\n\t}\n\n\treturn 0;\n}\n\nstatic int sdm845_tdm_snd_hw_params')

# ---------------- ath10k snoc.c ----------------
rep('drivers/net/wireless/ath/ath10k/snoc.c',
 '\tret = ath10k_fw_init(ar);\n\tif (ret) {\n\t\tath10k_err(ar, "failed to initialize firmware: %d\\n", ret);\n\t\tgoto err_free_irq;\n\t}\n\n\tret = ath10k_qmi_init(ar, msa_size);',
 '\tret = ath10k_fw_init(ar);\n\tif (ret) {\n\t\tath10k_err(ar, "failed to initialize firmware: %d\\n", ret);\n\t\tgoto err_free_irq;\n\t}\n\n\t/* WCN3990 must be powered before WLFW can answer; the in-tree path\n\t * only powers it after the ROM reported FW_READY. */\n\tret = ath10k_hw_power_on(ar);\n\tif (ret)\n\t\tath10k_warn(ar, "early power on failed: %d\\n", ret);\n\telse\n\t\tath10k_info(ar, "early power on ok\\n");\n\n\tret = ath10k_qmi_init(ar, msa_size);')

# ---------------- bq27xxx ----------------
rep('drivers/power/supply/bq27xxx_battery.c',
 '\tif (val_status) {\n\t\tif (bq27xxx_battery_is_full(di, flags))\n\t\t\tval_status->intval = POWER_SUPPLY_STATUS_FULL;',
 '\tif (val_status) {\n\t\t/*\n\t\t * The gauge on the OnePlus 6 reports FULL as soon as the\n\t\t * charger terminates the charge cycle, while the phone is\n\t\t * still on external power.  Userspace then renders the\n\t\t * battery as discharging, so report CHARGING for as long as\n\t\t * a supply is present and only fall back to FULL when the\n\t\t * gauge says so and no external power is connected.\n\t\t */\n\t\tif (bq27xxx_battery_is_full(di, flags) &&\n\t\t    power_supply_is_system_supplied())\n\t\t\tval_status->intval = POWER_SUPPLY_STATUS_CHARGING;\n\t\telse if (bq27xxx_battery_is_full(di, flags))\n\t\t\tval_status->intval = POWER_SUPPLY_STATUS_FULL;')

# ---------------- qcom_smbx.c ----------------
rep('drivers/power/supply/qcom_smbx.c',
 '\tcase POWER_SUPPLY_CHARGE_BEHAVIOUR_INHIBIT_CHARGE:\n\t\tenable = 0;',
 '\tcase POWER_SUPPLY_CHARGE_BEHAVIOUR_INHIBIT_CHARGE:\n\tcase POWER_SUPPLY_CHARGE_BEHAVIOUR_INHIBIT_CHARGE_AWAKE:\n\t\tenable = 0;')
rep('drivers/power/supply/qcom_smbx.c',
 '\t.charge_behaviours = BIT(POWER_SUPPLY_CHARGE_BEHAVIOUR_AUTO) |\n\t\t\t    BIT(POWER_SUPPLY_CHARGE_BEHAVIOUR_INHIBIT_CHARGE),',
 '\t.charge_behaviours = BIT(POWER_SUPPLY_CHARGE_BEHAVIOUR_AUTO) |\n\t\t\t    BIT(POWER_SUPPLY_CHARGE_BEHAVIOUR_INHIBIT_CHARGE) |\n\t\t\t    BIT(POWER_SUPPLY_CHARGE_BEHAVIOUR_INHIBIT_CHARGE_AWAKE),')

print('code patches done')