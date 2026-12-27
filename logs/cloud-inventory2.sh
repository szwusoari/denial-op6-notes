for d in /opt/linux-perpetua-740 /opt/phonewave-pr /opt/fork; do
 echo "=== $d remotes ==="
 git -C "$d" remote -v | sed -E 's#(https?://)[^/@]+@#\1***@#g'
 echo "-- remote heads matching local branches:"
 git -C "$d" ls-remote --heads origin 2>/dev/null | grep -Ei 'enchilada|braun|cpufreq|lmh|rework|camera|v7\.4|devices/' | head -25
 echo "-- local branch status:"
 git -C "$d" for-each-ref --format='%(refname:short)|%(objectname:short)|%(upstream:short)|%(upstream:track)' refs/heads | head -20
 echo "-- stashes: $(git -C "$d" stash list 2>/dev/null | wc -l)"
done
echo '=== /opt dirs ==='
ls -ld /opt/* | awk '{print $6,$7,$8,$9}' | head -30
echo '=== phonewave-main ==='
ls /opt/phonewave-main 2>/dev/null | head -20