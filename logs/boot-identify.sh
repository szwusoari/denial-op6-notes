for b in 0 -1 -2; do
 echo "=== boot $b ==="
 journalctl -b "$b" -k --no-pager 2>/dev/null | grep -m1 'Linux version'
 n=$(journalctl -b "$b" -k --no-pager 2>/dev/null | grep -c 'dpu error')
 echo "dpu_error_count=$n"
 journalctl -b "$b" -k --no-pager 2>/dev/null | grep -m1 'dpu error' | cut -c1-200
done