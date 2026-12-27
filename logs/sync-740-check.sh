echo '=== v7.4 repo ==='
git -C /opt/linux-perpetua-740 status --short --branch | head -5
git -C /opt/linux-perpetua-740 log -1 --format='%H %ad %s' --date=iso
echo '--- new default / structure ---'
ls /opt/linux-perpetua-740 | head -20
ls /opt/linux-perpetua-740/devices 2>/dev/null | head -10
echo '--- commits of interest in v7.4 ---'
git -C /opt/linux-perpetua-740 log --oneline -n 40 | grep -iE 'ath10k|msa|cpuidle|enchilada|haptic|wcd934x|venus|fpc' | head -20
echo '=== phonewave fetch upstream main ==='
git -C /opt/phonewave-pr fetch upstream main 2>&1 | tail -3
git -C /opt/phonewave-pr log -1 --format='%h %ad %s' --date=iso upstream/main
git -C /opt/phonewave-pr rev-list --left-right --count upstream/main...devices/enchilada
git -C /opt/phonewave-pr log --oneline upstream/main -n 5