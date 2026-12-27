import re, subprocess, urllib.request, json, os
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
m=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url)
if not m:
    print('NO_TOKEN'); raise SystemExit(1)
token=m.group(1)
def api(path):
    req=urllib.request.Request('https://api.github.com'+path,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r:
            return json.load(r)
    except Exception as e:
        return {'__error__':str(e)}
u=api('/user'); print('authenticated_as=',u.get('login'), '| error=',u.get('__error__'))
print('rate=', {k:v for k,v in api('/rate_limit').get('resources',{}).get('core',{}).items() if k in ('limit','remaining','reset')})
for repo,num in [('denialwm/linux-perpetua',215),('denialwm/linux-perpetua',217),('denialwm/phonewave',89)]:
    print('\n=== %s #%s ==='%(repo,num))
    d=api(f'/repos/{repo}/pulls/{num}')
    print('TITLE:',d.get('title'),'| state',d.get('state'),'| merged',d.get('merged'),'| draft',d.get('draft'),'| comments',d.get('comments'),'| review_comments',d.get('review_comments'),'| updated',d.get('updated_at'),'| error',d.get('__error__'), d.get('message'))
    print('URL:',d.get('html_url'),'| HEAD',d.get('head',{}).get('sha'),'| base',d.get('base',{}).get('ref'))
    cs=api(f'/repos/{repo}/issues/{num}/comments?per_page=100')
    print('ISSUE_COMMENTS', len(cs) if isinstance(cs,list) else cs)
    if isinstance(cs,list):
        for c in cs[-12:]:
            print(' --',c.get('created_at'),'|',c.get('user',{}).get('login'),'|',c.get('author_association'),'|',(c.get('body') or '').replace('\r','')[:1200].replace('\n',' ⏎ '))
    rs=api(f'/repos/{repo}/pulls/{num}/reviews?per_page=100')
    print('REVIEWS', len(rs) if isinstance(rs,list) else rs)
    if isinstance(rs,list):
        for c in rs[-10:]:
            print(' --',c.get('submitted_at'),'|',c.get('user',{}).get('login'),'|',c.get('state'),'|',(c.get('body') or '').replace('\r','')[:800].replace('\n',' ⏎ '))
    rc=api(f'/repos/{repo}/pulls/{num}/comments?per_page=100')
    print('REVIEW_COMMENTS', len(rc) if isinstance(rc,list) else rc)
    if isinstance(rc,list):
        for c in rc[-10:]:
            print(' --',c.get('created_at'),'|',c.get('user',{}).get('login'),'|',c.get('path'),'|',(c.get('body') or '')[:600].replace('\n',' ⏎ '))