"""Build an Android boot image (header v0) for OnePlus 6.

Layout mirrors what the stock/pmOS images use:
  [header, padded to page][kernel+gzip, padded to page][ramdisk, padded to page]
kernel blob = gzip(Image) followed by our DTB (appended, like stock).
No AVB footer is written: boot_b's existing footer is stale (it points at
garbage) and the device boots with an unlocked bootloader, so verification
does not run.
"""
import argparse
import gzip
import hashlib
import struct


def parse_header(img):
    (magic, ksize, kaddr, rsize, raddr, ssize, saddr, tags, page,
     ver, osv) = struct.unpack_from('<8sIIIIIIIIII', img, 0)
    name = img[48:64].split(b'\0')[0]
    cmdline = img[64:576].split(b'\0')[0]
    return dict(magic=magic, kaddr=kaddr, raddr=raddr, saddr=saddr, tags=tags,
                page=page, ver=ver, osv=osv, name=name, cmdline=cmdline)


def round_up(n, a):
    return (n + a - 1) // a * a


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--template', required=True)
    ap.add_argument('--kernel', required=True, help='raw arm64 Image')
    ap.add_argument('--dtb', required=True)
    ap.add_argument('--ramdisk', required=True, help='gzipped cpio')
    ap.add_argument('--cmdline', default='console=tty0 rdinit=/init panic=5')
    ap.add_argument('--name', default='perpetua')
    ap.add_argument('--out', required=True)
    args = ap.parse_args()

    tmpl = open(args.template, 'rb').read()
    h = parse_header(tmpl)
    assert h['magic'] == b'ANDROID!', h['magic']
    assert h['ver'] == 0, f'template header version {h["ver"]}'
    page = h['page'] or 4096

    image = open(args.kernel, 'rb').read()
    dtb = open(args.dtb, 'rb').read()
    kernel_blob = gzip.compress(image, 9) + dtb
    ramdisk = open(args.ramdisk, 'rb').read()

    cmdline = args.cmdline.encode()
    name = args.name.encode()[:16]
    ident = hashlib.sha1(kernel_blob + ramdisk + b'').digest()
    ident = ident + b'\0' * (32 - len(ident))

    header = struct.pack('<8sIIIIIIIIII', b'ANDROID!', len(kernel_blob), h['kaddr'],
                         len(ramdisk), h['raddr'], 0, h['saddr'], h['tags'], page, 0, h['osv'])
    header += name.ljust(16, b'\0')
    header += cmdline.ljust(512, b'\0')
    header += ident
    header += b'\0' * 1024
    header = header.ljust(page, b'\0')

    body = kernel_blob.ljust(round_up(len(kernel_blob), page), b'\0')
    body += ramdisk.ljust(round_up(len(ramdisk), page), b'\0')
    out = header + body
    out = out.ljust(round_up(len(out), page), b'\0')

    with open(args.out, 'wb') as f:
        f.write(out)
    print(f'kernel raw   {len(image)} -> blob {len(kernel_blob)} (gzip {len(kernel_blob)-len(dtb)} + dtb {len(dtb)})')
    print(f'ramdisk      {len(ramdisk)}')
    print(f'image        {len(out)} bytes, page {page}, cmdline {cmdline.decode()}')


if __name__ == '__main__':
    main()

