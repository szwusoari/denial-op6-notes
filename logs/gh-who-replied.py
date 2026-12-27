import re, subprocess, urllib.request, urllib.parse, json
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
def api(path, raw=False):
    req=urllib.request.Request('https://api.github.com'+path if path.startswith('/') else path,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r:
            return json.load(r) if not raw else r.read()
    except Exception as e:
        return {'__error__':str(e)}
print('=== szwusoari/phonewave pulls all ===')
a=api('/repos/szwusoari/phonewave/pulls?state=all&per_page=100')
if isinstance(a,list):
    for x in a: print(x['number'],x['state'],x['user']['login'],x['head']['ref'],'->',x['base']['ref'],'|',x['title'],'|',x.get('updated_at'))
else: print(a)
print('=== szwusoari/phonewave branches ===')
a=api('/repos/szwusoari/phonewave/branches?per_page=100'); print([x['name'] for x in a] if isinstance(a,list) else a)
print('=== search PRs by OrangeXarot recent ===')
q=urllib.parse.quote('author:OrangeXarot type:pr updated:>=2026-12-18')
a=api('/search/issues?q='+q+'&per_page=50&sort=updated&order=desc')
if isinstance(a,dict) and 'items' in a:
    print('total',a.get('total_count'))
    for x in a['items']: print(x['created_at'],x['updated_at'],x['state'],x['user']['login'],x['repository_url'].split('/')[-1],'#'+str(x['number']),x['title'],x['html_url'])
else: print(a)
print('=== search phonewave enchilada PRs ===')
q=urllib.parse.quote('repo:szwusoari/phonewave type:pr')
a=api('/search/issues?q='+q+'&per_page=50')
if isinstance(a,dict) and 'items' in a:
    print('total',a.get('total_count')); [print(x['number'],x['state'],x['user']['login'],x['title'],x['html_url'],x['updated_at']) for x in a['items']]
else: print(a)
print('=== notifications ===')
a=api('/notifications?per_page=50')
if isinstance(a,list):
    print('count',len(a))
    for x in a: print(x.get('updated_at'),x.get('unread'),x.get('reason'),x.get('repository',{}).get('full_name'),x.get('subject',{}).get('type'),x.get('subject',{}).get('title'),x.get('subject',{}).get('url'))
else: print(a)
print('=== OrangeXarot repos/phonewave? ===')
for path in ['/repos/OrangeXarot/phonewave','/repos/OrangeXarot/denial-oneplus6','/repos/OrangeXarot/linux-perpetua']:
    d=api(path)
    if isinstance(d,dict) and 'full_name' in d: print(d['full_name'],'| pushed',d.get('pushed_at'),'| default',d.get('default_branch'),'| fork',d.get('fork'),'| parent',d.get('parent',{}).get('full_name'))
    else: print(path, d.get('message') or d.get('__error__'))
print('=== OrangeXarot branches denial-oneplus6 ===')
a=api('/repos/OrangeXarot/denial-oneplus6/branches?per_page=100'); print([x['name'] for x in a] if isinstance(a,list) else a)
print('=== timeline PR89 last events ===')
a=api('/repos/denialwm/phonewave/issues/89/timeline?per_page=100')
if isinstance(a,list):
    for e in a[-8:]: print(e.get('created_at'),e.get('event'),e.get('actor',{}).get('login'),e.get('commit_id'),(e.get('body') or '')[:200].replace('\n',' / '))
else: print(a)