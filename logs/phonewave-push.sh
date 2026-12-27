cd /opt/phonewave-pr
git diff --stat upstream/main...devices/enchilada | tail -8
git diff backup/pre-sync-devices-enchilada..devices/enchilada --stat | tail -5
echo '=== push ==='
git push --force-with-lease origin devices/enchilada 2>&1 | tail -8
echo "push_rc=$?"
git -C /opt/phonewave-pr status --short --branch | head -3