import sys
img = open(sys.argv[1], 'rb').read()
off = int(sys.argv[2])
n = int(sys.argv[3]) if len(sys.argv) > 3 else 96
b = img[off:off + n]
print('hexdump at', off)
for i in range(0, len(b), 16):
    chunk = b[i:i + 16]
    print(f'{off+i:08x}  {chunk.hex(" ")}  {"".join(chr(c) if 32 <= c < 127 else "." for c in chunk)}')
