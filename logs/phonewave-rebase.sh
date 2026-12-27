cd /opt/phonewave-pr
git branch -f backup/pre-sync-devices-enchilada devices/enchilada
git status --porcelain | head -5
echo '=== rebase onto upstream/main ==='
git rebase upstream/main 2>&1 | tail -30
echo "rebase_rc=$?"
git status --short --branch | head -20
git log --oneline -4