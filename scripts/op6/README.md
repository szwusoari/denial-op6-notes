# tools/op6 — OnePlus 6 (enchilada) / Perpetua helpers

Consolidated from the ad-hoc `out/` scripts that accumulated while porting Denial
(`linux-perpetua`, branch `perpetua/v7.3`) to the OnePlus 6. The old numbered
scripts and `out/legacy/` were deleted in the 2026-12-26 cleanup (see `../../out/README.md`).

| script | runs on | purpose |
|---|---|---|
| `build.sh` | WSL2 distro `DSH` | build `Image dtbs modules` from `/opt/linux-perpetua-7310` (build dir `/opt/build-enchilada7310`), pack the boot image, copy it to `out/artifacts/boot_b-perpetua-new.img` (known-good images are left untouched) |
| `flash.ps1` | Windows (PowerShell) | `fastboot flash boot_b` + `--set-active=b` + reboot, then verify over serial |
| `sc.ps1` | Windows (PowerShell) | type a command file line-by-line into the gadget serial console (VID 0525 / PID A4A7) and dump output |

## Quick start

```powershell
# build (WSL). Defaults: SRC=/opt/linux-perpetua-7310 BUILD=/opt/build-enchilada7310
wsl -d DSH -- bash /mnt/c/Users/szwusoari/Downloads/*/deepseek-harness/default-workspace/tools/op6/build.sh

# put phone in fastboot (from the serial shell)
#   sync; reboot bootloader
# flash + verify
powershell -ExecutionPolicy Bypass -File .\tools\op6\flash.ps1
```

## Boot images / 救砖镜像

`out/artifacts/` 只保留 4 个已验证镜像（sha256 见 `out/artifacts/SHA256SUMS`）：

- `boot_b-perpetua-7310.img` — 当前 7.3.10 #1 运行版
- `boot_b-perpetua-batt1.img` — 7.3.7 #16 最新版
- `boot_b-perpetua-haptic1.img` — **救砖镜像**（多次进高通 CrashDump/EDL 后重刷成功，2026-12-20 16:00 连续两次正常进系统）
- `boot_b-perpetua-mic11.img` — 更早稳定版

自动等 fastboot 刷入救砖镜像：`powershell -ExecutionPolicy Bypass -File .\out\probes\autoflash.ps1`（默认 `out\artifacts\boot_b-perpetua-haptic1.img`）。

## Hard constraints (learned the hard way)

- No `init_boot`/`vendor_boot` partition: the boot image must stay an **Android boot header v0**
  (kernel + ramdisk), never v4/`vendor_boot`. ABL rejects `fastboot boot` of unsigned images
  (`Failed to load/authenticate boot image`), so testing means flashing.
- Boot image must stay well under ~48 MB (48 MB image failed to boot; 26 MB works).
- Modules have to be inside the initramfs: `devices/enchilada` builds with
  `boot.userspace=initramfs` and there is no initrd in userdata.
- 7.3.10 设备配置来自上游 `devices/enchilada/kernel.config`（`build.sh` 用 `/opt/build-enchilada/.config` 作基线 + `olddefconfig`）；旧 `enchilada/patch/kernel.config` 只对应 7.3.7，不要再用它覆盖。
- 设备运行 rootfs 还需要 `/lib/modules/7.3.10`（`make modules_install INSTALL_MOD_PATH=/opt/mod7310`）与 `/lib/firmware/qcom/a630_{sqe.fw,gmu.bin}`（否则 deniald 无桌面）。
- The LDOs of `wcn3990-pmu` need `regulator-always-on` (WiFi/Bluetooth rails are not modelled
  as consumer-supplied); `chosen`/`fdt-handoff` 的本地 bootargs 也保留在 common dtsi。
- `deniald` locks and DPMS-powers-off after inactivity; if the panel stays black, restart the
  session: `systemctl restart denial` (kernel pwrkey path is fine)。
- Android lives on slot A (`boot_a` in `enchilada/backup/`), Linux on slot B; `sda18` held the
  old Nura install and is expandable。切勿刷写/切换 slot A。
