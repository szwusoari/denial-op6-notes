echo '--- remote branch sha (ls-remote)'
timeout 30 git ls-remote https://github.com/szwusoari/phonewave.git refs/heads/devices/enchilada
echo '--- local tracking refs'
git -C /opt/phonewave-pr for-each-ref --format='%(refname) %(objectname:short)' refs/remotes/origin | grep -E 'enchilada|main' | head -10
echo '--- local branch tip'
git -C /opt/phonewave-pr rev-parse devices/enchilada