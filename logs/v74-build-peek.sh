cat /opt/build-enchilada740/include/config/kernel.release 2>/dev/null || echo no-release-yet
echo '--- build log tail'
tail -4 /opt/build-enchilada740/build.log 2>/dev/null | cut -c1-200
echo '--- errors so far'
grep -iE 'error:|Error [0-9]' /opt/build-enchilada740/build.log 2>/dev/null | tail -5