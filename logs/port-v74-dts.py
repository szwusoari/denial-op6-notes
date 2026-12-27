from pathlib import Path
R=Path('/opt/linux-perpetua-740')
def rep(path, old, new, count=1):
    p=R/path; t=p.read_text(); n=t.count(old)
    if n!=count: raise SystemExit(f'{path}: expected {count} got {n}: {old[:90]!r}')
    p.write_text(t.replace(old,new)); print('patched',path)

c='arch/arm64/boot/dts/qcom/sdm845-oneplus-common.dtsi'
e='arch/arm64/boot/dts/qcom/sdm845-oneplus-enchilada.dts'

# chosen bootargs + fdt-handoff in common (moved from enchilada as in old working 7.3.10)
rep(c,
 '\t\tstdout-path = "serial0:115200n8";\n\n\t\tframebuffer: framebuffer {',
 '\t\tstdout-path = "serial0:115200n8";\n\n\t\t/* The first boot has no USB or serial: messages go to the screen. */\n\t\tbootargs = "rdinit=/init console=tty0 panic=0 clk_ignore_unused pd_ignore_unused";\n\n\t\tfdt-handoff {\n\t\t\t/*\n\t\t\t * The board tree the bootloader passes, captured from the\n\t\t\t * running device. Its root is the SoC\'s MTP tree whatever\n\t\t\t * the board, which the board-id names.\n\t\t\t */\n\t\t\tstock-compatible = "qcom,sdm845-mtp", "qcom,sdm845";\n\t\t\tkeep-initrd;\n\t\t};\n\n\t\tframebuffer: framebuffer {')

# wcn3990: drop sw_ctrl pinctrl (as old working tree)
rep(c,
 '\twcn3990-pmu {\n\t\tcompatible = "qcom,wcn3990-pmu";\n\n\t\tpinctrl-0 = <&sw_ctrl_default>;\n\t\tpinctrl-names = "default";\n\n\t\tvddio-supply = <&vreg_s4a_1p8>;',
 '\twcn3990-pmu {\n\t\tcompatible = "qcom,wcn3990-pmu";\n\n\t\tvddio-supply = <&vreg_s4a_1p8>;')
for n in ('io','xo','rf','ch0','ch1'):
    rep(c, f'\t\t\tregulator-name = "vreg_pmu_{n}";\n\t\t\t}};', f'\t\t\tregulator-name = "vreg_pmu_{n}";\n\t\t\tregulator-always-on;\n\t\t\t}};')

# lvs1 supply (old working tree)
rep(c,
 '\t\tvreg_l28a_3p0: ldo28 {\n\t\t\tregulator-min-microvolt = <2856000>;\n\t\t\tregulator-max-microvolt = <3008000>;\n\t\t\tregulator-initial-mode = <RPMH_REGULATOR_MODE_HPM>;\n\t\t};\n\t};',
 '\t\tvreg_l28a_3p0: ldo28 {\n\t\t\tregulator-min-microvolt = <2856000>;\n\t\t\tregulator-max-microvolt = <3008000>;\n\t\t\tregulator-initial-mode = <RPMH_REGULATOR_MODE_HPM>;\n\t\t};\n\n\t\tvreg_lvs1_1p8: lvs1 {\n\t\t\tregulator-min-microvolt = <1800000>;\n\t\t\tregulator-max-microvolt = <1800000>;\n\t\t};\n\t};')

# enchilada: drop its chosen block (common now has it), add battery design energy
rep(e,
 '\n\tchosen {\n\t\t/* The first boot has no USB or serial: messages go to the screen. */\n\t\tbootargs = "rdinit=/init console=tty0 panic=0 clk_ignore_unused pd_ignore_unused";\n\n\t\tfdt-handoff {\n\t\t\t/*\n\t\t\t * The bootloader passes its own MTP based tree whatever the\n\t\t\t * board. Its command line names the board, so match on that.\n\t\t\t */\n\t\t\tstock-compatible = "qcom,sdm845-mtp", "qcom,sdm845";\n\t\t\tstock-bootargs = "androidboot.project_codename=enchilada";\n\t\t\tkeep-initrd;\n\t\t};\n\t};\n',
 '')
rep(e,
 '\t\tcharge-full-design-microamp-hours = <3300000>;\n\t\tvoltage-min-design-microvolt = <3400000>;',
 '\t\tcharge-full-design-microamp-hours = <3300000>;\n\t\tenergy-full-design-microwatt-hours = <12700000>;\n\t\tvoltage-min-design-microvolt = <3400000>;')
print('dts patches done')