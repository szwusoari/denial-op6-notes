import subprocess, re, json, urllib.request, urllib.error, os, sys
repo='/tmp/denial-main'
url=subprocess.check_output(['git','-C',repo,'remote','get-url','origin'], text=True).strip()
m=re.match(r'https://([^/@]+)@github\.com/', url)
if not m:
    print('NO_CRED_IN_REMOTE'); sys.exit(1)
cred=m.group(1)
token=cred.split(':',1)[1] if ':' in cred else cred
print('credential_found', True, 'token_len', len(token))
def api(path, method='GET', data=None):
    req=urllib.request.Request('https://api.github.com'+path, method=method,
        headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-backup-check'})
    if data is not None:
        req.data=json.dumps(data).encode(); req.add_header('Content-Type','application/json')
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            b=r.read(); return r.status, json.loads(b) if b else None
    except urllib.error.HTTPError as e:
        b=e.read(); return e.code, json.loads(b) if b else None
st,u=api('/user'); print('user', st, u.get('login') if isinstance(u,dict) else None)
for name in ['denial-op6-notes']:
    st,r=api('/repos/szwusoari/'+name); print('repo',name,st, (r.get('private') if isinstance(r,dict) and st==200 else ''))
st,r=api('/repos/szwusoari/linux-perpetua/branches/enchilada-v74'); print('fork_branch_v74', st)
st,r=api('/repos/denialwm/linux-perpetua/pulls?state=all&head=szwusoari:enchilada-v74&per_page=5'); print('existing_prs', st, [p.get('html_url') for p in r] if isinstance(r,list) else None)
st,r=api('/repos/szwusoari/phonewave/branches/devices%2Fenchilada'); print('phonewave_branch', st, (r.get('commit',{}).get('sha','')[:10] if st==200 else ''))
st,r=api('/repos/szwusoari/denial-op6-notes/releases'); print('existing_releases', st, [x.get('tag_name') for x in r] if isinstance(r,list) else None)