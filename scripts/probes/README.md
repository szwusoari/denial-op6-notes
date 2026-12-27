# out/probes — 仅保留仍在用的工具

2026-12-26 清理后只剩 4 个文件：

- `autoflash.ps1` — 重启后自动等 fastboot、刷入 `boot_b`（默认 `out\artifacts\boot_b-perpetua-haptic1.img` 救砖镜像）、再等 SSH 恢复；日志写 `out/logs/autoflash.log`。
- `pw-pulse-linear-volume.patch` — PipeWire 1.6.12 pulse-server 线性音量补丁（源码在设备 `/root/pwbuild/pipewire-1.6.12`；原模块备份 `/root/backup-pipewire/`）。
- `curl-user-agent.c` / `curl-user-agent.so` — “软件包”应用下载用 UA 补丁源码与已编译库（设备 `/usr/local/lib/denial-packages/curl-user-agent.so`）。
