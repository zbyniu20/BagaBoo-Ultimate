"""Rebuild the original one-surface prop library: blender -b -t 3 -P tools/forge64.py.
Coordinates in metres, +Y up, +Z towards viewer, pivot at the item centre.
"""
import bpy,bmesh,math,random
from mathutils import Vector as V, Euler
from pathlib import Path
from math import sin,cos,pi,tau
bpy.ops.wm.read_factory_settings(use_empty=True)
out=Path(__file__).resolve().parents[1]/'game/assets/props64.glb'
S=bpy.context.scene
iron='203249'; navy='101629'; brass='bd7843'; gold='ffc86b'; glass='4c9fa1'; glow='ffe5a0'
red='a73a46'; pink='e36561'; ivory='dfc59a'; wood='692f2d'; green='245345'; jade='54ecc7'
verts=[]; faces=[]; colors=[]
def add(pts,polys,c,offset=(0,0,0),e=(0,0,0)):
    base=len(verts); rot=Euler(e).to_matrix()
    for i,p in enumerate(pts):
        q=V(offset)+rot@V(p)
        verts.append((q.x,-q.z,q.y))
        k=min(1.09,.86+.22*q.y+.13*q.z+.025*sin(i*.36))
        colors.append(tuple((min(1,x/255*k))**2.2 for x in bytes.fromhex(c))+(1.,))
    faces.extend(tuple(base+i for i in f) for f in polys)
def lathe(p,profile,c,n=12,e=(0,0,0)):
    # Radius, height, optional depth ratio and lateral drift.
    pts=[]; polys=[]
    for j,(r,h,*rest) in enumerate(profile):
        for i in range(n):
            t=tau*i/n
            pts.append((r*cos(t)+(rest[1] if len(rest)>1 else 0),h,r*sin(t)*(rest[0] if rest else 1)))
            if j:
                a=(j-1)*n+i;b=(j-1)*n+(i+1)%n
                polys.append((a,a+n,b+n,b))
    polys.extend([tuple(range(n)),tuple(range(len(pts)-1,len(pts)-n-1,-1))])
    add(pts,polys,c,p,e)
def drop(p,r,h,c,z=1,n=10,e=(0,0,0)):
    lathe(p,[(.48*r,-.47*h,z),(.91*r,-.234*h,z),(r,.048*h,z),(.79*r,.33*h,z),(.34*r,.49*h,z)],c,n,e)
def cyl(p,r,h,c,n=12,e=(0,0,0)):
    lathe(p,[(r,-h/2),(r,h/2)],c,n,e)
def disk(x,y,z,r,c,h=.045,n=16):
    cyl((x,y,z),r,h,c,n,(pi/2,0,0))
def box(p,d,c,e=(0,0,0),cut=0):
    x,y,z=[t*.5 for t in d]; f=min(cut,x*.8,y*.8)
    base=[(-x,-y),(x,-y),(x,y),(-x,y)] if f==0 else [(-x+f,-y),(x-f,-y),(x,-y+f),(x,y-f),(x-f,y),(-x+f,y),(-x,y-f),(-x,-y+f)]
    n=len(base)
    add([(a,b,h) for h in [-z,z] for a,b in base],[tuple(reversed(range(n))),tuple(range(n,n*2))]+[(i,(i+1)%n,n+(i+1)%n,n+i) for i in range(n)],c,p,e)
def wire(p,q,r,c,n=5):
    u,v=V(p),V(q)
    cyl((u+v)*.5,r,(u-v).length,c,n,V((0,1,0)).rotation_difference((u-v).normalized()).to_euler())
def finish(name,soft=False):
    m=bpy.data.meshes.new(name)
    m.from_pydata(verts,[],faces)
    m.validate(); m.update()
    bm=bmesh.new();bm.from_mesh(m);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(m);bm.free()
    col=m.color_attributes.new(name='COLOR_0',type='FLOAT_COLOR',domain='POINT')
    for el,c in zip(col.data,colors):el.color=c
    for p in m.polygons:p.use_smooth=soft and len(p.vertices)==4 and abs(p.normal.z)<.94
    ob=bpy.data.objects.new(name,m);S.collection.objects.link(ob)
    verts.clear();faces.clear();colors.clear()
def lamp():
    lathe((0,0,0),[(.11,-.36),(.24,-.26),(.208,-.2),(.215,.15),(.232,.211),(.175,.251)],glow)
    lathe((0,0,0),[(.257,.16),(.289,.203),(.221,.254),(.078,.39),(.09,.43)],iron)
    for h,r in [(.42,.083),(.205,.296),(-.21,.249),(-.295,.222)]:cyl((0,h,0),r,.034,brass)
    lathe((0,0,0),[(.085,-.412),(.224,-.291),(.249,-.226)],iron)
    for i in range(6):cyl((.22*cos(i*pi/3),0,.22*sin(i*pi/3)),.016,.428,iron,5)
    drop((0,-.418,0),.059,.12,gold,n=6)
lamp();finish('Lantern')
# Enamel chronometer with raised indices and a recessed dial.
for r,z,c in [(.477,0,brass),(.43,.043,iron),(.4,.083,ivory),(.315,.12,navy)]: disk(0,0,z,r,c,.06,28)
for i in range(24):
    t=i*pi/12
    box((.354*sin(t),.354*cos(t),.127),(.027,.076 if i%2==0 else .03,.025),wood,(0,0,-t))
for a,l in [(.84,.24),(-1.5,.18)]:
    box((.42*l*sin(a),.42*l*cos(a),.186),(.036,l,.034),gold,(0,0,-a))
disk(0,0,.217,.063,pink)
finish('Chronos')
# Wall horn, rolled bell and internal cone.
lathe((0,0,0),[(.11,-.25),(.125,-.065),(.167,.06),(.274,.189),(.412,.27),(.429,.308),(.394,.329),(.235,.204),(.145,.091)],brass,18,(pi/2,0,0))
disk(0,0,.105,.169,navy)
drop((0,0,.154),.088,.173,iron)
for i in range(3):disk(0,0,-.255+.06*i,.158,iron,.033)
finish('Horn')
# Insulated telegraph device
box((0,-.304,0),(.86,.21,.36),wood,cut=.056)
for j in range(3):
    x=(j-1)*.269; offset=.12 if j==1 else 0
    cyl((x,.035,0),.051,.66,brass,7)
    for i in range(4):lathe((x,-.095+.09*i+offset,0),[(.118,-.023),(.117,.006),(.069,.034)],ivory,8)
    drop((x,.297+offset,0),.076,.164,jade,n=7)
finish('Coil')
# Four-bladed metal valve and fluted pressure tube
disk(0,0,0,.411,iron,.19)
disk(0,0,.095,.361,navy)
for i in range(8):
    a=tau*i/8
    box((.174*sin(a),.174*cos(a),.136),(.072,.35,.05),brass,(0,0,-a))
    box((.403*sin(a),.403*cos(a),.177),(.345,.081,.09),red,(0,0,-a))
    disk(.363*sin(a),.363*cos(a),.227,.023,ivory,.027,6)
disk(0,0,.188,.128,red,.09,8); disk(0,0,.24,.085,gold,.06,6);finish('Valve')
# Folded matte leaves with veins and amber fruit
lathe((0,0,0),[(.06,-.4),(.205,-.32),(.303,-.114),(.287,.134),(.166,.252),(.137,.32)],'e47a28',14)
for i in range(8):
    t=i*pi/4
    wire((.299*cos(t),-.12,.299*sin(t)),(.28*cos(t),.14,.28*sin(t)),.014,gold)
wire((0,.24,0),(.046,.45,.036),.037,wood)
for s in [-1,1]:
    drop((s*.19,.314,.03),.215,.146,green if s>0 else '64804a',.61,8,(.33,0,s*.33))
finish('Pear',True)
random.seed(64)
for j in range(13):
    a=j*2.39; h=random.uniform(-.6,.47)
    drop((.258*cos(a),.31*sin(a*3),.253*sin(a)),.28,.219,['247254','496431','1c4438','6b8741'][j%4],.46,6,(.25,a,h))
finish('Leaves',True)
# Curved Venetian mask, sunken eyes, filigree.
lathe((0,0,0),[(.104,-.46,.49),(.213,-.31,.72),(.307,-.077,.64),(.32,.204,.65),(.228,.306,.7),(.108,.34,.7)],ivory,16)
for s in [-1,1]:
    for j in range(3):
        lathe((s*(.12+j*.111),.272-j*.046,0),[(.091,-.15,.42),(.089,.017,.56),(.008,.265-j*.047,.6)],brass if j%2 else red,6,(0,0,-s*(.21+.46*j)))
    drop((s*.143,.073,.189),.133,.121,navy,.38,10,(0,0,s*.23))
    box((s*.153,.17,.204),(.222,.027,.039),wood,(0,0,s*.31))
    for j in range(3):disk(s*(.154+j*.038),-.029-j*.048,.185,.021,brass,.019,6)
lathe((0,-.03,.185),[(.063,-.09),(.046,.047),(.017,.168)],ivory,6)
drop((0,-.227,.145),.069,.095,red,.47,8)
disk(0,.262,.19,.05,gold)
finish('Masque',True)
# Opening codex
for s in [-1,1]:
    a=-s*.195
    box((s*.231,-.004,0),(.485,.745,.111),wood,(0,a,0),.028)
    box((s*.231,0,.079),(.437,.685,.084),ivory,(0,a,0),.046)
    for i in range(6):
        box((s*.207,.13-i*.067,.134),(.294 if i%3 else .184,.014,.013),'785542',(0,a,0))
    box((s*.218,.227,.146),(.101,.078,.024),red,(0,a,.74))
cyl((0,0,.055),.043,.76,brass,8)
box((.323,-.268,.163),(.043,.33,.027),red,(0,0,-.13))
finish('Codex')
# Spool of copper wire
for s in [-1,1]:cyl((0,s*.312,0),.357,.067,wood)
for i in range(10):cyl((0,-.253+.056*i,0),.268,.053,red if i%3 else brass,10)
cyl((0,0,0),.077,.806,brass,8);finish('Spool')
# Brass bell
lathe((0,0,0),[(.371,-.259),(.382,-.224),(.291,-.139),(.201,.217),(.119,.29),(.046,.306)],brass,18)
for h,r in [(-.22,.39),(-.14,.312),(.138,.236),(.29,.133)]:cyl((0,h,0),r,.035,gold,16)
drop((0,-.319,0),.103,.21,iron,n=8)
cyl((0,.356,0),.058,.111,iron,8)
finish('Bell')
# Marquee emblem and painted pinwheel
for j in range(10):
    t=j*tau/10
    box((.238*sin(t),.238*cos(t),0),(.121,.406,.076),red if j%2 else ivory,(0,0,-t),.043)
    disk(.389*sin(t),.389*cos(t),.061,.035,glow,.038,6)
disk(0,0,.09,.157,brass)
disk(0,0,.12,.099,navy)
finish('Rosette')
for s in [-1,1]:
    disk(s*.232,.133,0,.224,ivory,.107)
    for i in range(5):disk(s*.232+.134*sin(i*tau/5),.133+.134*cos(i*tau/5),.061,.055,navy,.022,8)
    disk(s*.232,.133,.089,.04,brass)
box((0,-.194,-.04),(.673,.32,.294),iron,cut=.039)
box((0,-.194,.118),(.54,.137,.03),brass)
for i in range(7):box((.064*(i-3),-.198,.14),(.032,.077,.022),navy)
finish('Reel')
for i in range(7):
    x=(i-3)*.125; h=.42+.41*cos(i*.53)**2
    cyl((x,-.41+h*.5,0),.057,h,brass,8)
    cyl((x,-.41+h,0),.067,.044,ivory,8)
    box((x,-.49+h,.055),(.069,.049,.015),navy)
box((0,-.32,0),(.95,.127,.218),wood,cut=.031)
finish('Pipes')
# Domed diving helmet
drop((0,.04,0),.363,.793,brass,1,14)
lathe((0,-.302,0),[(.47,-.102,.7),(.432,-.024,.8),(.24,.125,.79)],iron)
for i,c in enumerate([iron,gold,'103d51']):disk(0,.052,.245+.056*i,.295-i*.043,c,.084)
for i in range(-1,2):
    box((0,.05+.103*i,.41),(.42-.063*abs(i),.022,.028),brass)
    box((.103*i,.05,.41),(.022,.42-.063*abs(i),.028),brass)
for s in [-1,1]:cyl((s*.365,.03,0),.12,.112,brass,10,(0,0,pi/2))
finish('Diver',True)
box((0,0,0),(.729,.79,.43),wood,cut=.066)
for s in [-1,1]:
    box((.21*s,0,0),(.092,.817,.456),brass)
    box((0,.243*s,.226),(.726,.047,.021),iron)
box((0,0,.249),(.24,.243,.07),ivory,(0,0,.785))
disk(0,0,.311,.082,red)
finish('Parcel')
for s in [-1,1]:
    box((.272*s,0,0),(.074,.86,.126),brass)
    box((0,s*.396,0),(.54,.065,.122),ivory)
    lathe((0,.166*s,0),[(.025,-.157),(.223,.144),(.191,.196)],'488da0',10,(0 if s==1 else pi,0,0))
    lathe((0,.166*s,.041),[(.017,-.134),(.152,.091)],gold,8,(0 if s==1 else pi,0,0))
finish('Sand')
# Painted enamel compass rose
disk(0,0,0,.444,brass,.078,24)
disk(0,0,.042,.402,navy,.048,24)
for i in range(8):
    t=tau*i/8
    lathe((.196*sin(t),.196*cos(t),.097),[(.074,-.162),(.007,.187 if i%2==0 else .11)],ivory if i%2 else jade,4,(0,0,-t))
disk(0,0,.129,.072,pink)
finish('Compass')
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',export_materials='NONE',export_vertex_color='ACTIVE',export_active_vertex_color_when_no_material=True,export_yup=True)
print('WROTE',out,len(S.objects))
