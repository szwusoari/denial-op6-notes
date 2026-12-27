#!/bin/bash
cd /opt/linux-perpetua
echo '== grep BUILTIN_DTB (whole tree, limited) =='
grep -rn 'BUILTIN_DTB' --include='Kconfig*' --include='Makefile*' --include='*.lds*' --include='*.S' . 2>/dev/null | head -20
echo '== dts Makefile dtb-y condition =='
grep -n 'CONFIG_BUILTIN_DTB\|builtin' arch/arm64/boot/dts/qcom/Makefile | head
echo '== arch/arm64/boot/Makefile =='
sed -n '1,80p' arch/arm64/boot/Makefile
echo '== fdt-handoff.c head =='
sed -n '1,40p' arch/arm64/kernel/fdt-handoff.c
