import subprocess, re, json, urllib.request, urllib.error, base64, sys
# Get credential from existing local git config, never print it.
url=subprocess.check_output(['git','-C','/tmp/denial-main','remote','get-url','origin'], text=True).strip()
m=re.match(r'https://([^/@]+)@github\.com/', url)
cred=m.group(1); token=cred.split(':',1)[1] if ':' in cred else cred
def api(path, method='GET', data=None):
    req=urllib.request.Request('https://api.github.com'+path, method=method,
        headers={'Authorization':'Bearer '+token,'Accept':'application/vnd.github+json','User-Agent':'dsh-backup'})
    if data is not None:
        req.data=json.dumps(data).encode(); req.add_header('Content-Type','application/json')
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            b=r.read(); return r.status, json.loads(b) if b else None
    except urllib.error.HTTPError as e:
        b=e.read(); return e.code, json.loads(b) if b else None
fork_url='https://github.com/szwusoari/linux-perpetua.git'
basic=base64.b64encode(('x-access-token:'+token).encode()).decode()
hdr='Authorization: Basic '+basic
def git(args, **kw):
    return subprocess.run(['git','-c','http.extraHeader='+hdr]+args, text=True, capture_output=True, timeout=300, **kw)
# Pre-check fork branch.
r=git(['ls-remote',fork_url,'refs/heads/enchilada-v74'])
print('ls_remote_rc', r.returncode, 'out', r.stdout.strip() or '(none)')
if r.returncode!=0:
    print('ls_remote_err', (r.stderr or '').replace(token,'***')[-500:]); sys.exit(1)
if 'refs/heads/enchilada-v74' not in r.stdout:
    p=git(['-C','/opt/linux-perpetua-740','push',fork_url,'enchilada-v74:enchilada-v74'])
    print('push_rc', p.returncode)
    print((p.stdout+p.stderr).replace(token,'***')[-1200:])
    if p.returncode!=0: sys.exit(1)
else:
    print('branch already exists on fork; skipping push')
# Verify remote branch SHA
r=git(['ls-remote',fork_url,'refs/heads/enchilada-v74']); print('remote_branch:', r.stdout.strip())
local=subprocess.check_output(['git','-C','/opt/linux-perpetua-740','rev-parse','enchilada-v74'],text=True).strip()
print('local_sha', local)
# Create draft PR if absent.
st,prs=api('/repos/denialwm/linux-perpetua/pulls?state=all&head=szwusoari:enchilada-v74&per_page=5')
print('existing_prs_status', st, [p.get('html_url') for p in prs] if isinstance(prs,list) else None)
if isinstance(prs,list) and prs:
    print('PR already exists:', prs[0].get('html_url')); sys.exit(0)
body = """This is a draft RFC, not a request to merge as-is. It ports the local OnePlus 6 (enchilada) delta that we ran on perpetua/v7.3 (7.3.10) onto current perpetua/v7.4, to give it a reviewable home and share test results. Some parts are local hardware workarounds and may need to be split or dropped upstream.

## Testing so far
- Build: aarch64-linux-gnu-gcc 13.3.0; `make O=/opt/build-enchilada740 ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j18 Image dtbs modules` -> 0 errors, 0 warnings.
- Flashed only boot_b on a OnePlus 6 (slot A untouched). Boots to userspace with `7.4.0+ #1 SMP PREEMPT`; systemd `running`, 0 failed system units; `dpu error` count 0 at ~15 minutes uptime over several boots (latest reboot 2026-12-27 13:38 CST).
- Wi-Fi connects; denial, hapticd, dmail, NetworkManager, zram, sshd, PipeWire / pipewire-pulse / wireplumber active. Audio/camera/etc. have not been exhaustively retested on 7.4 yet.
- Longer-term stability has not been established yet. On 7.3.10 the phone previously stopped after ~1 h and ~21 h uptime.

## Changes
1. `sound/soc/codecs/wcd934x.c`: add `.ch_num = 144 + p` / `128 + p` to the SLIM RX/TX channel macros; tolerate an RX mux already in the target DAI list; add AIF1/2/3 CAP -> MCLK/RX_BIAS routes (clock/bias for capture-only use); initialise the rx/tx list heads in probe. The v7.4 TX-port owner logic is kept unchanged.
2. `sound/soc/qcom/sdm845.c`: capture channel-map handling (codec map first, TX7 / SLIM RX fallbacks).
3. `drivers/net/wireless/ath/ath10k/snoc.c`: early `ath10k_hw_power_on()` before `ath10k_qmi_init()`; WCN3990 needs power before WLFW answers.
4. `drivers/power/supply/bq27xxx_battery.c`: report CHARGING while external power is present when the gauge reports FULL.
5. `drivers/power/supply/qcom_smbx.c`: accept INHIBIT_CHARGE_AWAKE.
6. DTS: move bootargs/fdt-handoff into the common OnePlus SDM845 dtsi; drop wcn3990-pmu pinctrl; mark the five WCN3990 PMU LDOs always-on; add lvs1; add battery design energy. v7.4's haptics data, cluster_sleep_0 workaround and qcom,msa-secure-size are retained. The common dtsi changes also affect fajita (untested on 6T here).
7. Not ported: the old local haptics driver (v7.4 has its own) and the old board-level audio-routing override.

## Other observations (possibly separate bugs)
- Every boot emits one warning from `drivers/clk/qcom/gdsc.c:208`: `titan_top_gdsc status stuck at 'off'` (deferred_probe_work_func). `dpu error` itself is 0.
- The last failed 7.3.10 boot after a crash has 447 `dpu error` lines, starting with `DCS EXIT_SLEEP_MODE failed: -110`, `dsi_err_worker: status=2d`, frame-done timeouts and ctl_start timeouts. The long-running 7.3.10 boot that died had no dpu errors before its log stopped, so this looks like failed recovery after the crash rather than the original trigger.
- A boot-time `wcd934x ... SLIM_TX6 PORT is busy` can still appear on some boots.

Draft because this is device-specific WIP and likely needs splitting/review before anything could be merged.
"""
payload={'title':'[RFC] enchilada: carry local 7.3.10 patches onto perpetua/v7.4','head':'szwusoari:enchilada-v74','base':'perpetua/v7.4','body':body,'draft':True}
st,r=api('/repos/denialwm/linux-perpetua/pulls','POST',payload)
print('pr_create_status', st)
if isinstance(r,dict): print('pr_url', r.get('html_url'), 'number', r.get('number'), 'draft', r.get('draft'))
else: print(r)