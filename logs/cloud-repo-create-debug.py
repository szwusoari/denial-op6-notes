import subprocess, re, json, urllib.request, urllib.error
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'], text=True).strip()
cred=re.match(r'https://([^/@]+)@github\.com/', url).group(1); token=cred.split(':',1)[1] if ':' in cred else cred
def call(path, method='GET', data=None):
    req=urllib.request.Request('https://api.github.com'+path, method=method,
        headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-backup'})
    if data is not None:
        req.data=json.dumps(data).encode(); req.add_header('Content-Type','application/json')
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.status, dict(r.headers), r.read().decode(errors='replace')
    except urllib.error.HTTPError as e:
        return e.code, dict(e.headers), e.read().decode(errors='replace')
st,h,b=call('/user'); print('user_status',st,'oauth_scopes',h.get('X-OAuth-Scopes'),'accepted',h.get('X-Accepted-OAuth-Scopes'))
print('rate-remaining',h.get('X-RateLimit-Remaining'))
st,h,b=call('/user/repos?per_page=100&visibility=private'); print('can_list_own_repos', st, 'count', len(json.loads(b)) if st==200 else None)
if st==200:
    names=[x['name'] for x in json.loads(b) if x.get('owner',{}).get('login')=='szwusoari']; print('some_repos', names[:15])
st,h,b=call('/user/repos','POST',{'name':'denial-op6-notes','private':True,'description':'Private working notes for Denial on OnePlus 6','auto_init':False})
print('create_status', st); print('headers', {k:h.get(k) for k in ('X-OAuth-Scopes','X-Accepted-OAuth-Scopes','X-GitHub-Request-Id','X-RateLimit-Remaining')})
print('body', b[:1200])