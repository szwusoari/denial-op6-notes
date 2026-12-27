import sys, struct, zlib, hashlib

img = open(sys.argv[1], 'rb').read()
image = open(sys.argv[2], 'rb').read()
dtb = open(sys.argv[3], 'rb').read()
(magic, ksize, kaddr, rsize, raddr, ssize, saddr, tags, page, ver, osv) = struct.unpack_from('<8sIIIIIIIIII', img, 0)
print(f'magic={magic} page={page} ver={ver} kernel={ksize} ramdisk={rsize} second={ssize}')
print(f'cmdline={img[64:576].split(b"\0")[0].decode()}')
koff = page
blob = img[koff:koff + ksize]
d = zlib.decompressobj(16 + zlib.MAX_WBITS)
out = d.decompress(blob)
rest = d.unused_data
print(f'decompressed {len(out)} (expect {len(image)}), trailing {len(rest)} (expect {len(dtb)})')
print('kernel matches:', hashlib.sha256(out).hexdigest() == hashlib.sha256(image).hexdigest())
print('dtb tail matches:', rest == dtb)
print('dtb has fdt-handoff:', b'fdt-handoff' in rest, '| oneplus,enchilada:', b'oneplus,enchilada' in rest)
roff = page + (ksize + page - 1) // page * page
rd = img[roff:roff + rsize]
print('ramdisk at', roff, 'magic', rd[:4].hex())
