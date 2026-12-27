set -e
echo '=== build summary ==='
tail -3 /opt/build-enchilada740/build.log
ls -l /opt/build-enchilada740/arch/arm64/boot/Image /opt/build-enchilada740/arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dtb
echo -n 'warning_count='; grep -c 'warning:' /opt/build-enchilada740/build.log || true
grep 'warning:' /opt/build-enchilada740/build.log | head -5 | cut -c1-200
echo '=== modules_install ==='
rm -rf /opt/mod740
make -C /opt/linux-perpetua-740 O=/opt/build-enchilada740 ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- INSTALL_MOD_PATH=/opt/mod740 modules_install > /opt/mod740-install.log 2>&1
tail -3 /opt/mod740-install.log
ls /opt/mod740/lib/modules/
du -sh /opt/mod740/lib/modules/7.4.0+
echo '=== tar modules ==='
cd /opt/mod740/lib
tar -czf /opt/work/mod740.tgz modules/7.4.0+
ls -lh /opt/work/mod740.tgz