#!/bin/bash
cd /opt/linux-perpetua || exit 1
echo "=== zap_shader_load_mdt ==="
sed -n '25,200p' drivers/gpu/drm/msm/adreno/adreno_gpu.c
echo "=== a630 catalog ==="
grep -n "a630" drivers/gpu/drm/msm/adreno/a6xx_catalog.c | head -20
