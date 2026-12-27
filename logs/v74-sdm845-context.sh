echo '=== v7.4 sdm845.c 58-110 ==='; sed -n '58,110p' /opt/linux-perpetua-740/sound/soc/qcom/sdm845.c
echo '=== v7.4 wcd probe snippet ==='; grep -n 'int ret, irq;' /opt/linux-perpetua-740/sound/soc/codecs/wcd934x.c
sed -n '5840,5880p' /opt/linux-perpetua-740/sound/soc/codecs/wcd934x.c