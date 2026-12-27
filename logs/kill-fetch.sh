ps -eo pid,etime,args | grep -E 'git.*fetch|git-remote-https|git index-pack' | grep -v grep | awk '{print $1}' | xargs -r kill 2>/dev/null || true
sleep 1
ps -eo pid,etime,args | grep -E 'git.*fetch|git-remote-https|git index-pack' | grep -v grep | head -5
echo killed-or-none