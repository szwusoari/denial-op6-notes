import sys, struct
img = open(sys.argv[1], 'rb').read()
page = struct.unpack_from('<I', img, 36)[0]
ksize = struct.unpack_from('<I', img, 8)[0]
rsize = struct.unpack_from('<I', img, 16)[0]
ssize = struct.unpack_from('<I', img, 24)[0]
print('page', page, 'kernel', ksize, 'ramdisk', rsize, 'second', ssize)
koff = page
roff_naive = koff + ksize
ROUND = lambda n, a: (n + a - 1) // a * a
for cand, label in ((roff_naive, 'kernel end'),
                    (koff + ROUND(ksize, page), 'kernel end rounded to page'),
                    (ROUND(koff + ksize, page), 'abs rounded to page')):
    print(label, cand, img[cand:cand + 4].hex())
print('zstd magic candidates:')
pos = 0
while True:
    i = img.find(b'\x28\xb5\x2f\xfd', pos)
    if i < 0:
        break
    print('  zstd at', i)
    pos = i + 1
print('gzip at 4096:', img[4096:4100].hex())
