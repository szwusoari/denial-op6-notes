set -e
echo '=== kernel fetch ==='
git -C /opt/fork fetch upstream --prune 2>&1 | tail -5
echo '=== phonewave fetch ==='
git -C /opt/phonewave-pr fetch upstream --prune 2>&1 | tail -5
echo '=== kernel branches after fetch ==='
git -C /opt/fork branch -r | grep -E 'perpetua/v7\.[34]' | head -10
for b in upstream/perpetua/v7.3 upstream/perpetua/v7.4; do git -C /opt/fork log -1 --format='%h %ad %s' --date=iso "$b" 2>/dev/null; done
echo '=== local branch statuses ==='
git -C /opt/fork branch -vv | head -12
git -C /opt/phonewave-pr branch -vv | head -10
echo '=== phonewave upstream main ==='
git -C /opt/phonewave-pr log -1 --format='%h %ad %s' --date=iso upstream/main
git -C /opt/phonewave-pr rev-list --left-right --count upstream/main...devices/enchilada