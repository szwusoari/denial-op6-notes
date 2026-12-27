url='https://packages.denialwm.org/phone/aarch64/denial-app-phone-2026.12.25.r329-1-aarch64.pkg.tar.zst'
out=/opt/work/denial-app-phone-2026.12.25.r329-1-aarch64.pkg.tar.zst
curl -sSL --max-time 120 -o "$out" "$url"; echo "rc=$?"; ls -l "$out"; sha256sum "$out"
curl -sSL --max-time 60 -o "$out.sig" "$url.sig"; echo "sig_rc=$?"; ls -l "$out.sig" 2>/dev/null