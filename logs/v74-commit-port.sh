cd /opt/linux-perpetua-740
echo '=== status/stat ==='
git status --short
git diff --stat
git diff --check; echo "check_rc=$?"
echo '=== author info ==='
git log -1 --format='%an <%ae>'
echo '=== create branch and commit ==='
git switch -c enchilada-v74
git add -A
git -c user.name=szwusoari -c user.email=szwusoari@users.noreply.github.com commit -m 'enchilada: carry local 7.3.10 patches onto perpetua/v7.4' 2>&1 | tail -3
git log --oneline -1