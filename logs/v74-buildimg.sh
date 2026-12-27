set -e
W=$(ls -d /mnt/c/Users/szwusoari/Downloads/*/deepseek-harness/default-workspace | head -1)
export KDIR=/opt/build-enchilada740
export OUTIMG=/opt/work/boot_b-740.img
bash "$W/enchilada/scripts/buildimg.sh" > /opt/build-enchilada740/buildimg.log 2>&1
tail -25 /opt/build-enchilada740/buildimg.log
ls -l /opt/work/boot_b-740.img
sha256sum /opt/work/boot_b-740.img
cp -f /opt/work/boot_b-740.img "$W/out/artifacts/boot_b-perpetua-740.img"
sha256sum "$W/out/artifacts/boot_b-perpetua-740.img"