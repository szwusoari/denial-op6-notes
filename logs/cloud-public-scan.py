from pathlib import Path
import re
root=Path('/opt/denial-op6-notes')
texts=[]
for p in root.rglob('*'):
    if not p.is_file() or '.git' in p.parts: continue
    try: texts.append((p, p.read_text(errors='strict')))
    except Exception: pass
print('text files', len(texts), 'of', sum(1 for p in root.rglob('*') if p.is_file() and '.git' not in p.parts))
pats={
 'serial': re.compile(r'<device-serial>', re.I),
 'mac': re.compile(r'(?<![0-9A-Fa-f])(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}(?![0-9A-Fa-f])'),
 'private_ipv4': re.compile(r'\b(?:10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b'),
 'ssid': re.compile(r'<ssid>'),
 'hostname': re.compile(r'<host>'),
 'linklocal_v6': re.compile(r'\bfe80:[0-9A-Fa-f:]+'),
 'token_like': re.compile(r'gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}'),
 'maybe_imei_15digit': re.compile(r'(?<!\d)\d{15}(?!\d)'),
}
for n,rx in pats.items():
    hits=[(str(p.relative_to(root)), len(rx.findall(t))) for p,t in texts if rx.search(t)]
    print(n, 'files=',len(hits), 'occurrences=',sum(x[1] for x in hits), 'sample=', hits[:4])
print('ssid variants:', sorted(set(m for _,t in texts for m in re.findall(r'SSID[^\n]{0,30}', t)))[:5])
print('imei lines:', [l[:110] for _,t in texts for l in t.splitlines() if 'imei' in l.lower()][:8])