import re, subprocess, urllib.request, urllib.parse, json
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
def api(path):
    req=urllib.request.Request('https://api.github.com'+path,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r: return json.load(r)
    except Exception as e: return {'__error__':str(e)}
print('=== OrangeXarot/phonewave branches ===')
a=api('/repos/OrangeXarot/phonewave/branches?per_page=100')
if isinstance(a,list):
    for b in a: print(b['name'],b['commit']['sha'][:10],b['commit']['commit']['author']['date'],b['commit']['commit']['message'].split('\n')[0][:100])
else: print(a)
print('=== OrangeXarot/phonewave pulls all ===')
a=api('/repos/OrangeXarot/phonewave/pulls?state=all&per_page=50'); print([(x['number'],x['state'],x['title'],x['head']['ref'],x['base']['ref'],x['updated_at']) for x in a] if isinstance(a,list) else a)
print('=== denialwm/phonewave pulls list by users ===')
a=api('/repos/denialwm/phonewave/pulls?state=all&per_page=100&sort=updated&direction=desc')
if isinstance(a,list): print('count',len(a),'| recent:',[(x['number'],x['state'],x['user']['login'],x['title'],x['updated_at']) for x in a[:12]])
else: print(a)
print('=== search author OrangeXarot PRs ===')
q=urllib.parse.quote('author:OrangeXarot type:pr')
a=api('/search/issues?q='+q+'&per_page=50')
if isinstance(a,dict) and 'items' in a: print('total',a.get('total_count'),'|',[(x['number'],x['state'],x['title'],x['repository_url'].split('/')[-1],x['updated_at'],x['html_url']) for x in a['items'][:10]])
else: print(a)
print('=== OrangeXarot public events ===')
a=api('/users/OrangeXarot/events/public?per_page=30')
if isinstance(a,list):
    for e in a[:15]: print(e.get('created_at'),e.get('type'),e.get('repo',{}).get('name'),str(e.get('payload',{}).get('ref',''))[:80])
else: print(a)
print('=== OrangeXarot/phonewave commits since Dec 23 ===')
a=api('/repos/OrangeXarot/phonewave/commits?since=2026-12-23T00:00:00Z&per_page=30')
if isinstance(a,list): print([(x['sha'][:10],x['commit']['author']['date'],x['commit']['message'].split('\n')[0][:80]) for x in a[:15]])
else: print(a)