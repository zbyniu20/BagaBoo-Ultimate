"""Generate one tileable linear data texture for the station. No source artwork."""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates

r=np.random.default_rng(591031)
side=256
y,x=np.indices((side,side))
def field(scale):
    v=gaussian_filter(r.normal(size=x.shape),scale,mode="wrap")
    return v/v.std()
clamp=lambda f: np.clip(f,0.,1.)
rough=field(.65)*.09+field(2)*.10+field(8)*.13+field(23)*.12
pits=clamp((field(1.6)+.48*field(.6)-1.4)*1.1)
rings=np.sin(2*np.pi*(x*25/side+.36*field(14)+.06*field(3)))
lines=map_coordinates(field((15,.4)),[y,x+2.6*field(16)],mode="grid-wrap")
grain=.46+.14*rings+.12*lines+.07*field((6,1.3))+.48*rough
rust=clamp(.27+rough*1.35+pits*.45+field((14,1.5))*.09)
data=np.stack([.5+rough,grain,rust],axis=2)
Image.fromarray((clamp(data)*255).astype('uint8')).save(Path(__file__).resolve().parents[1]/'game/assets/patina.png')
