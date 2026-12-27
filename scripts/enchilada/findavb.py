import sys
img = open(sys.argv[1], 'rb').read()
for magic in (b'AVB0', b'AVBf'):
    pos = 0
    hits = []
    while True:
        i = img.find(magic, pos)
        if i < 0:
            break
        hits.append(i)
        pos = i + 1
    print(magic, len(hits), hits[:10])
print('nonzero bytes after 31,035,392:', sum(1 for c in img[31035392:] if c))
print('total len', len(img))
