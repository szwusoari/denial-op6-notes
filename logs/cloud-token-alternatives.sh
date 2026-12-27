echo '--- env names ---'; env | cut -d= -f1 | grep -Ei '^(GH|GITHUB|HUB)_' || echo none
echo '--- gh cli ---'; command -v gh || echo no-gh; ls -l ~/.config/gh/hosts.yml 2>/dev/null || echo no-gh-hosts
echo '--- gh auth (only login/state) ---'; if command -v gh >/dev/null; then gh auth status 2>&1 | sed -E 's/(token: ).*/\1***/' | head -10; fi
echo '--- credential helpers ---'; git config --global --get credential.helper || echo none