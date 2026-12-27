from pathlib import Path
import re, shutil, subprocess, sys
W=Path('/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace')
dst=Path('/opt/denial-op6-notes-public')
shutil.copy2(W/'AGENTS.md', dst/'docs'/'AGENTS.md')
shutil.copy2(W/'WORKLOG.md', dst/'docs'/'WORKLOG.md')
shutil.copytree(W/'out'/'logs', dst/'logs', dirs_exist_ok=True)
pats=[
 ('device_serial', re.compile(r'<device-serial>', re.I), '<device-serial>'),
 ('mac', re.compile(r'(?<![0-9A-Fa-f])(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}(?![0-9A-Fa-f])'), '<mac>'),
 ('private_ip', re.compile(r'\b(?:10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b'), '<private-ip>'),
 ('ssid', re.compile(r'<ssid>'), '<ssid>'),
 ('desktop_host', re.compile(r'<host>'), '<host>'),
 ('linklocal_v6', re.compile(r'\bfe80:[0-9A-Fa-f:]+'), '<link-local-v6>'),
]
cnt={n:0 for n,_,_ in pats}; changed=0
for p in dst.rglob('*'):
    if not p.is_file() or '.git' in p.parts: continue
    try: t=p.read_text()
    except Exception: continue
    o=t
    for n,rx,rep in pats:
        t,k=rx.subn(rep,t); cnt[n]+=k
    if t!=o: p.write_text(t); changed+=1
print('sanitized files changed',changed,cnt)
bad=[]
for p in dst.rglob('*'):
    if not p.is_file() or '.git' in p.parts: continue
    try: t=p.read_text()
    except Exception: continue
    for n,rx,rep in pats:
        if rx.search(t): bad.append((n,str(p.relative_to(dst))))
    if re.search(r'gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}',t): bad.append(('token',str(p.relative_to(dst))))
print('remaining', bad[:10], 'count', len(bad))
if bad: sys.exit(1)
subprocess.run(['git','-C',str(dst),'add','-A'],check=True)
r=subprocess.run(['git','-C',str(dst),'commit','-q','-m','Sync final 2026-12-27 notes and logs (sanitized)'],text=True,capture_output=True)
print('commit', r.returncode, r.stdout.strip(), r.stderr.strip()[:200])
url='https://github.com/szwusoari/denial-op6-notes.git'
u=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'], text=True).strip()
cred=re.match(r'https://([^/@]+)@github\.com/', u).group(1); token=cred.split(':',1)[1] if ':' in cred else cred
import base64
hdr='Authorization: Basic '+base64.b64encode(('x-access-token:'+token).encode()).decode()
p=subprocess.run(['git','-C',str(dst),'-c','http.extraHeader='+hdr,'push',url,'main'], text=True, capture_output=True, timeout=300)
print('push', p.returncode, (p.stdout+p.stderr).replace(token,'***')[-500:])
print('head', subprocess.check_output(['git','-C',str(dst),'log','--oneline','-2'], text=True).strip())