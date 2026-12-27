for f in /tmp/ghcheck/*-pr.json /tmp/ghcheck/*issue_comments.json; do echo "=== $f"; head -c 500 "$f"; echo; done
echo '--- headers check'
curl -sSI --max-time 20 -H 'User-Agent: dsh-check' https://api.github.com/repos/denialwm/linux-perpetua | head -20
echo '--- direct http status'
curl -sS -o /dev/null -w '%{http_code}\n' --max-time 20 https://api.github.com/rate_limit
curl -sS --max-time 20 https://api.github.com/rate_limit | head -c 400