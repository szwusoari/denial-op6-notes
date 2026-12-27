# OnePlus 6 (enchilada) → Denial Mobile / linux-perpetua port log

Target: `denialwm/linux-perpetua`, branch `perpetua/v7.3`. Device: OnePlus 6,
8 GB/128 GB, bootloader unlocked, dual boot — Android on slot A, Linux on slot B.
No `init_boot`/`vendor_boot`; the boot image must stay Android boot header **v0**.
ABL refuses `fastboot boot` for unsigned images, so every test is a real flash.

---

## 2026-12-03 → 12-06 — bootstrap

- Investigated the project: `devices/` per-codename configs, `devices/config` merge order
  (`defconfig → mobile.config → qcom.config → sdm845.config → devices/<codename>/kernel.config`),
  build hooks for `boot.img` variants (`android-legacy`, `android-v2`, `android-gki`, `mediatek-lk`),
  `add-device` skill, `fdt-handoff`.
- Boot partition forensics: stock `boot_b` = header v0, kernel gzip Image + appended DTB
  (`oneplus,enchilada` / `qcom,sdm845`), no AVB payload (stale footer only). No `init_boot`.
- Build environment: WSL2 Ubuntu 24.04 imported non-admin (`wsl --import DSH`),
  apt toolchain `gcc-aarch64-linux-gnu` 13.3, `pahole`/`libelf`/`libdw` for BTF.
- Fastboot on Windows 11 needed a driver fix: Zadig/WinUSB plus
  `DeviceInterfaceGUIDs` on `USB\VID_18D1&PID_D00D` = `{fe4a3d0d…}\0{f72fe0d4-cbcb-407d-8814-9ed673d0dd6b}`
  (fastboot enumerates on Google's class GUID).
- Wrote a v0 packer (kernel+DTB+initramfs, no AVB) and a busybox diagnostic initramfs;
  failures on the way: 48 MB boot.img rejected by ABL, `fastboot boot` load/auth errors, one EDL (9008) recovery.
- Kernel reached userspace; serial console arrived as USB CDC-ACM gadget (VID 0525 / PID A4A7) on COM3.

## 2026-12-06 → 12-09 — first full boot

- Root discovery without `mount` in initramfs: used `losetup -o 511705088` on `sda18`
  (GPT layout inside the pmOS partition) to reach the Nura rootfs, then switched to
  installing Denial's `userdata.img` to the userdata partition.
- GPU: `a630_zap.mbn` taken from stock vendor firmware (decompressed `.zst` segments from `sda18`),
  GMU clock clamping patch, `firmware-name` path fix in DTS.
- Touch: `CONFIG_RMI4_F12=y` (Synaptics S3706B, `event1`).
- Fixed a reboot regression: initramfs shipped a firmware tree that shadowed
  `oneplus,enchilada`'s `firmware-name` and made the GPU zap loader fail → Qualcomm CrashDump Mode.
- Result: Denial UI (Flutter) boots, display/touch/GPU/torch/charging indicator work,
  power key + `reboot bootloader` both work from the Linux side.

## 2026-12-09 → 12-12 — peripherals

- **Sensors/QRTR**: ADSP/CDSP/SLPI now boot from initramfs (modules + vendor firmware copied
  from `sda18`), `qrtr-lookup` sees remote services. `steinerd` reaches "sensor core up" but no
  sensor nodes appear — needs a sensor-registry server (hexagonrpcd reverse tunnel); `hexagonrpcd`
  was cross-built but crashes the DSP bring-up so it is parked.
- **Charging**: `bq27xxx` no longer reports `Full` while on USB (binds `Charging`), and
  `qcom_smbx` gained `charge_behaviour` (`inhibit-charge`) for bypass charging.
- **WiFi (ath10k_snoc + WCN3990)**: `regulator-always-on` on the `wcn3990-pmu` LDOs, QRTR +
  in-kernel PDR (`CONFIG_QCOM_PD_MAPPER=y`) so the protection-domain services resolve; chip
  power-on QMI request goes out but the WLAN firmware indication never arrives — open.
- **Audio**: DTS `model` + `audio-routing` for `&sound`; speaker path
  (`QUAT_MI2S_RX Audio Mixer MultiMedia1` + `Speaker`) plays via `speaker-test` (S16_LE/48 kHz).
  Headphone path `SLIMBUS_0_RX` still fails at the DSP (`AFE enable port 0x4000 failed -22`).
- **PR**: `devices/enchilada` (device file, `kernel.config`, DTS DAI links, bootargs/fdt-handoff)
  submitted upstream as `denialwm/linux-perpetua#106` (fix commit included via `git am` on the
  fork branch).

## 2026-12-13 → 12-18 — WiFi and Bluetooth

- **WiFi works**: root cause of the missing WLAN firmware indication was that the WLAN
  firmware runs on the modem (MPSS), not on the AP; `ath10k_snoc` waits for the WLFW QMI
  service from the modem. `qcom_q6v5_mss` was missing from the initramfs, and it also needs
  `reset-qcom-pdc`; it does not auto-boot (`rproc->auto_boot = false`). initramfs now carries
  both modules, loads them, enables `rmtfs.service`/`tqftpserv.service`, installs
  `/usr/local/bin/op6-modem-start` + `op6-modem.service` to `echo start` the MPSS remoteproc
  once rmtfs/tqftpserv are up. Result: `mba.mbn`+`modem.mbn` boot, `ath10k_snoc` downloads
  `wlanmdsp.mbn`, `wlan0` appears, NetworkManager connects (WPA via `nmcli`), DHCP works,
  `curl https://www.baidu.com` → 200. MAC is random (`invalid MAC address; choosing random`).
- **Bluetooth works** (WCN3990 over uart6 / `qcom,wcn3990-bt`): modules `ecc`, `ecdh_generic`,
  `bluetooth`, `btbcm`, `btrtl`, `btqca`, `hci_uart` added to initramfs and loaded in order;
  firmware `crnv21.bin` (qca/OnePlus/enchilada/) and `crbtfw21.tlv` (qca/) ship in the initramfs;
  `bluetooth.service` enabled via init. Result: `hci0`, `bluetoothctl` shows OnePlus 6, scan
  finds nearby devices; controller MAC random.
- Boot image 22,769,664 bytes, sha256 `f271a4c34806497c6aedae0e0e74e4fdfcaafa88a1bb6fe6c1a50a81663f9cbf`;
  initramfs untouched kernel (`Image` 65,870,336 bytes).

## Current state

Works: boot, display (DPMS + brightness), touch, GPU (a630), torch, USB serial console,
USB gadget networking, charging indication, battery bypass control, speaker playback,
WiFi, Bluetooth (scan/HCI), Android slot A untouched, `sda18` free to reuse.

Open: headphone output (WCD934X SLIMBUS), microphone capture, sensors (registry server),
camera (needs `imx519`/`imx376k`/`imx371` drivers + camss DT), occasional
"stays black after inactivity lock" (deniald user-space; `systemctl restart denial` recovers).

## Repo layout (this workspace)

- `enchilada/patch/kernel.config` — device config additions (copy into `devices/enchilada/` before build).
- `enchilada/perpetua-tree/` — snapshot of the patched DTS/device files + generated patch series.
- `enchilada/backup/` — stock `boot_a`, `boot_b`, `dtbo_a`, `dtbo_b`, stock FDT (rollback material), `SHA256SUMS`.
- `enchilada/scripts/` — build/pack helpers (`buildimg.sh`, `mkinitramfs.sh`, `pack_boot.py`, …).
- `tools/op6/` — consolidated `build.sh`, `flash.ps1`, `sc.ps1`, notes.
- `out/` — current image (`artifacts/`), logs, probes; historical scripts in `out/legacy/`.
