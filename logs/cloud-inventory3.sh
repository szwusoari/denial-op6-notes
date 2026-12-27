cd /opt/fork
echo '=== rework log ==='; git log --oneline --max-count=8 rework; echo '--- stat vs parent'; git show --stat --oneline rework | head -15
echo '=== rework ahead of upstream? ==='; git log --oneline upstream/perpetua/v7.3..rework 2>/dev/null | head -5
echo '=== linux-perpetua-740 branch ==='; cd /opt/linux-perpetua-740; git log -1 --format='%H%n%s%n%an <%ae>' enchilada-v74; git show --stat --oneline enchilada-v74 | head -15
echo '=== workspace project file listing (small dirs) ==='; cd /mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace; find out/logs out/ucm out/probes tools/op6 enchilada/scripts enchilada/initramfs -maxdepth 2 -type f -printf '%s %p\n' 2>/dev/null | sort -rn | head -25