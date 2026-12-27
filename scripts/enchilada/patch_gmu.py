import re, sys
p = '/opt/linux-perpetua/drivers/gpu/drm/msm/adreno/a6xx_gmu.c'
s = open(p).read()
orig = s

pri_old = """		if (j == pri_count) {
			DRM_DEV_ERROR(dev,
				      "Level %u not found in the RPMh list\\n",
				      level);
			DRM_DEV_ERROR(dev, "Available levels:\\n");
			for (j = 0; j < pri_count; j++)
				DRM_DEV_ERROR(dev, "  %u\\n", pri[j]);

			return -EINVAL;
		}"""
pri_new = """		if (j == pri_count) {
			/*
			 * Some devices (e.g. OnePlus 6 / SDM845) expose fewer
			 * RPMh corners than the generic OPP table asks for.
			 * Clamp to the highest corner the firmware advertises
			 * instead of failing the whole GPU probe.
			 */
			u8 best = 0;

			for (j = 0; j < pri_count; j++)
				if (pri[j] > pri[best])
					best = j;
			pindex = best;
			j = 0;
		}"""

mx_old = """		if (j == count) {
			DRM_DEV_ERROR(dev,
				      "Mx Level %u not found in the RPMh list\\n",
				      level);
			DRM_DEV_ERROR(dev, "Available levels:\\n");
			for (j = 0; j < count; j++)
				DRM_DEV_ERROR(dev, "  %u\\n", mx[j]);

			return -EINVAL;
		}"""
mx_new = """		if (j == count) {
			/* Clamp to the highest MX corner the firmware has. */
			u8 best = 0;

			for (j = 0; j < count; j++)
				if (mx[j] > mx[best])
					best = j;
			index = best;
			j = 0;
		}"""

if pri_old not in s:
    sys.exit('pri block not found')
if mx_old not in s:
    sys.exit('mx block not found')
s = s.replace(pri_old, pri_new, 1).replace(mx_old, mx_new, 1)
open(p, 'w').write(s)
print('patched, size', len(orig), '->', len(s))
print('remaining errors:', s.count('not found in the RPMh list'))
