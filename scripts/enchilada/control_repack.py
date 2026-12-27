#!/usr/bin/env python3
"""Control boot.img: stock pmOS kernel blob (gzip Image + appended DTB) + OUR initramfs
+ OUR cmdline. If this boots but ours does not, the packing format is fine and the
fault is in our kernel."""
import struct, hashlib

TEMPLATE = '/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/enchilada/boot_b.img'
RAMDISK  = '/opt/work/initramfs.cpio.gz'
OUT      = '/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace/out/control-kernelstock.img'
CMDLINE  = b'console=tty0 rdinit=/init panic=5 clk_ignore_unused pd_ignore_unused'

data = open(TEMPLATE, 'rb').read()
magic, ksize, kaddr, rsize, raddr, ssize, saddr, tags, page = struct.unpack_from('<8sIIIIIIII', data, 0)
assert magic == b'ANDROID!' and page == 4096, (magic, page)
hdrver, osver = struct.unpack_from('<II', data, 40)
koff = page
roff = page + ((ksize + page - 1) // page) * page
kernel = data[koff:koff + ksize]
print(f'template: v{hdrver} kernel={ksize} ramdisk={rsize} roff={roff} '
      f'kaddr={kaddr:#x} raddr={raddr:#x} tags={tags:#x} osver={osver:#x}')
print(f'stock kernel magic={kernel[:2].hex()}')

ramdisk = open(RAMDISK, 'rb').read()
print(f'our ramdisk={len(ramdisk)} magic={ramdisk[:4].hex()}')

cmdb = CMDLINE + b'\0' * (512 - len(CMDLINE))
name = b'perpetua' + b'\0' * 8
digest = hashlib.sha1(kernel + ramdisk + b'\0' * ssize).digest()
digest += b'\0' * (32 - len(digest))

hdr  = struct.pack('<8sIIIIIIII', b'ANDROID!', len(kernel), kaddr, len(ramdisk), raddr,
                   ssize, saddr, tags, page)          # 0..40
hdr += struct.pack('<II', hdrver, osver)              # 40..48
hdr += name                                           # 48..64
hdr += cmdb                                           # 64..576
hdr += digest                                         # 576..608
hdr += b'\0' * 1024                                   # 608..1632 extra
assert len(hdr) == 1632, len(hdr)

body = hdr.ljust(page, b'\0') + kernel + ramdisk
body += b'\0' * ((-len(body)) % page)
open(OUT, 'wb').write(body)
print(f'wrote {OUT}: {len(body)} bytes')
