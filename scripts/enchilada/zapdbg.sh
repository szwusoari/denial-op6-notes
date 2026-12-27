#!/bin/bash
cd /opt/linux-perpetua || exit 1
echo "=== message source ==="
grep -rn "initializing firmware" drivers/gpu/drm/msm/ | head
echo "=== a6xx_zap_shader_init ==="
sed -n '1125,1175p' drivers/gpu/drm/msm/adreno/a6xx_gpu.c
echo "=== a630 catalog entry with zapfw ==="
grep -n "a630" -A22 drivers/gpu/drm/msm/adreno/a6xx_catalog.c | sed -n '1,60p'
echo "=== qcom_mdt_get_size / pas init ==="
grep -rn "qcom_mdt_get_size\|qcom_scm_pas_init_image" drivers/firmware/qcom/ | head
