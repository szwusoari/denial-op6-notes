echo '=== warning markers this boot ==='
journalctl -b -k --no-pager | grep -n -iE 'WARNING:|Call trace|RIP:|BUG:|Oops|invalid opcode|refcount|soft lockup|hog' | head -25 | cut -c1-260
echo '=== first WARNING context ==='
line=$(journalctl -b -k --no-pager | grep -n -m1 'WARNING:' | cut -d: -f1)
if [ -n "$line" ]; then st=$((line-6)); en=$((line+35)); journalctl -b -k --no-pager | sed -n "${st},${en}p" | cut -c1-260; fi
echo '=== warning priority categories ==='
journalctl -b -k --no-pager -p warning | grep -vE '^[A-Z][a-z]{2} [0-9]+ ' | head -3
journalctl -b -k --no-pager -p warning | grep -E 'WARNING|Call trace|RIP|BUG' | wc -l