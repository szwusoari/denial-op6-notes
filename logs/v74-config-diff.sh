echo '=== config diff old vs new ==='
diff -u /opt/build-enchilada7310/.config /opt/build-enchilada740/.config | grep -E '^[+-]CONFIG|^[+-]# CONFIG' | head -30
echo '=== count changes ==='
diff -u /opt/build-enchilada7310/.config /opt/build-enchilada740/.config | grep -cE '^[+-]CONFIG|^[+-]# CONFIG'
echo '=== build progress ==='
tail -2 /opt/build-enchilada740/build.log | cut -c1-160