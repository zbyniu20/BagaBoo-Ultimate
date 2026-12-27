"""Generate the eight original street vehicles as opaque single-surface glTF meshes.
Coordinates in metres, Y up, nose along -Z. UV.x selects the finish in lacquer65.
Run with Python 3 and NumPy. No external model or image dependencies.
"""
from pathlib import Path
import math as m
import numpy as np
import struct,json
from math import sin,cos,pi

gl=dict(asset=dict(version="2.0"),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[])
buf=bytearray()
def pack(data,typ,dtype='<f4'):
    a=np.asarray(data,dtype=dtype)
    gl["bufferViews"].append(dict(buffer=0,byteOffset=len(buf),byteLength=a.nbytes))
    acc=dict(bufferView=len(gl["bufferViews"])-1,componentType=5126 if a.dtype.kind=='f' else 5123,type=typ,count=len(a))
    if typ=='VEC3':
        acc.update(min=a.min(0).tolist(),max=a.max(0).tolist())
    gl["accessors"].append(acc)
    buf.extend(a.tobytes())
    buf.extend(bytes(-len(buf)%4))
    return len(gl["accessors"])-1

P='body'
W='glass'
T='111320'
D='202639'
A='a5c1cf'
L='lamp'
R='rear'
Y='ffad43'
class Builder:
    def __init__(self):
        self.vertices={}
        self.idx=[]
    def face(self,points,c,out):
        pts=np.array(points,dtype=float)
        n=np.cross(pts[1]-pts[0],pts[2]-pts[0])
        if n@out<0:
            pts=pts[::-1]
            n=-n
        n=n/max(np.linalg.norm(n),1e-10)
        tag={P:1,W:2,L:3,R:4}.get(c,0)
        rgb=bytes.fromhex(['', 'ffffff','2c4862','faffdf','ff2132'][tag] if tag else c)
        ids=[]
        for pt in pts:
            key=tuple(pt)+tuple(n.round(5))+tuple((s/255)**2 for s in rgb)+(tag/4,0)
            ids.append(self.vertices.setdefault(key,len(self.vertices)))
        for j in range(1,len(ids)-1):self.idx.extend([ids[0],ids[j],ids[j+1]])
    def box(self,p,size,color,roll=0,pitch=0):
        a,b=cos(roll),sin(roll)
        d,e=cos(pitch),sin(pitch)
        rot=np.array([[a,-b,0],[b*d,a*d,-e],[b*e,a*e,d]])
        for i in range(3):
            for side in (-1,1):
                pts=[]
                for j,k in ((-1,-1),(-1,1),(1,1),(1,-1)):
                    pts.append(rot@(np.roll([side,j,k],i)*size*.5)+p)
                self.face(pts,color,side*rot[:,i])
    def wheel(self,x,y,z,s,r,n):
        def polar(j,a,b):
            return (s*(x+a),y+r*b*cos(j*2*pi/n),z+r*b*sin(j*2*pi/n))
        steps=[(-.18,.05),(-.18,.89),(-.14,1),(.025,1),(.06,.89),(.06,.69),(.062,.625),(.038,.58),(.038,.04)]
        for j in range(n):
            for i,shade in enumerate([T,'191c28','0e101a','252835','161a22',A,'506078','151b26']):
                a,b=steps[i]
                h,k=steps[i+1]
                self.face([polar(j,a,b),polar(j+1,a,b),polar(j+1,h,k),polar(j,h,k)],shade,[s*(b-k),cos((j+.5)*2*pi/n)*(h-a),sin((j+.5)*2*pi/n)*(h-a)])
        for j in range(0,n,3):
            self.face([polar(j,.067,.14),polar(j+.16,.067,.64),polar(j+.71,.067,.64),polar(j+1.4,.067,.14)],'c7ced7',[s,0,0])
        self.face([polar(j,.072,.191) for j in range(0,n,3)],Y,[s,0,0])
    def export(self,name):
        arr=np.array(list(self.vertices))
        assert np.isfinite(arr).all() and len(arr)<65536
        attrs=dict(POSITION=pack(arr[:,:3],'VEC3'),NORMAL=pack(arr[:,3:6],'VEC3'),COLOR_0=pack(arr[:,6:9],'VEC3'),TEXCOORD_0=pack(arr[:,9:],'VEC2'))
        geom=dict(attributes=attrs,indices=pack(self.idx,'SCALAR','<u2'))
        gl["scenes"][0]["nodes"].append(len(gl["nodes"]))
        gl["nodes"].append(dict(name=name,mesh=len(gl['meshes'])))
        gl["meshes"].append(dict(name=name,primitives=[geom]))
        print(name,len(self.idx)//3)
def build(id):
    b=Builder()
    q=b.face
    box=b.box
    sport=id in [1,8]
    truck=id in [3,4,9]
    w=[.84,.878,.855,.844,.849,.855,0,0,.892,.86][id]
    r=.355 if id in [2,4,9] else .307 if sport else .322
    sill=.736 if sport else .94 if truck else .835
    h,wind,top,end,tail={
        0:(1.39,-.96,-.42,.51,1.08),1:(1.193,-1.12,-.352,.24,1.194),
        2:(1.556,-1.069,-.601,1.07,1.29),3:(1.635,-1.3,-1.018,-.22,-.13),
        4:(1.514,-1.143,-.748,-.176,-.114),5:(1.401,-1.04,-.424,.39,.825),
        8:(1.137,-1.15,-.34,.13,.915),9:(1.649,-1.04,-.688,1.024,1.26)
    }[id]
    # At each station the width, rocker and shoulder change independently.
    def ring(z):
        edge=max(0,(abs(z)-1.22)/.32)
        width=w-(.095 if sport else .068)*edge
        height=sill-(.099 if z<0 else .039)*edge+.043*sin(z*1.6)
        return [(0,.18),(.81*width,.18),(.96*width,.269),(width,height-.194),
                (width-.012,height-.077),(.909*width,height-.008),(.71*width,height+.021),(0,height+.035)]
    zs=[-1.54,-1.46,-1.23,-.93,-.62,-.13,.53,.974,1.23,1.446,1.502]
    for s in (-1,1):
        for z,t in zip(zs,zs[1:]):
            a=[(x*s,y,z) for x,y in ring(z)]
            e=[(x*s,y,t) for x,y in ring(t)]
            for j,c in enumerate([T,D,P,P,P,P,P]):
                q([a[j],a[j+1],e[j+1],e[j]],c,[s*(a[j+1][1]-a[j][1]),a[j][0]*s-a[j+1][0]*s,0])
        for z in [zs[0],zs[-1]]:
            q([(x*s,y,z) for x,y in ring(z)],P,[0,0,z])
        for axle in [-.966,.969]:
            b.wheel(w+.014,r,axle,s,r,15)
            def arch(j,radius):
                a=(j/9)*3.54-.198
                return (s*(w+.025),r+sin(a)*radius,axle+cos(a)*radius)
            for i in range(9):
                q([arch(i,r+.004),arch(i+1,r+.004),arch(i+1,r+.055),arch(i,r+.055)],D if truck else '131825',[s,0,0])
        box((s*w,.243,0),(.066,.065,1.283),T)
        box((s*(w+.029),.277,0),(.018,.021,1.253),A if not sport else Y)
        # Tapered cabin. The front and rear screens slope in opposite directions.
        a=.891*w
        f=(.716 if sport else .786)*w
        low=sill-.047
        into=lambda t:np.array([a*s,low,wind+(tail-wind)*t])
        roof=lambda t:np.array([f*s,h,top+(end-top)*t])
        bs=[0,.049,.46,.51,.925,1] if id in [0,2,9] else [0,.063,.87,1]
        for j,(t,u) in enumerate(zip(bs,bs[1:])):
            q([into(t),into(u),roof(u),roof(t)],W if j%2 else D if j==2 else P,[s,.18,0])
        for z,t,o in [(wind,top,-1),(tail,end,1)]:
            q([(0,low,z), (s*a,low,z), (s*f,h,t),(0,h+.033,t)],W,[0,.28,o])
            q([(0,h+.033,t),(s*f,h,t),(s*f*.914,h+.053,t),(0,h+.078,t)],P,[0,0,o])
        q([(0,h+.078,top),(s*f*.914,h+.053,top),(s*f*.914,h+.053,end),(0,h+.078,end)],P if id!=8 else D,[0,1,0])
        q([(s*f,h,top),(s*f*.914,h+.053,top),(s*f*.914,h+.053,end),(s*f,h,end)],P,[s,1,0])
        box((s*(w-.016),sill+.084,wind+.297),(.196,.081,.132),P)
        box((s*(w-.016),sill+.084,wind+.367),(.157,.057,.015),'536a86')
        for z in ([.017,.61] if id in [0,2,9] else [-.27 if truck else .21]):
            box((s*w,sill-.147,z),(.029,.033,.145),A)
        # Lamp bezels, tapered blades and amber running lights.
        y=sill-.246
        box((s*.52,y,-1.55),(.411,.138,.027),T,roll=s*.078)
        for i in range(2 if sport else 3):
            box((s*(.405+.113*i),y+.005,-1.571),(.091,.074,.019),L,roll=.1*s)
        box((s*.532,y-.102,-1.56),(.351,.022,.021),Y)
        box((s*.563,sill-.127,1.517),(.365,.13,.054),T)
        for i in (-1,1):
            box((s*.569,sill-.122+.031*i,1.549),(.317,.026,.021),R)
        box((s*.469,.264,1.518),(.142,.075,.069),A)
        box((s*.469,.264,1.557),(.107,.055,.012),T)
    box((0,sill-.285,-1.558),(.632,.195,.024),T)
    for i in range(-2,3):box((0,sill-.285+.037*i,-1.573),(.594-.031*abs(i),.01,.018),'475067')
    box((0,.273,-1.549),(1.461,.062,.07),T)
    box((0,.393,1.518),(.383,.091,.028),'efdeb8')
    box((0,sill-.261,-1.584),(.086,.086,.02),Y,roll=.785)
    if sport:
        for s in [-1,1]:box((s*.48,sill+.117,1.349),(.048,.25,.135),D)
        box((0,sill+.252,1.35),(1.65,.054,.21),D)
    if id in [2,9]:
        for s in [-1,1]:box((s*.557,h+.09,.167),(.056,.067,1.651),D)
        for z in [-.46,.79]:box((0,h+.136,z),(1.26,.051,.07),A)
    if id==9:
        for i in range(-2,3):box((i*.228,h+.206,-.46),(.146,.111,.086),L)
    if id==3:
        box((0,1.332,.688),(1.596,1.062,1.616),P)
        box((0,1.878,.688),(1.63,.042,1.65),A)
        for s in [-1,1]:
            box((.801*s,1.257,.681),(.034,.401,1.593),D)
            box((.823*s,1.278,.681),(.018,.035,1.57),Y)
            box((s*.356,1.4,1.505),(.65,.622,.017),W)
    if id==4:
        for s in [-1,1]:
            box((s*.404,1.247,.579),(.093,1.72,.124),Y,pitch=.89)
        box((0,1.808,1.22),(.934,.098,.103),D)
        box((0,1.524,1.225),(.061,.57,.072),A)
    if id==5:
        for s in [-1,1]:
            box((s*.972,.419,.01),(.208,.256,2.994),Y)
            box((s*1.08,.41,.01),(.029,.08,2.913),D)
    # Recessed door shut lines, sill lights, racing louvres and the ground contact patch.
    for s in (-1,1):
        for z in ([-.58,.44] if sport else [-.51,.155,.549]):
            q([(s*(w+.006),.31,z),(s*(w+.006),.31,z+.013),
               (s*(w+.006),sill-.102,z+.061),(s*(w+.006),sill-.102,z+.048)],D,[s,0,0])
        box((s*.621,sill-.233,-1.581),(.158,.024,.016),L)
        if sport:
            for j in range(3):
                box((s*w,.359+j*.054,.31+j*.043),(.022,.031,.298),T,pitch=-.12)
        for z in (-.966,.969):
            box((.84*s,.006,z),(.23,.006,.285),T)
    q([(-.902,.004,-1.32),(-.873,.004,1.34),(.873,.004,1.34),(.902,.004,-1.32)],'070914',[0,1,0])
    b.export('Motor'+str(id))
for id in (0,1,2,3,4,5,8,9):build(id)
gl['buffers']=[dict(byteLength=len(buf))]
js=json.dumps(gl,separators=(',',':')).encode()
js+=b' '*(-len(js)%4)
out=Path(__file__).resolve().parents[1]/'game/assets/fleet65.glb'
out.write_bytes(struct.pack('<4sII',b'glTF',2,28+len(js)+len(buf))+struct.pack('<I4s',len(js),b'JSON')+js+struct.pack('<I4s',len(buf),b'BIN\0')+buf)
