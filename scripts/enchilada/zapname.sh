#!/bin/bash
cd /opt/linux-perpetua || exit 1
echo "=== zap fw name construction ==="
grep -rn "zap.mbn\|zap_shader\|adreno_zap_shader_load" drivers/gpu/drm/msm/adreno/*.c | head -20
echo "=== a6xx_gpu.c zap section ==="
grep -n "zap" drivers/gpu/drm/msm/adreno/a6xx_gpu.c | head -30
echo "=== a5xx/a6xx name build ==="
grep -n "adreno_dev->name\|soc_model\|compatible" drivers/gpu/drm/msm/adreno/adreno_device.c | head -30
