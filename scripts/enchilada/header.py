#!/usr/bin/env python3
import struct, sys

for path in sys.argv[1:]:
    data = open(path, 'rb').read()
    print(f'== {path} ({len(data)} bytes)')
    magic = data[:8]
    print('magic', magic)
    kern = struct.unpack_from('<I', data, 8)[0]
    kern_addr = struct.unpack_from('<I', data, 12)[0]
    rd = struct.unpack_from('<I', data, 16)[0]
    rd_addr = struct.unpack_from('<I', data, 20)[0]
    second = struct.unpack_from('<I', data, 24)[0]
    tags = struct.unpack_from('<I', data, 32)[0]
    page = struct.unpack_from('<I', data, 36)[0]
    hv = struct.unpack_from('<I', data, 40)[0]
    osv = struct.unpack_from('<I', data, 44)[0]
    name = data[48:64].rstrip(b'\0')
    cmd = data[64:576].split(b'\0')[0]
    print(f'kernel={kern} kernel_addr={hex(kern_addr)} ramdisk={rd} ramdisk_addr={hex(rd_addr)} second={second} tags={hex(tags)} page={page} header_version={hv} os_version={hex(osv)}')
    print('name', name)
    print('cmdline', cmd.decode(errors='replace'))
    tail = data[-64:]
    print('last64', tail[:16], '...')
    if tail[:4] == b'AVBf':
        ver, orig, off, sz = struct.unpack_from('>IIQQ', tail, 4)
        print(f'AVB footer: version={ver} original_image_size={orig} vbmeta_offset={off} vbmeta_size={sz}')
    else:
        print('no AVB footer at end')
    if hv >= 1:
        print('recovery_dtbo_size', struct.unpack_from('<I', data, 1632)[0], 'offset', struct.unpack_from('<Q', data, 1636)[0])
    if hv >= 2:
        print('dtb_size', struct.unpack_from('<I', data, 1648)[0], 'dtb_addr', hex(struct.unpack_from('<Q', data, 1652)[0]))
