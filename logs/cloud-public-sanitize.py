from pathlib import Path
import re, shutil, subprocess
src=Path('/opt/denial-op6-notes'); dst=Path('/opt/denial-op6-notes-public')
if dst.exists(): shutil.rmtree(dst)
shutil.copytree(src,dst,ignore=shutil.ignore_patterns('.git'))
pats=[
 ('device_serial', re.compile(r'<device-serial>', re.I), '<device-serial>'),
 ('mac', re.compile(r'(?<![0-9A-Fa-f])(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}(?![0-9A-Fa-f])'), '<mac>'),
 ('private_ip', re.compile(r'\b(?:10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b'), '<private-ip>'),
 ('ssid', re.compile(r'<ssid>'), '<ssid>'),
 ('desktop_host', re.compile(r'<host>'), '<host>'),
 ('linklocal_v6', re.compile(r'\bfe80:[0-9A-Fa-f:]+'), '<link-local-v6>'),
]
counts={n:0 for n,_,_ in pats}; changed=0; skipped=0
for p in dst.rglob('*'):
    if not p.is_file(): continue
    try: t=p.read_text()
    except Exception: skipped+=1; continue
    orig=t
    for n,rx,rep in pats:
        t,k=rx.subn(rep,t); counts[n]+=k
    if t!=orig: p.write_text(t); changed+=1
print('sanitized files', changed, 'skipped binary', skipped, 'replacements', counts)
# README wording
rp=dst/'README.md'; t=rp.read_text()
t=t.replace('# OnePlus 6 (enchilada) — Denial / Perpetua local notes (private backup)','# OnePlus 6 (enchilada) — Denial / Perpetua local notes (sanitized public backup)')
t=t.replace('Private convenience backup of the working notes','Sanitized public convenience backup of the working notes')
t=t.replace('- `logs/`: raw logs and helper scripts from debugging (may contain device serial numbers, MAC addresses, local IPs — private repository only).','- `logs/`: debug logs and helper scripts. Device serial numbers, MAC addresses, private IPv4 addresses, link-local IPv6 addresses, SSIDs and the desktop hostname are replaced with placeholders in this public copy; the raw logs stay on the original machine.')
t=t.replace('Snapshot: 2026-12-27 (Asia/Shanghai).', 'Snapshot: 2026-12-27 (Asia/Shanghai). Device identifiers have been redacted (see `logs/` entry below).')
rp.write_text(t)
# rescan
bad=0
for p in dst.rglob('*'):
    if not p.is_file(): continue
    try: t=p.read_text()
    except Exception: continue
    for n,rx,rep in pats:
        if rx.search(t): print('REMAINS', n, p.relative_to(dst)); bad+=1
        if n=='token_like' and re.search(r'gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}', t): print('TOKEN?', p); bad+=1
print('remaining sensitive matches:', bad)
# fresh git history
subprocess.run(['git','-C',str(dst),'init','-q','-b','main'],check=True)
subprocess.run(['git','-C',str(dst),'config','user.name','szwusoari'],check=True)
subprocess.run(['git','-C',str(dst),'config','user.email','szwusoari@users.noreply.github.com'],check=True)
subprocess.run(['git','-C',str(dst),'add','-A'],check=True)
subprocess.run(['git','-C',str(dst),'commit','-q','-m','Backup: sanitized OnePlus 6 Denial/Perpetua notes and patches (2026-12-27)'],check=True)
print(subprocess.check_output(['git','-C',str(dst),'log','--oneline','-1'], text=True).strip())
print('files', sum(1 for p in dst.rglob('*') if p.is_file() and '.git' not in p.parts))