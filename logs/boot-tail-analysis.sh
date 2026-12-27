echo '=== boot -2 (long 7.3.10) last 12 ==='
journalctl -b -2 -n 12 --no-pager -o short-iso | cut -c1-300
echo '=== boot -2 last kernel lines ==='
journalctl -b -2 -k -n 4 --no-pager -o short-iso | cut -c1-250
echo '=== boot -1 first dpu error context ==='
journalctl -b -1 --no-pager -o short-iso | grep -n -m1 'dpu error'
journalctl -b -1 --no-pager -o short-iso | grep -B6 -m1 'dpu error' | cut -c1-300
echo '=== boot -1 last 8 kernel lines ==='
journalctl -b -1 -k -n 8 --no-pager -o short-iso | cut -c1-260
echo '=== boot -1 keywords ==='
journalctl -b -1 -k --no-pager | grep -iE 'panic|soft lockup|watchdog|unprepared|Skipping unprepare|commit done|frame done' | head -5 | cut -c1-260
echo '=== boot -1 userspace odd lines near DPU ==='
journalctl -b -1 --no-pager -o short-iso | grep -iE 'unprepare|dpms|suspend|panel' | head -10 | cut -c1-250