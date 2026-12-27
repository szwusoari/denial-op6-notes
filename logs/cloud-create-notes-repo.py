import subprocess, re, json, urllib.request, urllib.error, base64, sys
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'], text=True).strip()
cred=re.match(r'https://([^/@]+)@github\.com/', url).group(1); token=cred.split(':',1)[1] if ':' in cred else cred
def api(path, method='GET', data=None):
    req=urllib.request.Request('https://api.github.com'+path, method=method,
        headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-backup'})
    if data is not None:
        req.data=json.dumps(data).encode(); req.add_header('Content-Type','application/json')
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            b=r.read(); return r.status, json.loads(b) if b else None
    except urllib.error.HTTPError as e:
        b=e.read(); return e.code, json.loads(b) if b else None
name='denial-op6-notes'
st,r=api('/repos/szwusoari/'+name)
if st==404:
    st,r=api('/user/repos','POST',{'name':name,'private':True,'description':'Private working notes, scripts and patches for running Denial on OnePlus 6 (enchilada) with Perpetua kernels','has_issues':True,'has_wiki':False,'auto_init':False})
    print('create_status', st, (r.get('full_name') if isinstance(r,dict) else r), (r.get('private') if isinstance(r,dict) else ''))
elif st==200:
    print('repo already exists', r.get('full_name'), r.get('private'))
else:
    print('repo lookup failed', st, r); sys.exit(1)
if st not in (200,201): sys.exit(1)
fork_url='https://github.com/szwusoari/'+name+'.git'
basic=base64.b64encode(('x-access-token:'+token).encode()).decode()
hdr='Authorization: Basic '+basic
p=subprocess.run(['git','-C','/opt/denial-op6-notes','-c','http.extraHeader='+hdr,'push','-u',fork_url,'main'], text=True, capture_output=True, timeout=300)
print('push_rc', p.returncode)
print((p.stdout+p.stderr).replace(token,'***')[-1200:])
if p.returncode!=0: sys.exit(1)
st,r=api('/repos/szwusoari/'+name); print('repo_url', r.get('html_url'), 'private', r.get('private'), 'default_branch', r.get('default_branch'))