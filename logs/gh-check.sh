for d in /opt/fork /opt/sdm845-71 /opt/phonewave-pr /opt/OrangeXarot-op6 /tmp/gitp /tmp/amtest /tmp/denial-main; do
 echo "=== $d"
 git -C "$d" remote -v 2>/dev/null | head -4
 git -C "$d" branch --show-current 2>/dev/null
 git -C "$d" log -1 --format='%h %ad %s' --date=short 2>/dev/null
done