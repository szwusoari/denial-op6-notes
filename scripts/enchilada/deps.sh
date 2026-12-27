#!/bin/bash
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get install -y --no-install-recommends dwarves bpftool >/dev/null 2>&1 || apt-get install -y --no-install-recommends dwarves
pahole --version
cd /opt/linux-perpetua
grep -E '^CONFIG_DEBUG_INFO=|^# CONFIG_DEBUG_INFO|^CONFIG_DEBUG_INFO_BTF|^CONFIG_SCHED_CLASS_EXT|^CONFIG_BPF_JIT' ../build-enchilada/.config | head
echo '== sched ext deps =='
grep -n -B2 -A12 '^config SCHED_CLASS_EXT' kernel/Kconfig.preempt 2>/dev/null || grep -rn -A12 '^config SCHED_CLASS_EXT' --include=Kconfig* . 2>/dev/null | head -20
