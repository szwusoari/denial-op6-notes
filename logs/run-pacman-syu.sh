pacman -Syu --noconfirm > /tmp/pacman-syu-rerun.log 2>&1
rc=$?
echo "EXIT=$rc" >> /tmp/pacman-syu-rerun.log
tail -40 /tmp/pacman-syu-rerun.log
exit $rc