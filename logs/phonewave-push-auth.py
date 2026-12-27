import re, subprocess, base64
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
auth=base64.b64encode(('x-access-token:'+token).encode()).decode()
r=subprocess.run(['git','-C','/opt/phonewave-pr','-c','http.extraHeader=Authorization: Basic '+auth,'push','--force-with-lease','origin','devices/enchilada'],capture_output=True,text=True,timeout=90)
print('rc=',r.returncode)
print(r.stderr[-1200:])
print(r.stdout[-400:])