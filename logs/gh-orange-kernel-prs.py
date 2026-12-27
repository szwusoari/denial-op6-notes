import re, subprocess, urllib.request, json
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
def api(path):
    req=urllib.request.Request('https://api.github.com'+path,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r: return json.load(r)
    except Exception as e: return {'__error__':str(e)}
for num in (279,280,281,282,284,304):
    d=api('/repos/denialwm/linux-perpetua/pulls/%d'%num)
    print('\n=== #%d %s ==='%(num,d.get('title')))
    print('state',d.get('state'),'| merged',d.get('merged'),'| merged_at',d.get('merged_at'),'| closed_at',d.get('closed_at'),'| author',d.get('user',{}).get('login'),'| comments',d.get('comments'),'| review_comments',d.get('review_comments'),'| updated',d.get('updated_at'))
    print('head',d.get('head',{}).get('ref'),d.get('head',{}).get('sha'),'base',d.get('base',{}).get('ref'))
    body=(d.get('body') or '').replace('\r','')
    print('BODY:',body[:1800].replace('\n',' ⏎ '))
    cs=api('/repos/denialwm/linux-perpetua/issues/%d/comments?per_page=100'%num)
    if isinstance(cs,list):
        for c in cs[-8:]: print('  COMMENT',c.get('created_at'),'|',c.get('user',{}).get('login'),'|',(c.get('body') or '')[:1000].replace('\n',' ⏎ '))
    else: print('  comments',cs)