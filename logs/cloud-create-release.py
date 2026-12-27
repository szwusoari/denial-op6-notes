import subprocess, re, json, urllib.request, urllib.error, urllib.parse, os, sys, time
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'], text=True).strip()
cred=re.match(r'https://([^/@]+)@github\.com/', url).group(1); token=cred.split(':',1)[1] if ':' in cred else cred
def api(path, method='GET', data=None):
    req=urllib.request.Request('https://api.github.com'+path, method=method,
        headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-backup'})
    if data is not None:
        req.data=json.dumps(data).encode(); req.add_header('Content-Type','application/json')
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            b=r.read(); return r.status, json.loads(b) if b else None
    except urllib.error.HTTPError as e:
        b=e.read(); return e.code, (json.loads(b) if b else None)
w='/mnt/c/Users/szwusoari/Downloads/文档/deepseek-harness/default-workspace'
tag='enchilada-v74-20261227'
body="""Boot artifacts for the OnePlus 6 (enchilada) Perpetua 7.4 local port (2026-12-27).

- `boot_b-perpetua-740.img` - 7.4.0+ #1 boot image (sha256 f138e839342519a2163d7aa6b0c619507b5ceb41945d3f432ed31103f1c36b43).
- `boot_b-perpetua-7310.img` - previous 7.3.10 #1 image for rolling back (sha256 7dad42c443548d47e75a7334b18d57778381371ab8484e1b65e113708aab027c).
- `boot_b-perpetua-batt1.img`, `boot_b-perpetua-haptic1.img`, `boot_b-perpetua-mic11.img` - older 7.3.7 history / recovery images.
- `SHA256SUMS` - checksums for all five images.
- `mod740.tgz` - /lib/modules/7.4.0+ for the 7.4 image (`tar -xzf mod740.tgz -C /lib && depmod -a 7.4.0+`).
- `mod7310.tgz` - modules for 7.3.10 (rollback).
- `linux-perpetua-7.4-enchilada-v74.patch` - patch for the source branch.

Source: https://github.com/szwusoari/linux-perpetua/tree/enchilada-v74
Draft RFC PR: https://github.com/denialwm/linux-perpetua/pull/359
Kernel license: GPL-2.0 (out-of-tree local changes are on the branch above).

These are not full ROMs. Flash only `boot_b` (never slot A) and keep a known-good rollback image. The 7.4 port has short smoke tests only (systemd running, 0 failed units, dpu error 0 at ~15 min uptime); long-term stability is not yet proven. Use at your own risk.
"""
st,r=api('/repos/szwusoari/linux-perpetua/releases?per_page=100')
print('list releases', st, [x.get('tag_name') for x in r] if isinstance(r,list) else r)
rel=next((x for x in (r or []) if x.get('tag_name')==tag), None)
if rel is None:
    st,rel=api('/repos/szwusoari/linux-perpetua/releases','POST',{'tag_name':tag,'target_commitish':'enchilada-v74','name':'OnePlus 6 boot images - v7.4 local port (2026-12-27)','body':body,'draft':False,'prerelease':True})
    print('create release', st)
if not isinstance(rel,dict) or 'id' not in rel:
    print('release error', rel); sys.exit(1)
rel_id=rel['id']; up=rel['upload_url']; print('release_id',rel_id,'html',rel.get('html_url'))
assets={
 'boot_b-perpetua-740.img': w+'/out/artifacts/boot_b-perpetua-740.img',
 'boot_b-perpetua-7310.img': w+'/out/artifacts/boot_b-perpetua-7310.img',
 'boot_b-perpetua-batt1.img': w+'/out/artifacts/boot_b-perpetua-batt1.img',
 'boot_b-perpetua-haptic1.img': w+'/out/artifacts/boot_b-perpetua-haptic1.img',
 'boot_b-perpetua-mic11.img': w+'/out/artifacts/boot_b-perpetua-mic11.img',
 'SHA256SUMS': w+'/out/artifacts/SHA256SUMS',
 'linux-perpetua-7.4-enchilada-v74.patch': '/opt/denial-op6-notes/patches/linux-perpetua-7.4-enchilada-v74.patch',
 'mod740.tgz': '/opt/work/mod740.tgz',
 'mod7310.tgz': '/opt/work/mod7310.tgz',
}
st,existing=api(f'/repos/szwusoari/linux-perpetua/releases/{rel_id}/assets?per_page=100')
have={a['name']:a for a in existing} if isinstance(existing,list) else {}
for name,path in assets.items():
    if not os.path.isfile(path): print('MISSING',path); sys.exit(1)
    if name in have: print('already uploaded', name, have[name].get('size')); continue
    size=os.path.getsize(path)
    base=up.split('{')[0]; url2=base+'?name='+urllib.parse.quote(name)
    print('uploading', name, size, flush=True); t0=time.time()
    p=subprocess.run(['curl','-sS','-o','/tmp/gh-asset-response.json','-w','%{http_code}','-H','Authorization: Bearer '+token,'-H','Content-Type: application/octet-stream','--max-time','1800','--data-binary','@'+path,url2], text=True, capture_output=True)
    code=(p.stdout or '').strip()
    try: resp=json.load(open('/tmp/gh-asset-response.json'))
    except Exception: resp={}
    print('  http',code,'time %.0fs'%(time.time()-t0), 'state',resp.get('state'), 'size',resp.get('size'), 'name',resp.get('name'))
    if code not in ('201','200'): print('  ERR', (resp.get('message') or p.stderr or '')[:300]); sys.exit(1)
st,fin=api(f'/repos/szwusoari/linux-perpetua/releases/{rel_id}/assets?per_page=100')
print('final_assets', st); 
for a in fin: print(' ',a['name'],a['size'],a.get('state'),a.get('browser_download_url'))
print('release_url', rel.get('html_url'))