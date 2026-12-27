echo '=== pacnew/pacsave ==='
find /usr/share/alsa /etc /usr/bin /usr/lib -maxdepth 6 \( -name '*.pacnew' -o -name '*.pacsave' \) 2>/dev/null | head -15
echo '=== alsa-ucm package paths ==='
pacman -Ql alsa-ucm-phonewave 2>/dev/null | grep -iE 'sdm845|oneplus|enchilada|HiFi' | head -25
echo '=== alsa-ucm Qkk ==='
pacman -Qkk alsa-ucm-phonewave 2>&1 | tail -6
echo '=== braun Qkk ==='
pacman -Qkk braun 2>&1 | tail -6
echo '=== journal around hook error ==='
journalctl -b --since '2026-12-27 13:36:45' --until '2026-12-27 13:37:30' --no-pager -o short-iso 2>/dev/null | grep -iE 'pmi|error|fail|warn' | tail -15 | cut -c1-260
echo '=== UCM files ==='
ls -l /usr/share/alsa/ucm2/conf.d/sdm845/ 2>/dev/null | head -10; find /usr/share/alsa/ucm2 -iname '*enchilada*' -o -iname '*oneplus*' 2>/dev/null | head -10
echo '=== local md5 of workspace ucm ==='