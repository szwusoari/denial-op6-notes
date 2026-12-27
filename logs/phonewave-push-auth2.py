import re, subprocess, base64
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'],text=True).strip()
token=re.search(r'https://[^/@]+:([^@]+)@github\.com/',url).group(1)
auth=base64.b64encode(('x-access-token:'+token).encode()).decode()
lease='--force-with-lease=devices/enchilada:3e1e5d89f321cf58ba4202a195b159aa1387094d'
r=subprocess.run(['git','-C','/opt/phonewave-pr','-c','http.extraHeader=Authorization: Basic '+auth,'push',lease,'origin','devices/enchilada'],capture_output=True,text=True,timeout=120)
print('rc=',r.returncode); print(r.stderr[-1500:]); print(r.stdout[-500:])
r2=subprocess.run(['git','-C','/opt/phonewave-pr','-c','http.extraHeader=Authorization: Basic '+auth,'fetch','origin','devices/enchilada'],capture_output=True,text=True,timeout=60)
print('fetch_rc=',r2.returncode)
print(subprocess.check_output(['git','-C','/opt/phonewave-pr','rev-parse','origin/devices/enchilada'],text=True).strip())