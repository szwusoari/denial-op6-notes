import re, subprocess, urllib.request, json
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
def api(path):
    req=urllib.request.Request('https://api.github.com'+path,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r: return json.load(r)
    except Exception as e: return {'__error__':str(e)}
a=api('/repos/denialwm/linux-perpetua'); print('linux-perpetua default_branch=',a.get('default_branch'),'| pushed_at=',a.get('pushed_at'),'| updated_at=',a.get('updated_at'))
for b in ('perpetua/v7.3','perpetua/v7.4'):
    d=api('/repos/denialwm/linux-perpetua/branches/'+b.replace('/','%2F')); c=d.get('commit',{}); print(b,'->',c.get('sha'),(c.get('commit') or {}).get('author',{}).get('date'),(c.get('commit') or {}).get('message','').split('\n')[0][:120])
d=api('/repos/szwusoari/phonewave/branches/devices%2Fenchilada'); print('szwusoari:devices/enchilada ->',(d.get('commit') or {}).get('sha'),(d.get('commit') or {}).get('commit',{}).get('author',{}).get('date'))
d=api('/repos/denialwm/phonewave/pulls/89'); print('PR89 head',d.get('head',{}).get('sha'),'updated',d.get('updated_at'),'comments',d.get('comments'),'merged',d.get('merged'))
a2=api('/repos/denialwm/phonewave/pulls/89/commits?per_page=100'); print('PR89 commits',len(a2) if isinstance(a2,list) else a2, (a2[-1]['commit']['author']['date'] if isinstance(a2,list) and a2 else ''))