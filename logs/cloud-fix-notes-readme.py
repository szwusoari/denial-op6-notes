from pathlib import Path
p=Path('/opt/denial-op6-notes/README.md')
t=p.read_text()
old='- Boot images and module archive: https://github.com/szwusoari/denial-op6-notes/releases/tag/boot-images-20261227'
new='- Boot images and module archive: https://github.com/szwusoari/linux-perpetua/releases/tag/enchilada-v74-20261227'
assert t.count(old)==1
t=t.replace(old,new)
old2='- The v7.4 image, the phone rootfs needs'
t=t.replace('The release asset `mod740.tgz` unpacks with `tar -xzf mod740.tgz -C /lib` and needs `depmod -a 7.4.0+` afterwards.','The release assets `mod740.tgz` (7.4.0+) and `mod7310.tgz` (7.3.10) unpack with `tar -xzf <file> -C /lib` and need `depmod -a <version>` afterwards.')
p.write_text(t)
print('README link updated')