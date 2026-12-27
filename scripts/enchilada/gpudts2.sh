#!/bin/bash
cd /opt/linux-perpetua || exit 1
echo "=== gpu opp table (4960-5020) ==="
sed -n '4960,5020p' arch/arm64/boot/dts/qcom/sdm845.dtsi
echo "=== gpu node 4942-4960 ==="
sed -n '4942,4960p' arch/arm64/boot/dts/qcom/sdm845.dtsi
echo "=== rpmh level macros ==="
grep -rn "RPMH_REGULATOR_LEVEL_TURBO_L1\|RPMH_REGULATOR_LEVEL_TURBO \|RPMH_REGULATOR_LEVEL_NOM \|RPMH_REGULATOR_LEVEL_SVS " include/dt-bindings/regulator/qcom,rpmh-regulator-levels.h
echo "=== a6xx_gmu mx/lvl code ==="
grep -n "not found in the RPMh list" -B12 -A6 drivers/gpu/drm/msm/adreno/a6xx_gmu.c | head -60
