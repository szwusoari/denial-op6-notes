set -e
if [ ! -d /opt/pristine-7310/arch/arm64/boot/dts ]; then
  mkdir -p /opt/pristine-7310
  curl -sSL --max-time 600 -o /tmp/p7310.tar.gz "https://codeload.github.com/denialwm/linux-perpetua/tar.gz/18f06e51ea76794046fc8ad9c080e6f0d93037ef"
  ls -l /tmp/p7310.tar.gz
  tar -xzf /tmp/p7310.tar.gz -C /opt/pristine-7310 --strip-components=1
  echo extracted-pristine-7310
else echo pristine-exists; fi
du -sh /opt/pristine-7310
diff -rq -x '.git' -x '*.o' -x '*.cmd' -x '*.ko' -x '*.mod' -x '*.mod.c' -x '.config*' -x '*.a' -x '*.dtb' -x '*.dtbo' -x 'vmlinux*' -x 'System.map' -x 'Module.symvers' -x 'modules.order' -x 'modules.builtin*' -x '*.d' -x '*.lds' -x '*.tmp' -x '*.bin' -x '*.sig' -x '*.pem' -x '*.zst' -x '.tmp*' -x '*.log' -x '*.bak' -x '*.orig' -x '*.rej' -x '*.patch' -x '*.diff' -x '*.pyc' -x '__pycache__' -x 'include/generated' -x 'include/config' -x 'arch/arm64/include/generated' -x 'scripts/basic' -x 'scripts/kconfig' -x 'scripts/mod' -x 'tools' -x 'usr' /opt/pristine-7310 /opt/linux-perpetua-7310 > /tmp/diff-7310.txt 2>/dev/null || true
wc -l /tmp/diff-7310.txt
sed -n '1,100p' /tmp/diff-7310.txt
cp /tmp/diff-7310.txt /mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/out/logs/diff-7310.txt
echo DONE