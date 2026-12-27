s=/opt/linux-perpetua-740/drivers/net/wireless/ath/ath10k/snoc.c
echo '=== v7.4 snoc 1780-1905 ==='; sed -n '1780,1905p' $s
echo '=== v7.4 qmi msa secure ==='; sed -n '100,190p' /opt/linux-perpetua-740/drivers/net/wireless/ath/ath10k/qmi.c | head -100
echo '=== callers hw_power_on ==='; grep -n 'ath10k_hw_power_on' $s