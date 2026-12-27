import re, subprocess, urllib.request, json
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
def api(path, method='GET', data=None):
    body=json.dumps(data).encode() if data is not None else None
    req=urllib.request.Request('https://api.github.com'+path,method=method,data=body,headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-gh-check','Content-Type':'application/json'})
    try:
        with urllib.request.urlopen(req,timeout=30) as r: return json.load(r)
    except Exception as e: return {'__error__':str(e)}
d=api('/repos/denialwm/phonewave/pulls/89')
print('before comment: state',d.get('state'),'head',d.get('head',{}).get('sha'),'updated',d.get('updated_at'),'comments',d.get('comments'))
if d.get('head',{}).get('sha')!='8b837226b9f9b98d4866ca3c328cfe9f33607cb9':
    print('HEAD_MISMATCH'); raise SystemExit(1)
body=("Hi @OrangeXarot — quick check-in: are you still planning to send your OnePlus 6 work (boot/ and the rest) as a PR to `szwusoari:devices/enchilada`? "
      "I've just rebased this branch onto the current `main` (head `8b83722`), so if you send it, please base it on that. "
      "If you no longer have time for it, just let me know and I'll pick it up from your public port. Thanks!")
c=api('/repos/denialwm/phonewave/issues/89/comments','POST',{'body':body})
print('comment_created:',c.get('html_url'),'| id',c.get('id'),'| error',c.get('__error__') or c.get('message'))
d2=api('/repos/denialwm/phonewave/pulls/89'); print('after: head',d2.get('head',{}).get('sha'),'updated',d2.get('updated_at'),'comments',d2.get('comments'))
cs=api('/repos/denialwm/phonewave/issues/89/comments?per_page=100')
if isinstance(cs,list):
    for x in cs[-2:]: print('  ',x.get('created_at'),x.get('user',{}).get('login'),'|',(x.get('body') or '')[:300].replace('\n',' / '))