"""Estimate one aerial viewpoint for visual comparison only. Requires SciPy.
Tie points read from sky.png at 800 px wide. Do not reuse the fit to infer scale.
"""
from pathlib import Path
import json
import numpy as np
from scipy.optimize import least_squares
points=np.array([
    # Blender coordinates x,y,h; observed pixel x,y
    [0,-28.82,0,398,378],[-7.6,-28.8,0,363,378],[7.6,-28.8,0,433,378],
    [0,-47.85,.16,395,420],[0,-53.6,.16,394,457],
    [-17.9,-42,0,270,396],[17.9,-42,0,519,398],
    [-62.3,-19.8,19.6,110,258],[62.3,-19.8,19.6,687,257],
    [-62.3,19,20,152,206],[62.3,19,20,651,207],
    [-14,-17,44.88,315,132],[14,-17,44.88,484,132],[0,-20.55,48.5,400,111],
    [-8.8,-27.4,7.7,356,349],[8.8,-27.4,7.7,440,349]])
def residual(t):
    x,y,z,pitch,f=t
    X,Y,Z=(points[:,:3]-[x,y,z]).T
    k=f/(Y*np.cos(pitch)-Z*np.sin(pitch))
    uv=np.stack([400+X*k,800*1279/3840-(Z*np.cos(pitch)+Y*np.sin(pitch))*k],axis=1)
    return (uv-points[:,3:]).ravel()
fit=least_squares(residual,[0,-152,76,.43,620],loss='soft_l1',f_scale=5)
out=dict(source='Thanh Niên, 2024 • P03',width=800,control_points=points.tolist(),
    position=fit.x[:3].tolist(),pitch_rad=fit.x[3],fov_deg=2*np.degrees(np.arctan(400/fit.x[-1])),
    rms_px=np.sqrt(np.mean(fit.fun**2)*2),residuals=fit.fun.reshape(-1,2).round(2).tolist())
Path(__file__).with_name('aerial.json').write_text(json.dumps(out,indent=1,ensure_ascii=False),'utf8')
print('A1 aerial fit, radial RMS in px',out['rms_px'])
