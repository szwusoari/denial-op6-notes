#!/usr/bin/env python3
"""Drop the ECC header from the OnePlus 6 ramoops carveout.

The carveout is pre-filled with data written by another environment, so the
16-byte ECC in every zone header never validates and pstore drops every
record (dmesg: "ramoops: uncorrectable error in header"). Without ECC the
zones re-initialise on the first write, which is what we want here."""
from pathlib import Path

p = Path('/opt/linux-perpetua/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi')
text = p.read_text()
if 'ecc-size' not in text:
    print('already patched (no ecc-size)')
    raise SystemExit(0)
old = '\t\t\tecc-size = <16>;\n'
if old not in text:
    raise SystemExit('ecc-size line not found')
p.write_text(text.replace(old, '', 1))
print('removed ecc-size from', p)
