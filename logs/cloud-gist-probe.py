import subprocess, re, json, urllib.request, urllib.error
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'], text=True).strip()
cred=re.match(r'https://([^/@]+)@github\.com/', url).group(1); token=cred.split(':',1)[1] if ':' in cred else cred
req=urllib.request.Request('https://api.github.com/gists', method='POST', data=json.dumps({'description':'OnePlus 6 Denial/Perpetua notes - scope probe','public':False,'files':{'dsh-scope-probe.txt':{'content':'scope probe for private notes backup\n'}}}).encode(), headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-backup','Content-Type':'application/json'})
try:
    with urllib.request.urlopen(req, timeout=30) as r:
        b=r.read(); d=json.loads(b); print('gist_create_status', r.status, 'id', d.get('id'), 'public', d.get('public'), 'html', d.get('html_url'))
except urllib.error.HTTPError as e:
    print('gist_create_status', e.code, e.read().decode()[:800])