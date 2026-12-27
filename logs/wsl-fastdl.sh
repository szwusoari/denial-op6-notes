set -e
url='https://github.com/denialwm/droidloom/releases/download/packages/droidloom-image-0.1.0-74-aarch64.pkg.tar.zst'
out=/opt/work/droidloom-image-0.1.0-74-aarch64.pkg.tar.zst
curl -sSL --max-time 300 -o "$out" "$url"
ls -l "$out"
sha256sum "$out"
echo 'expect=86ffe60a89088e2bc72d98cb262ae0b1ea780ed703089603ac0ea366ecfa398d size=69845666'