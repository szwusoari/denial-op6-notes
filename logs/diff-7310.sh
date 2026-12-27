set -e
echo '=== refs ==='
git -C /opt/fork rev-parse upstream/perpetua/v7.3 upstream/perpetua/v7.4 2>/dev/null
if [ ! -d /opt/pristine-7310/arch/arm64/boot/dts ]; then
  mkdir -p /opt/pristine-7310
  git -C /opt/fork archive upstream/perpetua/v7.3 | tar -x -C /opt/pristine-7310
  echo extracted-pristine-7310
else echo pristine-exists; fi
du -sh /opt/pristine-7310
echo '=== diff summary (source-ish) ==='
diff -rq -x '.git' -x '*.o' -x '*.cmd' -x '*.ko' -x '*.mod' -x '*.mod.c' -x '.config*' -x '*.a' -x '*.dtb' -x '*.dtbo' -x 'vmlinux*' -x 'System.map' -x 'Module.symvers' -x 'modules.order' -x 'modules.builtin*' -x '*.d' -x '*.lds' -x '*.tmp' -x '*.bin' -x '*.sig' -x '*.pem' -x '*.zst' -x '.tmp*' -x '*.log' -x '*.bak' -x '*.orig' -x '*.rej' -x '*.patch' -x '*.diff' -x '*.pyc' -x '__pycache__' -x 'include/generated' -x 'include/config' -x 'arch/arm64/include/generated' -x 'scripts/basic' -x 'scripts/kconfig' -x 'scripts/mod' -x 'tools' -x 'usr' /opt/pristine-7310 /opt/linux-perpetua-7310 > /tmp/diff-7310.txt 2>/dev/null || true
wc -l /tmp/diff-7310.txt
sed -n '1,80p' /tmp/diff-7310.txt
cp /tmp/diff-7310.txt /mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/out/logs/diff-7310.txt