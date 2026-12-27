#!/usr/bin/env python3
import struct, sys

for path in sys.argv[1:]:
    data = open(path, 'rb').read()
    page = struct.unpack_from('<I', data, 36)[0]
    ksize = struct.unpack_from('<I', data, 8)[0]
    blob = data[page:page + ksize]
    print(f'== {path} kernel blob {len(blob)} bytes, first bytes {blob[:8]}')
    # magic scan
    for name, magic in (('gzip', b'\x1f\x8b'), ('lz4', b'\x02\x21\x4c\x18'), ('zstd', b'\x28\xb5\x2f\xfd'), ('FDT', b'\xd0\x0d\xfe\xed')):
        pos = 0
        hits = []
        while True:
            i = blob.find(magic, pos)
            if i < 0:
                break
            hits.append(i)
            pos = i + 1
        print(f'{name}: {len(hits)} hits at {hits[:6]}{"..." if len(hits) > 6 else ""}')
    # trailing byte pattern
    print('tail bytes', blob[-16:].hex())
    print('zeros at end:', len(blob) - len(blob.rstrip(b'\x00')))
