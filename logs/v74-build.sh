cd /opt/linux-perpetua-740
make O=/opt/build-enchilada740 ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j18 Image dtbs modules > /opt/build-enchilada740/build.log 2>&1
rc=$?
echo "EXIT=$rc" >> /opt/build-enchilada740/build.log
echo "BUILD_EXIT=$rc"
tail -5 /opt/build-enchilada740/build.log