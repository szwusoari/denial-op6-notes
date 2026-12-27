echo '=== /opt/fork ==='
git -C /opt/fork status --short --branch | head -20
git -C /opt/fork branch -vv | head -20
git -C /opt/fork remote -v | head -4
echo '=== /opt/phonewave-pr ==='
git -C /opt/phonewave-pr status --short --branch | head -20
git -C /opt/phonewave-pr branch -vv | head -20
git -C /opt/phonewave-pr remote -v | head -4
echo '=== dirs ==='
ls -ld /opt/linux-perpetua-7310 /opt/linux-perpetua /opt/build-enchilada7310 /opt/build-rework 2>/dev/null
echo '=== other repos with szwusoari remotes ==='
for d in /opt/fork /opt/phonewave-pr; do echo $d; git -C $d config --get remote.upstream.url; done