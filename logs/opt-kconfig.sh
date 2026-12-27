cd /opt/build-enchilada740
echo '=== kernel config debug/perf flags ==='
grep -E 'CONFIG_(LAVENDER|TRACE_IRQFLAGS|FTRACE|FUNCTION_TRACER|KPROBES|DEBUG_INFO|DEBUG_KERNEL|KASAN|KCSAN|LOCKDEP|PROVE_LOCKING|SCHED_DEBUG|LATENCYTOP|PREEMPT|HZ=|SLUB_DEBUG|PAGE_POISONING|INIT_ON_ALLOC|INIT_ON_FREE|LEDS_TRIGGERS|PSTORE|CPU_FREQ_GOV)' .config | head -40
echo '=== symbols lavender ==='
grep -rl 'lavender' /opt/linux-perpetua-740/drivers /opt/linux-perpetua-740/kernel /opt/linux-perpetua-740/arch/arm64 2>/dev/null | head -5