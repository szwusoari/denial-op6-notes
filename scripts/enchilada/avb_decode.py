import struct, hashlib, sys

FOOTER = struct.Struct('>4sIIQQQ28s')

def parse_footer(img):
    magic, maj, minr, ois, voff, vsize, _res = FOOTER.unpack_from(img, len(img) - 64)
    return dict(magic=magic, ver=(maj, minr), original_image_size=ois, vbmeta_offset=voff, vbmeta_size=vsize)

def parse_vbmeta_header(b):
    (magic, maj, minr, auth, aux, alg) = struct.unpack_from('>4sIIQQI', b, 0)
    offs = struct.unpack_from('>11Q', b, 32)
    flags, ril = struct.unpack_from('>II', b, 120)
    return dict(magic=magic, ver=(maj, minr), auth=auth, aux=aux, alg=alg,
                hash_off=offs[0], hash_size=offs[1], sig_off=offs[2], sig_size=offs[3],
                pk_off=offs[4], pk_size=offs[5], pkm_off=offs[6], pkm_size=offs[7],
                desc_off=offs[8], desc_size=offs[9], rollback=offs[10], flags=flags, ril=ril)

def walk_desc(b, base, size):
    out = []
    off = base
    end = base + size
    while off + 16 <= end:
        tag, nbf = struct.unpack_from('>QQ', b, off)
        if tag == 0:
            out.append(dict(tag='end', off=off))
            break
        body = b[off + 16: off + 16 + nbf]
        if tag == 2:
            (image_size,) = struct.unpack_from('>Q', body, 0)
            alg = body[8:40].split(b'\x00')[0].decode(errors='replace')
            pnl, sl, dl, fl = struct.unpack_from('>IIII', body, 40)
            p = 60
            name = body[p:p + pnl]; p += pnl
            salt = body[p:p + sl]; p += sl
            digest = body[p:p + dl]
            out.append(dict(tag='hash', image_size=image_size, alg=alg, name=name.decode(errors='replace'),
                            salt=salt.hex(), digest=digest.hex(), flags=fl, off=off, nbf=nbf,
                            digest_off=off + 16 + 60 + pnl + sl))
        else:
            out.append(dict(tag=tag, nbf=nbf, off=off))
        off += 16 + nbf
    return out

for path in sys.argv[1:]:
    img = open(path, 'rb').read()
    f = parse_footer(img)
    print(f'== {path} size={len(img)}')
    print('   footer', {k: v for k, v in f.items()})
    vb = img[f['vbmeta_offset']:f['vbmeta_offset'] + f['vbmeta_size']]
    h = parse_vbmeta_header(vb)
    print('   vbmeta', h)
    for d in walk_desc(vb, h['desc_off'], h['desc_size']):
        print('   desc', d)
        if d.get('tag') == 'hash':
            salt = bytes.fromhex(d['salt'])
            n = d['image_size']
            for algo in ('sha256', 'sha1'):
                hh = hashlib.new(algo)
                hh.update(img[:n]); hh.update(salt)
                if hh.hexdigest() == d['digest']:
                    print(f'     -> MATCH {algo}(image[:{n}] + salt)')

