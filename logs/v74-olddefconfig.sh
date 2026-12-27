set -e
mkdir -p /opt/build-enchilada740
cp /opt/build-enchilada7310/.config /opt/build-enchilada740/.config
cd /opt/linux-perpetua-740
make O=/opt/build-enchilada740 ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig > /opt/build-enchilada740/olddefconfig.log 2>&1
tail -5 /opt/build-enchilada740/olddefconfig.log
echo '=== key config ==='
grep -E '^CONFIG_(BUILTIN_DTB_NAME|LOCALVERSION|ATH10K_SNOC|PSTORE_RAM|QCOM_LMH|INPUT_QCOM_PMI8998_HAPTICS|SND_SOC_WCD934X|SND_SOC_SDM845|MODULES)=' /opt/build-enchilada740/.config