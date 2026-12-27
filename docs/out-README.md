# out/ — OnePlus 6 (enchilada) boot images / 回滚镜像

清理日期：2026-12-26。`out/` 从 676 MB 精简到 89 MB，只保留实测可用/回滚必须的镜像与少量工具。
原始设备备份（stock `boot_a/boot_b`、`dtbo_a/boot_b`、FDT、iomem）在 `../enchilada/backup/`，不要动。

## artifacts/ — 保留的 4 个启动镜像（sha256 见 `artifacts/SHA256SUMS`）

| 镜像 | 内核 / 版本 | sha256 | 用途 |
|---|---|---|---|
| `boot_b-perpetua-7310.img` | Linux 7.3.10 #1 | `7dad42c4…aab027c` | **当前运行版**（2026-12-25 验证：相机/麦克风/振动/NFC/WiFi/GPU/Denial/Droidloom 正常，dmesg 无 DPU 报错） |
| `boot_b-perpetua-batt1.img` | Linux 7.3.7 #16 | `154fe20d…e874c` | 7.3.7 最新已验证版（7.3.10 出问题时的回滚） |
| `boot_b-perpetua-haptic1.img` | Linux 7.3.7 #15 | `80cb6b0a…9fab` | **救砖镜像**：多次进高通 CrashDump/EDL 之后，重刷它成功进入系统并连续两次重启正常（2026-12-20 16:00） |
| `boot_b-perpetua-mic11.img` | Linux 7.3.7 | `e811c99c…7d6f60` | 更早的稳定版（麦克风修复、无相机/LMH/振动） |

刷机（设备已在系统里）：

```sh
# 先 scp 到设备 /tmp/boot.img，然后：
dd if=/tmp/boot.img of=/dev/disk/by-partlabel/boot_b bs=1M conv=fsync
sync; systemctl reboot
```

或 fastboot（设备在 bootloader）：`fastboot flash boot_b <img>` + `fastboot --set-active=b`（严禁操作 slot A / boot_a）。
若进了高通 CrashDump/EDL（9008）或直接进了 LineageOS：长按电源+音量下进 bootloader 再 fastboot 刷 `haptic1`；
需要自动等待 fastboot 并刷入可用 `probes/autoflash.ps1`（默认刷 haptic1 救砖镜像，之后等 SSH 恢复）。

## 其他保留内容

- `ucm/HiFi.conf` — 设备现行 UCM（Speaker hw:0,0 / Headphones hw:0,4 / Mic hw:0,2，sha256 `246843a8…373bdf`），与 PR #89 `services/audio/ucm` 一致。
- `probes/autoflash.ps1` — 重启后自动等 fastboot、刷 `boot_b`、等 SSH（默认救砖镜像）。
- `probes/pw-pulse-linear-volume.patch`、`probes/curl-user-agent.c` — PipeWire 线性音量补丁（源码在设备 `/root/pwbuild/pipewire-1.6.12`）、Packages 下载用 UA 补丁源码。
- `logs/serial-haptic1.log`、`logs/serial_boot.log` — 救砖/启动问题期间的串口日志。

## 2026-12-26 清理删除的内容

- 58 个过期/试验镜像（`binned`、`cam`、`cpufreq`、`bootopt`/`bootopt2`、`mic*` 中途版、`micdbg`、`miciso`、`sync1..3` 等，以及旧 `artifacts/` 中的 `boot_b-perpetua.img`、`boot_b-rework.img`、`boot_b-perpetua-binned.img`）。
- `out/` 根目录约 100 个一次性排查脚本、命令文件、相机测试截图/PPM（`camprobe*`、`cmds-*`、`dpu_*`、`audit*`、`*.jpg/png/ppm` 等）。
- `out/legacy/`（早期 bring-up 的 431 个临时脚本/日志）、`out/pr106/`（已合并的 PR 准备文件）、`out/pw/`（braun PR 旧 diff）、`out/phonewave/`（旧 README/device.toml 副本，PR 分支为准）。
- `out/logs/` 其余 92 个旧 WiFi/相机/排查日志、`out/probes/` 其余 700 个旧排查脚本（含 rework/、wcd934x/sdm845 源码副本）。
- `enchilada/perpetua-tree/`（12-06 的旧内核设备树快照）、`enchilada/initramfs/init.bak-20261219-before-bootopt`。
- 工作区根：两个下载失败产生的 404 HTML 文件 `droidloom-*.pkg.tar.zst`、过期 `CHANGES.md`（以 `enchilada/CHANGES.md` 为准）、`pr/`（旧 WIP 提交草稿）、`env/`（早期 rootfs/sensor 源码压缩包）。
- 未动：`enchilada/backup/`（原机分区备份）、`enchilada/scripts/`（构建脚本）、`tools/op6/`、与本项目无关的 Zig/实验报告/`.zig-cache`/`doomzig` 等。

构建：`tools/op6/build.sh`（默认 `/opt/linux-perpetua-7310` + `/opt/build-enchilada7310`，输出 `out/artifacts/boot_b-perpetua-new.img`）。
