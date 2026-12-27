#!/bin/bash
cd /opt/linux-perpetua
echo '== BUILTIN_DTB references =='
grep -rn 'BUILTIN_DTB' arch/arm64/Makefile scripts/Makefile.lib arch/arm64/boot/Makefile 2>/dev/null | head -20
echo '== dtb in Image build rules =='
grep -rn 'BUILTIN_DTB\|dtb' arch/arm64/Makefile | head -20
echo '== devices/check boot adapter =='
grep -n 'boot' devices/check | head -30
echo '== handoff test usage =='
sed -n '1,25p' devices/handoff/test.c
echo '== skills dir =='
ls -la .claude/skills/add-device/ 2>/dev/null
