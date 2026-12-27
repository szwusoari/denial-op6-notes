ps -eo pid,etimes,args | grep -E 'git.*fetch|git-remote-https|git-upload-pack' | grep -v grep | head -10
echo '--- repo lock/refs?'
ls -l /opt/fork/.git/*.lock /opt/fork/.git/refs/remotes/upstream 2>/dev/null | head -10
echo '--- du'
du -sh /opt/fork/.git/objects 2>/dev/null