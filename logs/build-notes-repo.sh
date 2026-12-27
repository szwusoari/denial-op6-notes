set -e
W=$(ls -d /mnt/c/Users/szwusoari/Downloads/*/deepseek-harness/default-workspace | head -1)
STAGE=/opt/denial-op6-notes
# 1) refresh checksums (now includes 740)
cd "$W/out/artifacts"
sha256sum boot_b-perpetua-*.img > SHA256SUMS
echo '=== SHA256SUMS ==='; cat SHA256SUMS
# 2) stage docs repo
rm -rf "$STAGE"
mkdir -p "$STAGE"/{docs,scripts,ucm,logs,patches}
cp "$W/AGENTS.md" "$W/WORKLOG.md" "$STAGE/docs/"
cp "$W/out/README.md" "$STAGE/docs/out-README.md"
cp "$W/enchilada/CHANGES.md" "$STAGE/docs/enchilada-CHANGES.md"
cp -a "$W/out/logs/." "$STAGE/logs/"
cp -a "$W/out/ucm/." "$STAGE/ucm/"
cp -a "$W/out/probes/." "$STAGE/scripts/probes/"
cp -a "$W/tools/op6/." "$STAGE/scripts/op6/"
cp -a "$W/enchilada/scripts/." "$STAGE/scripts/enchilada/"
cp -a "$W/enchilada/initramfs/." "$STAGE/scripts/initramfs/"
cp "$W/out/artifacts/SHA256SUMS" "$STAGE/patches/artifacts-SHA256SUMS.txt"
cp "$W/out/logs/diff-7310.txt" "$STAGE/patches/7310-pristine-vs-local.diff"
cp -a "$W/out/logs/lp-diffs-7310" "$STAGE/patches/7310-local-diffs"
git -C /opt/linux-perpetua-740 format-patch -1 --stdout enchilada-v74 > "$STAGE/patches/linux-perpetua-7.4-enchilada-v74.patch"
cat > "$STAGE/patches/README.md" <<'EOF'
# Patch archive

- `linux-perpetua-7.4-enchilada-v74.patch`: `git format-patch` of the local branch `enchilada-v74` on top of upstream `perpetua/v7.4` (`2d4313f7f7`), commit `4b8df075213a`. Also available as PR https://github.com/denialwm/linux-perpetua/pull/359
- `7310-pristine-vs-local.diff` and `7310-local-diffs/`: the differences between the pristine 7.3.10 source and the locally patched 7.3.10 tree that ran on the phone before the 7.4 port.
- `artifacts-SHA256SUMS.txt`: checksums of the boot images in the GitHub Release `boot-images-20261227`.

The 7.4 branch keeps the v7.4 versions of the haptics driver, the TX-port owner logic (#279), the cluster idle residency workaround (#281), and the ath10k MSA size property (#280). Do not overwrite those with the older 7.3.10 local versions.
EOF
cat > "$STAGE/README.md" <<'EOF'
# OnePlus 6 (enchilada) — Denial / Perpetua local notes (private backup)

Snapshot: 2026-12-27 (Asia/Shanghai). Private convenience backup of the working notes, scripts, UCM file, logs and patches used to run Denial (Arch Linux ARM) on OnePlus 6 (enchilada) with a Perpetua kernel. This is not upstream documentation and is not polished.

## Links
- Upstream kernel: https://github.com/denialwm/linux-perpetua
- Local v7.4 work branch: https://github.com/szwusoari/linux-perpetua/tree/enchilada-v74
- Draft RFC PR for that branch: https://github.com/denialwm/linux-perpetua/pull/359
- Boot images and module archive: https://github.com/szwusoari/denial-op6-notes/releases/tag/boot-images-20261227

## Current state at the snapshot
- Kernel: **7.4.0+ #1**; boot image `boot_b-perpetua-740.img`, sha256 `f138e839342519a2163d7aa6b0c619507b5ceb41945d3f432ed31103f1c36b43` (boot_b only; slot A untouched).
- Source: `/opt/linux-perpetua-740`, branch `enchilada-v74` @ `4b8df0752`, on top of upstream `perpetua/v7.4` @ `2d4313f7f7`.
- Rootfs: Denial 0.7.12 / Arch Linux ARM, `/lib/modules/7.4.0+`; `/lib/modules/7.3.10` kept for rollback to the 7.3.10 image.
- After the 2026-12-27 13:38 reboot: systemd running, 0 failed system units, user failed 0, `dpu error` 0 at 13:52. Wi-Fi works. **Long-term stability has not yet been proven** (on 7.3.10 crashes were seen after ~1 h and ~21 h uptime).
- SSH may come up on a new DHCP address; it was `root@<private-ip>` on 2026-12-27.

## Contents
- `docs/AGENTS.md`: project rules, device facts, historical details (partly historical; the top "当前状态" entry is current).
- `docs/WORKLOG.md`: chronological work log, newest first.
- `docs/out-README.md`, `docs/enchilada-CHANGES.md`: older summaries (historical).
- `scripts/`: initramfs `/init`, build/pack scripts, `tools/op6`, probes and the UCM file.
- `ucm/HiFi.conf`: working OnePlus 6 UCM profile (Speaker / Headphones / Mic).
- `logs/`: raw logs and helper scripts from debugging (may contain device serial numbers, MAC addresses, local IPs — private repository only).
- `patches/`: `enchilada-v74` patch, 7.3.10 local diffs, boot image checksums.

## Restore / usage notes
- Flash only boot_b, e.g. `fastboot flash boot_b boot_b-perpetua-740.img`; never touch slot A.
- For the v7.4 image, the phone rootfs needs `/lib/modules/7.4.0+`. The release asset `mod740.tgz` unpacks with `tar -xzf mod740.tgz -C /lib` and needs `depmod -a 7.4.0+` afterwards. It may also already be installed on the phone.
- Rollback image: `boot_b-perpetua-7310.img` (7.3.10); `/lib/modules/7.3.10` must still be present.
- UCM file on the phone: `/usr/share/alsa/ucm2/Qualcomm/sdm845/HiFi.conf` (attached as `ucm/HiFi.conf`).
- These files are snapshots; check hashes before flashing anything.
EOF
cd "$STAGE"
git init -q -b main
git config user.name szwusoari
git config user.email szwusoari@users.noreply.github.com
git add -A
git commit -q -m 'Backup: OnePlus 6 Denial/Perpetua notes and patches (2026-12-27)'
git log --oneline -1
echo '=== staged size/files ==='; du -sh "$STAGE"; find "$STAGE" -type f | wc -l; find "$STAGE" -type f -size +800k -printf '%s %p\n' | sort -rn | head -5
echo '=== secret-like scan ==='; grep -rIlE 'ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|gho_[A-Za-z0-9]{20,}' "$STAGE" --exclude-dir=.git 2>/dev/null | head -5 || true