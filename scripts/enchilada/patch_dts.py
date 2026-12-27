#!/usr/bin/env python3
"""Adds the /chosen bootargs and fdt-handoff of the OnePlus 6 to the common
OnePlus 6/6T device tree."""
from pathlib import Path

p = Path('/opt/linux-perpetua/arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi')
text = p.read_text()
anchor = '\t\tstdout-path = "serial0:115200n8";\n'
insert = anchor + '''
		/* The first boot has no USB or serial: messages go to the screen. */
		bootargs = "rdinit=/init console=tty0 panic=0 clk_ignore_unused pd_ignore_unused";

		fdt-handoff {
			/*
			 * The board tree the bootloader passes, captured from the
			 * running device. Its root is the SoC's MTP tree whatever
			 * the board, which the board-id names.
			 */
			stock-compatible = "qcom,sdm845-mtp", "qcom,sdm845";
			keep-initrd;
		};
'''
if 'fdt-handoff' in text:
    print('already patched')
    raise SystemExit(0)
if anchor not in text:
    raise SystemExit('anchor not found')
p.write_text(text.replace(anchor, insert, 1))
print('patched', p)
