for d in /opt/linux-perpetua-740 /opt/phonewave-pr /opt/phonewave-main /opt/linux-perpetua-7310 /opt/fork; do
  echo "=== $d ==="
  if [ -d "$d/.git" ]; then
    cd "$d" || continue
    git status --short | head -12
    echo "branch: $(git branch --show-current 2>/dev/null)"
    git branch -vv 2>/dev/null | sed -E 's#https://[^@ ]+@#https://***@#g' | head -8
    echo '-- unpushed (if upstream exists):'
    git log --oneline @{u}..HEAD 2>/dev/null | head -12 || echo 'no upstream'
  else
    echo 'not a git worktree'
    ls -d "$d" 2>/dev/null
  fi
done