# OnePlus 6 (enchilada) — Denial / Perpetua local notes (sanitized public backup)

Snapshot: 2026-12-27 (Asia/Shanghai). Device identifiers have been redacted (see `logs/` entry below). Sanitized public convenience backup of the working notes, scripts, UCM file, logs and patches used to run Denial (Arch Linux ARM) on OnePlus 6 (enchilada) with a Perpetua kernel. This is not upstream documentation and is not polished.

## Links
- Upstream kernel: https://github.com/denialwm/linux-perpetua
- Local v7.4 work branch: https://github.com/szwusoari/linux-perpetua/tree/enchilada-v74
- Draft RFC PR for that branch: https://github.com/denialwm/linux-perpetua/pull/359
- Boot images and module archive: https://github.com/szwusoari/linux-perpetua/releases/tag/enchilada-v74-20261227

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
- `logs/`: debug logs and helper scripts. Device serial numbers, MAC addresses, private IPv4 addresses, link-local IPv6 addresses, SSIDs and the desktop hostname are replaced with placeholders in this public copy; the raw logs stay on the original machine.
- `patches/`: `enchilada-v74` patch, 7.3.10 local diffs, boot image checksums.

## Restore / usage notes
- Flash only boot_b, e.g. `fastboot flash boot_b boot_b-perpetua-740.img`; never touch slot A.
- For the v7.4 image, the phone rootfs needs `/lib/modules/7.4.0+`. The release assets `mod740.tgz` (7.4.0+) and `mod7310.tgz` (7.3.10) unpack with `tar -xzf <file> -C /lib` and need `depmod -a <version>` afterwards. It may also already be installed on the phone.
- Rollback image: `boot_b-perpetua-7310.img` (7.3.10); `/lib/modules/7.3.10` must still be present.
- UCM file on the phone: `/usr/share/alsa/ucm2/Qualcomm/sdm845/HiFi.conf` (attached as `ucm/HiFi.conf`).
- These files are snapshots; check hashes before flashing anything.
