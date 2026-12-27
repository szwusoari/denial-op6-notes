import re, subprocess, urllib.request, urllib.parse, json
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
def api(path):
    req=urllib.request.Request('https://api.github.com'+path,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r: return json.load(r)
    except Exception as e: return {'__error__':str(e)}
a=api('/repos/OrangeXarot/phonewave/branches?per_page=100')
print('branches raw type',type(a), str(a)[:500])
print('=== OrangeXarot/phonewave pulls ===')
print(str(api('/repos/OrangeXarot/phonewave/pulls?state=all&per_page=50'))[:800])
print('=== denialwm/phonewave pulls ===')
a=api('/repos/denialwm/phonewave/pulls?state=all&per_page=100&sort=updated&direction=desc')
print(str(a)[:200] if not isinstance(a,list) else 'count=%d'%len(a))
if isinstance(a,list):
    for x in a[:15]: print(x.get('number'),x.get('state'),(x.get('user') or {}).get('login'),x.get('title'),x.get('updated_at'))
print('=== search author OrangeXarot ===')
q=urllib.parse.quote('author:OrangeXarot type:pr')
a=api('/search/issues?q='+q+'&per_page=50'); print(str(a)[:1200])
print('=== events ===')
a=api('/users/OrangeXarot/events/public?per_page=20'); print(str(a)[:1500])
print('=== commits ===')
a=api('/repos/OrangeXarot/phonewave/commits?since=2026-12-23T00:00:00Z&per_page=30'); print(str(a)[:1200])