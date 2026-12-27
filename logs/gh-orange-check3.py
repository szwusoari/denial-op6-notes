import re, subprocess, urllib.request, json
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
def api(path):
    req=urllib.request.Request('https://api.github.com'+path,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r: return json.load(r)
    except Exception as e: return {'__error__':str(e)}
print('=== OrangeXarot/phonewave branch names matching or original ===')
a=api('/repos/OrangeXarot/phonewave/branches?per_page=100')
print('total',len(a) if isinstance(a,list) else a)
if isinstance(a,list):
    print('names:', ', '.join(b['name'] for b in a))
    for b in a:
        if re.search(r'ench|oneplus|device',b['name'],re.I):
            c=api('/repos/OrangeXarot/phonewave/commits/'+b['commit']['sha'])
            print('  branch',b['name'],'->',(c.get('commit') or {}).get('author',{}).get('date'),(c.get('commit') or {}).get('message','').split('\n')[0][:100])
print('=== upstream phonewave PRs authored by OrangeXarot ===')
for page in (1,2,3):
    a=api('/repos/denialwm/phonewave/pulls?state=all&per_page=100&page=%d'%page)
    if not isinstance(a,list): print(a); break
    for x in a:
        if x['user']['login']=='OrangeXarot': print(' ',x['number'],x['state'],x['title'],x['html_url'],x['updated_at'])
    if len(a)<100: break
print('=== upstream linux-perpetua PRs authored by OrangeXarot ===')
for page in (1,2,3):
    a=api('/repos/denialwm/linux-perpetua/pulls?state=all&per_page=100&page=%d'%page)
    if not isinstance(a,list): print(a); break
    for x in a:
        if x['user']['login']=='OrangeXarot': print(' ',x['number'],x['state'],x['title'],x['html_url'],x['updated_at'])
    if len(a)<100: break
print('=== OrangeXarot public events (concise) ===')
a=api('/users/OrangeXarot/events/public?per_page=100')
if isinstance(a,list):
    for e in a[:20]:
        p=e.get('payload',{}); extra=p.get('action','')+' ref='+str(p.get('ref',''))+' issue='+str((p.get('issue') or {}).get('number',''))+' commits='+str(len(p.get('commits',[]) if isinstance(p.get('commits'),list) else []))
        print(e.get('created_at'),e.get('type'),e.get('repo',{}).get('name'),extra[:120])
else: print(a)