import subprocess, re, json, urllib.request, urllib.error, base64, sys
u=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'], text=True).strip()
cred=re.match(r'https://([^/@]+)@github\.com/', u).group(1); token=cred.split(':',1)[1] if ':' in cred else cred
def api(path, method='GET', data=None):
    req=urllib.request.Request('https://api.github.com'+path, method=method,
        headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-backup'})
    if data is not None:
        req.data=json.dumps(data).encode(); req.add_header('Content-Type','application/json')
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            b=r.read(); return r.status, (json.loads(b) if b else None)
    except urllib.error.HTTPError as e:
        b=e.read(); return e.code, (json.loads(b) if b else None)
name='denial-op6-notes'
st,r=api('/repos/szwusoari/'+name)
print('lookup', st)
if st==404:
    st,r=api('/user/repos','POST',{'name':name,'private':False,'description':'Sanitized public backup: Denial on OnePlus 6 (enchilada) working notes, scripts, UCM and patches','has_issues':True,'has_wiki':False,'auto_init':False})
    print('create', st)
if st not in (200,201):
    print('repo error', st, r); sys.exit(1)
print('repo', r.get('full_name'), 'private', r.get('private'), 'html', r.get('html_url'))
url='https://github.com/szwusoari/'+name+'.git'
hdr='Authorization: Basic '+base64.b64encode(('x-access-token:'+token).encode()).decode()
p=subprocess.run(['git','-C','/opt/denial-op6-notes-public','-c','http.extraHeader='+hdr,'push','-u',url,'main'], text=True, capture_output=True, timeout=300)
print('push_rc', p.returncode)
print((p.stdout+p.stderr).replace(token,'***')[-800:])
if p.returncode!=0: sys.exit(1)
st,r=api('/repos/szwusoari/'+name)
print('verified', st, 'private', r.get('private'), 'default_branch', r.get('default_branch'), 'size', r.get('size'), 'url', r.get('html_url'))
# check remote head equals local
local=subprocess.check_output(['git','-C','/opt/denial-op6-notes-public','rev-parse','main'], text=True).strip()
st,x=api('/repos/szwusoari/'+name+'/commits/main'); print('remote_head', x.get('sha') if isinstance(x,dict) else None, 'local', local, 'match', isinstance(x,dict) and x.get('sha')==local)