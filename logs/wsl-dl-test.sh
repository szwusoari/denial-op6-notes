url='https://github.com/denialwm/droidloom/releases/download/packages/droidloom-image-0.1.0-74-aarch64.pkg.tar.zst'
curl -sSIL --max-time 30 "$url" -o /dev/null -w 'final=%{url_effective}\ncode=%{http_code} size=%{size_download} time=%{time_total}\n'
curl -sSL --max-time 30 -r 0-2097151 -o /tmp/dl-speed.bin "$url" -w 'range_code=%{http_code} range_bytes=%{size_download} speed_Bps=%{speed_download} time=%{time_total}\n'
ls -l /tmp/dl-speed.bin