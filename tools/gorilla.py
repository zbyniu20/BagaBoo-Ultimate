"""Generate the low-poly gorilla and its pixel atlas. Requires NumPy and Pillow.
No imported character, image or geometry. All dimensions in metres.
"""
from io import BytesIO
from pathlib import Path
import math
import json
import struct
import numpy as np
from PIL import Image

out=Path(__file__).resolve().parents[1]/"game/assets/gorilla.glb"
rng=np.random.default_rng(591108)
def grain(scale):
    return rng.normal(size=(128//scale,128//scale)).repeat(scale,0).repeat(scale,1)
a=grain(4)*.47+grain(2)*.5+grain(1)*.52+grain(8)*.35
pixels=np.zeros((128,128,3))
pixels[:64]=np.array([36,34,41])+a[:64,:,None]*7
pixels[64:112,:]=np.array([181,172,171])+a[64:112,:,None]*12
palette=[[12,10,16],[244,243,235],[7,6,10],[255,255,255],[83,73,81],[142,132,131],[37,30,39],[92,85,89]]
for i,c in enumerate(palette): pixels[112:,i*16:i*16+16]=c
png=BytesIO()
Image.fromarray(np.clip(pixels,1,255).astype('uint8')).save(png,format="PNG",optimize=True)

data=bytearray()
views=[]
access=[]
meshes=[]
nodes=[]
def store(b):
    views.append(dict(buffer=0,byteOffset=len(data),byteLength=len(b)))
    data.extend(b)
    data.extend(bytes(-len(data)%4))
    return len(views)-1

def pack(values,typ):
    vals=np.array(values,dtype='<u2' if typ=="SCALAR" else '<f4')
    row=dict(bufferView=store(vals.tobytes()),componentType=5123 if typ=="SCALAR" else 5126,count=len(vals),type=typ)
    if typ=="VEC3":
        row.update(min=vals.min(axis=0).tolist(),max=vals.max(axis=0).tolist())
    access.append(row)
    return len(access)-1

def unit(v):
    return v/max(1e-10,np.linalg.norm(v))

def uv(kind,u,v):
    if kind=='fur': return ((3+122*u)/128,(3+58*v)/128)
    if kind=='skin': return ((4+72*u)/128,(68+40*v)/128)
    return ((kind*16+8)/128,120/128)

class Part:
    def __init__(self):
        self.pts=[]
        self.tex=[]
        self.tri=[]
        self.n=[]
    def vertex(self,p,t):
        self.pts.append(np.array(p))
        self.tex.append(t)
        self.n.append(np.zeros(3))
        return len(self.pts)-1
    def face(self,a,b,c,outward):
        p,q,r=[self.pts[i] for i in [a,b,c]]
        n=unit(np.cross(q-p,r-p))
        if n@outward<0: b,c,n=c,b,-n
        self.tri.extend([a,b,c])
        for i in [a,b,c]: self.n[i]+=n
    def loft(self,levels,steps=12,area='fur',base=(0,0,0),rot=np.eye(3)):
        # y height, x half-width, depth, offset in z and optionally x
        rings=[]
        for j,(y,w,d,z,*shift) in enumerate(levels):
            ring=[]
            for i in range(steps+1):
                t=math.tau*i/steps
                point=[w*math.sin(t)+(shift or [0])[0],y,d*math.cos(t)+z]
                ring.append(self.vertex(base+rot@point,uv(area,i/steps,j/(len(levels)-1))))
            if j:
                for i in range(steps):
                    t=math.tau*(i+.5)/steps
                    normal=rot@[math.sin(t),0,math.cos(t)]
                    self.face(old[i],old[i+1],ring[i],normal)
                    self.face(ring[i],old[i+1],ring[i+1],normal)
            rings.append(ring)
            old=ring
        for sign,ring in [(-1,rings[0]),(1,rings[-1])]:
            for i in range(1,steps-1):
                self.face(ring[0],ring[i],ring[i+1],rot@[0,sign,0])
        for ring in rings:
            l,r=ring[0],ring[-1]
            self.n[l]=self.n[r]=self.n[l]+self.n[r]
    def panel(self,xy,depth,kind,center=None):
        # Convex fan or a star-shaped polygon around a specified centre.
        def vert(x,y):
            return self.vertex([x,y,depth(x,y)],uv(kind,.5+x*1.95,.5+y*1.46))
        mid=vert(*(np.mean(xy,axis=0) if center is None else center))
        ring=[vert(x,y) for x,y in xy]
        for j in range(len(ring)): self.face(mid,ring[j-1],ring[j],[0,0,-1])
    def oval(self,x,y,w,h,ang,z,kind,n=12):
        c,s=math.cos(ang),math.sin(ang)
        coords=[]
        for i in range(n):
            t=math.tau*i/n
            u,v=w*math.cos(t),h*math.sin(t)
            coords.append((x+c*u-s*v,y+s*u+c*v))
        self.panel(coords,z,kind)
    def finish(self,name):
        att={"POSITION":pack(self.pts,"VEC3"),"NORMAL":pack([unit(n) for n in self.n],"VEC3"),"TEXCOORD_0":pack(self.tex,"VEC2")}
        assert np.isfinite(self.pts).all() and all(np.linalg.norm(n)>.01 for n in self.n)
        meshes.append(dict(name=name,primitives=[dict(attributes=att,indices=pack(self.tri,"SCALAR"),material=0)]))
        return len(meshes)-1

def node(name,mesh,p,**kwargs):
    nodes.append(dict(name=name,mesh=mesh,translation=p,**kwargs))

# Soft curved locks built into each mesh. Tangent across, normal out.
comb=np.random.default_rng(42)
def lock(part,base,tip,n,w,d,scale=1.,sway=0.):
    b=np.array(base)
    t=np.array(tip)
    v=unit(t-b)
    x=unit(np.cross(v,n))
    z=unit(np.cross(x,v))
    base_id=len(part.pts)
    start=comb.uniform(.03,.72)
    r=comb.uniform(.03,.6)
    for j,(p,sz,bulge) in enumerate([(0,.91,0),(.38,.96,.46),(.74,.50,.23),(1.,.025,0)]):
        center=b+(t-b)*p+z*bulge*d+x*sway*math.sin(math.pi*p)
        row=[]
        for i in range(5):
            a=math.tau*i/5
            pt=center+(w*x*math.cos(a)+d*.80*z*math.sin(a))*sz
            pt[1]/=scale
            row.append(part.vertex(pt,(start+i*.048, -1.-p*.75-r)))
        if j:
            for i in range(5):
                a=math.tau*(i-.5)/5
                norm=math.cos(a)*x+math.sin(a)*z
                part.face(last[i-1],row[i],last[i],norm)
                part.face(last[i-1],row[i-1],row[i],norm)
        last=row
    for i in range(1,4):part.face(row[0],row[i],row[i+1],v)

    for i in range(base_id,len(part.pts)):
        part.n[i]=unit(part.n[i])*.57+unit(np.array([z[0],z[1]*scale,z[2]]))*.72

def mantle(part,bands,scale=1.,skip=0):
    for y,rad,offset,l,reach,width,depth,count,phase in bands:
        for i in range(count):
            angle=(i+phase)*math.tau/count
            if math.cos(angle)<skip: continue
            n=np.array([math.sin(angle),0,math.cos(angle)])
            x=np.array([math.cos(angle),0,-math.sin(angle)])
            b=rad*n+[0,y,offset]
            tip=b+n*(reach*comb.uniform(.83,1.16))+x*comb.uniform(-.022,.022)+[0,l*comb.uniform(.82,1.16),0]
            lock(part,b,tip,n,width*comb.uniform(.9,1.14),depth,scale,comb.uniform(-.009,.009))

head=Part()
head.loft([(-.264,.098,.105,.006),(-.222,.159,.155,.019),(-.115,.207,.206,.025),(-.005,.238,.235,.018),(.101,.229,.226,.02),(.186,.187,.178,.033),(.246,.102,.107,.04),(.261,.044,.047,.052)],14)
# Angular brow ridge, sloping pale mask, flat cheek planes.
def brow(x,y): return -.248+.40*abs(x)+.11*abs(y-.03)
def inset(fn,d): return lambda x,y:fn(x,y)-d
mask=[(0,.091),(.099,.132),(.149,.128),(.184,.088),(.188,.031),(.164,-.019),(.092,-.069),(.068,-.077),(0,-.093)]
for border,d,scale in [(0,.001,1.072),('skin',.006,1)]:
    path=[(x*scale,y*scale) for x,y in mask]+[(-x*scale,y*scale) for x,y in reversed(mask[1:-1])]
    head.panel(path,inset(brow,d),border,(0,.02))
for s in [-1,1]:
    head.loft([(-.06,.021,.023,0),(-.018,.046,.039,0),(.046,.039,.037,0),(.067,.016,.02,0)],7,'fur',np.array([s*.22,0,.027]))
    head.oval(s*.238,.006,.02,.039,s*.09,lambda x,y:-.011,4,8)
    for k,w,h,d in [(0,.059,.055,.014),(1,.053,.049,.018),(2,.045,.043,.022)]:
        head.oval(s*(.09 if k!=2 else .088),.027,w,h,.47*s,inset(brow,d),k,14)
    head.oval(s*.088-.012,.046,.0085,.009,.0,inset(brow,.026),3,8)
    head.oval(s*.088+.013,.012,.003,.003,.0,inset(brow,.027),1,6)
    head.panel([(s*x,y) for x,y in [(.022,.058),(.087,.091),(.127,.096),(.151,.079),(.102,.079),(.031,.039)]],inset(brow,.026),0)
head.loft([(-.244,.075,.032,-.199),(-.222,.104,.043,-.208),(-.159,.11,.057,-.211),(-.114,.10,.062,-.218),(-.078,.11,.072,-.213),(-.042,.083,.054,-.212),(-.018,.035,.035,-.207)],10,'skin')
def lip(x,y): return -.287+.22*abs(x)-.19*(y+.107)
for s in [-1,1]:
    head.oval(.036*s,-.079,.024,.009,.34*s,lambda x,y:-.294+.20*abs(x),0,8)
head.panel([(-.083,-.173),(-.042,-.175),(.043,-.175),(.083,-.172),(.042,-.181),(-.042,-.181)],lip,6)
# Retain the B face. Fan short locks away from the face and upwards.
for sign in [-1,1]:
    for x,y,z,tx,ty,tz,w,d in [
        (.150,.130,-.065,.205,.226,-.033,.045,.040),
        (.175,.079,-.069,.245,.178,-.068,.046,.039),
        (.191,.023,-.067,.266,.112,-.071,.043,.039),
        (.188,-.040,-.083,.277,.034,-.094,.046,.040),
        (.167,-.087,-.101,.258,-.032,-.114,.042,.036),
        (.138,-.134,-.116,.229,-.090,-.134,.043,.035),
        (.116,-.169,-.104,.198,-.145,-.113,.036,.031)]:
        lock(head,[sign*x,y,z],[sign*tx,ty,tz],[sign*.48,0,-.87],w,d,sway=.007*sign)
mantle(head,[(.117,.167,.023,.129,.054,.047,.046,16,.22),(.053,.197,.025,.113,.067,.053,.041,16,.63),(-.019,.203,.023,.10,.079,.047,.047,16,.19),(-.092,.182,.026,.097,.072,.054,.039,15,.52),(-.149,.164,.027,.088,.061,.043,.037,14,.62)],skip=-.11)
for x,y,z,tx,ty,tz,w in [
    (-.145,.145,.028,-.200,.254,.082,.043),
    (-.107,.194,.026,-.146,.291,.067,.050),
    (-.054,.211,.018,-.095,.329,.048,.048),
    (.019,.209,.017,.041,.354,.080,.058),
    (.078,.198,.011,.123,.305,.078,.050),
    (.126,.165,.023,.185,.255,.099,.049),
    (-.111,.165,-.078,-.162,.258,-.042,.044),
    (-.063,.181,-.075,-.092,.282,-.043,.05),
    (.004,.191,-.068,-.018,.310,-.022,.052),
    (.062,.19,-.078,.087,.284,-.014,.051),
    (.123,.162,-.069,.164,.243,-.026,.041)]:
    lock(head,[x,y,z],[tx,ty,tz],[0,.44,-.90],w,.048,sway=.007)
node("Head",head.finish("Head"),[0,1.58,0])

chest=Part()
chest.loft([(-.346,.132,.11,.015),(-.302,.204,.163,.02),(-.211,.245,.201,.028),(-.026,.279,.219,.032),(.128,.328,.232,.029),(.211,.312,.207,.04),(.285,.201,.146,.039),(.315,.12,.099,.042)],12)
# A lighter belly patch follows the chest curvature.
rows=[(-.304,.083,-.165),(-.251,.165,-.188),(-.141,.186,-.208),(.063,.205,-.222),(.154,.181,-.219),(.203,.111,-.202)]
for j,(y,w,z) in enumerate(rows):
    row=[chest.vertex((u*w,y,z+.04*u*u),uv('skin',(1+u)/2.,j/(len(rows)-1))) for u in [-1,-.53,0,.53,1]]
    if j:
        for i in range(4):
            chest.face(last[i],row[i],row[i+1],[0,0,-1])
            chest.face(last[i],row[i+1],last[i+1],[0,0,-1])
    last=row
mantle(chest,[(.134,.191,.031,.12,.064,.071,.043,13,.3),(-.011,.194,.032,.123,.058,.068,.04,14,.6),(-.124,.18,.026,.110,.059,.059,.037,14,.3),(-.238,.155,.026,.125,.054,.061,.034,12,.54)],skip=-.49)
node("Chest",chest.finish("Chest"),[0,1.064,.02])

# Rest pose is also usable when the GLB is opened without the game.
upper=Part()
upper.loft([(-.70,.049,.054,0),(-.57,.108,.115,0),(-.30,.14,.136,0),(.18,.139,.138,0),(.49,.117,.118,0),(.65,.053,.054,0)],9)
mantle(upper,[(-.162,.083,0,-.142,.069,.061,.049,9,.2),(-.09,.105,0,-.118,.083,.055,.046,11,.65),(-.002,.115,0,-.111,.076,.056,.046,11,.1),(.083,.108,0,-.103,.072,.057,.044,10,.6),(.175,.089,0,-.093,.065,.045,.041,10,.12)],scale=.48,skip=-2)
u=upper.finish("Upper")
lower=Part()
lower.loft([(-.67,.047,.05,0),(-.51,.106,.102,0),(-.29,.129,.124,0),(.02,.138,.133,.008),(.31,.115,.11,.005),(.49,.085,.082,0),(.57,.059,.059,0)],9)
mantle(lower,[(-.092,.089,.005,-.107,.077,.055,.045,10,.36),(-.002,.11,.006,-.119,.072,.059,.044,11,.85),(.093,.095,.006,-.11,.072,.056,.044,10,.3),(.162,.085,.005,-.087,.06,.044,.036,10,.8)],scale=.48,skip=-2)
l=lower.finish("Forearm")
def orient(a,b):
    v=unit(b-a)
    q=unit(np.array([v[2],0.,-v[0],1+v[1]]))
    return dict(rotation=q.tolist(),scale=[1.,np.linalg.norm(b-a),1.])
for s,side in [(-1,"Left"),(1,"Right")]:
    p=Part()
    p.loft([(-.061,.049,.05,0),(-.038,.086,.084,0),(.017,.095,.086,0),(.055,.058,.056,0)],8)
    for i in range(3):
        length=[.122,.145,.116][i]
        x=(i-1)*.054
        p.loft([(-length,.018,.018,.014),(-length*.82,.026,.027,.014),(-.023,.033,.031,0),(.028,.026,.024,0)],6,'fur',np.array([x,0,-.069]),np.array([[1,0,0],[0,.36,-.933],[0,.933,.36]]))
    p.loft([(-.099,.02,.02,0),(-.072,.029,.032,0),(-.012,.04,.034,0),(.01,.025,.02,0)],6,'fur',np.array([-s*.069,-.01,-.014]),np.array([[.66,.75*s,0],[-.75*s,.66,0],[0,0,1]]))
    hand=p.finish("Hand"+side)
    a=np.array([s*.303,1.243,.025])
    b=np.array([s*.506,.792,.037])
    c=np.array([s*.573,.32,-.075])
    node("Upper"+side,u,((a+b)*.5).tolist(),**orient(a,b))
    node("Forearm"+side,l,((b+c)*.5).tolist(),**orient(b,c))
    node("Hand"+side,hand,c.tolist(),rotation=[-.42,0,0,math.sqrt(1-.42**2)])
image=store(png.getvalue())
gltf=dict(asset=dict(version="2.0",generator="BagaBoo Ultimate 3.2"),scene=0,
          scenes=[dict(nodes=list(range(len(nodes))))],nodes=nodes,meshes=meshes,
          bufferViews=views,accessors=access,buffers=[dict(byteLength=len(data))],
          images=[dict(name="gorilla_atlas",bufferView=image,mimeType="image/png")],
          textures=[dict(source=0,sampler=0)],samplers=[dict(magFilter=9728,minFilter=9984)],
          materials=[dict(name="Charcoal",pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicFactor=0,roughnessFactor=1))])
js=json.dumps(gltf,separators=(',',':')).encode()
js+=b' '*(-len(js)%4)
out.write_bytes(struct.pack('<4sIIII',b'glTF',2,28+len(js)+len(data),len(js),0x4e4f534a)+js+struct.pack('<II',len(data),0x004e4942)+data)
print(out.name,out.stat().st_size,"bytes",sum(access[meshes[n['mesh']]['primitives'][0]['indices']]['count']//3 for n in nodes),"triangles")
