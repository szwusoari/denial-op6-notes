ps -eo pid,etimes,args | grep -E 'git.*push|git-remote-https|git-receive-pack|credential' | grep -v grep | head -10
echo '--- git config cred ---'
git -C /opt/phonewave-pr config --get-all credential.helper
git -C /opt/phonewave-pr config --get core.askPass
echo '--- remote ---'
git -C /opt/phonewave-pr remote get-url origin | sed -E 's#(https://[^/@]+:)[^@]+@#\1***@#'