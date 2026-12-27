# Patch archive

- `linux-perpetua-7.4-enchilada-v74.patch`: `git format-patch` of the local branch `enchilada-v74` on top of upstream `perpetua/v7.4` (`2d4313f7f7`), commit `4b8df075213a`. Also available as PR https://github.com/denialwm/linux-perpetua/pull/359
- `7310-pristine-vs-local.diff` and `7310-local-diffs/`: the differences between the pristine 7.3.10 source and the locally patched 7.3.10 tree that ran on the phone before the 7.4 port.
- `artifacts-SHA256SUMS.txt`: checksums of the boot images in the GitHub Release `boot-images-20261227`.

The 7.4 branch keeps the v7.4 versions of the haptics driver, the TX-port owner logic (#279), the cluster idle residency workaround (#281), and the ath10k MSA size property (#280). Do not overwrite those with the older 7.3.10 local versions.
