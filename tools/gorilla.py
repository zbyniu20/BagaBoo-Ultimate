"""Build the three original Radio Operator meshes. Python 3 + NumPy.
Lengths in metres, front = -Z. Colours and ambient shading are baked into
opaque vertices. UV.x is a fur mask for the optional in-game team tint.
Each rigid part is a single surface including its wearables.
"""
from pathlib import Path
from functools import lru_cache
import math
import json
import struct
import numpy as np

OUT=Path(__file__).resolve().parents[1]/"game/assets"
X,Y,Z=np.eye(3)
F=-Z
TAU=math.tau
V=lambda *p:np.array(p,dtype=float)
def unit(v):
    return v/max(1e-10,np.linalg.norm(v))

@lru_cache(None)
def rgb(code):
    return np.array(list(bytes.fromhex(code)),float)/255

def linear(c):
    return np.where(c<.04045,c/12.92,((c+.055)/1.055)**2.4)

INK='1d131c'
HIDE='764d46'
BRONZE='d69654'
GOLD='ffbf50'
STEEL='315569'
DARK='192b3a'
FUR='a34a2b'
RUST='cd6334'
ROOT='622b25'

class Part:
    def __init__(self):
        self.p=[]
        self.trim=0
        self.t=[]
        self.c=[]
        self.n=[]
        self.f=[]
    def vertex(self,p,c,fur):
        self.p.append(np.array(p,dtype=float))
        self.n.append(np.zeros(3))
        self.t.append((float(fur),self.trim/4.))
        self.c.append(linear(np.clip(c,0,1)))
        return len(self.p)-1
    def face(self,a,b,c,guide):
        p,q,r=(self.p[i] for i in (a,b,c))
        normal=unit(np.cross(q-p,r-p))
        assert np.linalg.norm(normal)>.9
        if normal@guide<0: b,c,normal=c,b,-normal
        self.f.extend((a,b,c))
        for i in (a,b,c): self.n[i]+=normal
    def sweep(self,rows,x,z,col,N=8,fur=False,phase=0,streak=0):
        # Sections are centre, half-width, half-depth and baked value.
        rings=[]
        for j,(p,w,d,k) in enumerate(rows):
            ring=[]
            for i in range(N):
                angle=TAU*(i+phase)/N
                off=w*math.cos(angle)*x+d*math.sin(angle)*z
                light=1+streak*(.85*math.sin(angle)+.35*math.cos(3*angle))
                ring.append(self.vertex(p+off,rgb(col)*k*light,fur))
            if j:
                for i in range(N):
                    a=TAU*(i+phase-.5)/N
                    guide=math.cos(a)*x+math.sin(a)*z
                    self.face(old[i-1],ring[i-1],old[i],guide)
                    self.face(old[i],ring[i-1],ring[i],guide)
            rings.append(ring)
            old=ring
        for ring,g in [(rings[0],rows[0][0]-rows[1][0]),(rings[-1],rows[-1][0]-rows[-2][0])]:
            for i in range(1,N-1): self.face(ring[0],ring[i],ring[i+1],g)
    def loft(self,levels,col,N=10,fur=False):
        self.sweep([(V(x[0] if x else 0,y,z),w,d,k) for y,w,d,z,k,*x in levels],X,Z,col,N,fur)
    def lock(self,p,q,out,w,d,col=FUR,sway=0,high=False):
        p,q=np.array(p),np.array(q)
        axis=unit(q-p)
        across=unit(np.cross(axis,out))
        outer=unit(np.cross(across,axis))
        curve=[(0,.68,.61),(.36,1,1.02),(.73,.63,1.08),(1,.028,.79)]
        if lite or not high: curve=[(0,.78,.68),(.34,1.,1.06),(1,.03,.87)]
        rows=[]
        for a,b,k in curve:
            t=math.sin(math.pi*a)
            pos=p+(q-p)*a+(outer*d*.62+across*sway)*t
            rows.append((pos,w*b,d*b,k))
        begin=len(self.p)
        self.sweep(rows,across,outer,col,4 if lite or not high else 6,True,0,.105)
        # Comb normals into the outer coat to soften the seam between clumps.
        for i in range(begin,len(self.p)):
            self.n[i]=unit(self.n[i])+.78*outer
    def pipe(self,path,r,col,N=6,fur=False):
        rows=[]
        for j,p in enumerate(path):
            v=unit(np.array(path[min(j+1,len(path)-1)])-path[max(0,j-1)])
            if not j: x=unit(np.cross(v,X if abs(v[0])<.85 else Z))
            x=unit(x-v*(x@v))
            z=unit(np.cross(x,v))
            ring=[]
            for i in range(N):
                a=TAU*i/N
                n=x*math.cos(a)+z*math.sin(a)
                radius=r[j] if isinstance(r,list) else r
                ring.append(self.vertex(p+n*radius,rgb(col)*(.93+.13*n[1]),fur))
            if j:
                for i in range(N):
                    n=self.p[ring[i]]+self.p[ring[i-1]]-2*np.array(p)
                    self.face(old[i],old[i-1],ring[i],n)
                    self.face(old[i-1],ring[i-1],ring[i],n)
            if j==0 or j==len(path)-1:
                for i in range(1,N-1): self.face(ring[0],ring[i],ring[i+1],v if j else -v)
            old=ring
    def disk(self,p,x,y,w,h,col,N=12):
        pts=[self.vertex(p+w*x*math.cos(i*TAU/N)+h*y*math.sin(i*TAU/N),rgb(col),False) for i in range(N)]
        for i in range(1,N-1): self.face(pts[0],pts[i],pts[i+1],np.cross(x,y))
    def box(self,p,x,y,z,w,h,d,col):
        # Bevelled equipment, centre of the face is at +d.
        r=min(w,h)*.37
        shape=[(-w,-h+r),(-w+r,-h),(w-r,-h),(w,-h+r),(w,h-r),(w-r,h),(-w+r,h),(-w,h-r)]
        for j,(offset,sc,k) in enumerate([(-d,.88,.53),(.48*d,1,.92),(d,.9,1.07)]):
            ring=[self.vertex(p+z*offset+sc*(x*u+y*v),rgb(col)*k,False) for u,v in shape]
            if j:
                for i,(u,v) in enumerate(shape):
                    g=x*u+y*v
                    self.face(old[i-1],old[i],ring[i],g)
                    self.face(old[i-1],ring[i],ring[i-1],g)
            if j!=1:
                for i in range(1,7): self.face(ring[0],ring[i],ring[i+1],z if j else -z)
            old=ring
    def front(self,coords,color,normal=F,fur=False):
        ids=[self.vertex(np.array(p),rgb(color),fur) for p in coords]
        for j in range(1,len(ids)-1): self.face(ids[0],ids[j],ids[j+1],normal)
    def finish(self,name,pos,**extras):
        n=np.array([unit(v) for v in self.n])
        assert np.isfinite(self.p).all() and np.all(np.linalg.norm(n,axis=1)>.99)
        attr={key:pack(a,t) for key,a,t in [('POSITION',self.p,'VEC3'),('NORMAL',n,'VEC3'),('TEXCOORD_0',self.t,'VEC2'),('COLOR_0',self.c,'VEC3')]}
        nodes.append(dict(name=name,mesh=len(meshes),translation=list(pos),**extras))
        meshes.append(dict(name=name,primitives=[dict(attributes=attr,indices=pack(self.f,'SCALAR'),material=0)]))

def pack(a,t):
    b=np.array(a,dtype='<u2' if t=='SCALAR' else '<f4')
    assert len(b)<65536
    row=dict(bufferView=len(views),componentType=5123 if t=='SCALAR' else 5126,count=len(b),type=t)
    if t=='VEC3': row.update(min=b.min(axis=0).tolist(),max=b.max(axis=0).tolist())
    views.append(dict(buffer=0,byteOffset=len(data),byteLength=b.nbytes))
    data.extend(b.tobytes())
    data.extend(bytes(-len(data)%4))
    access.append(row)
    return len(access)-1

def mane(m,y,r,z,length,reach,w,d,count,offset=0,skip=-2,col=FUR):
    for i in range(count):
        a=(i+offset)*TAU/count
        n=V(math.sin(a),0,math.cos(a))
        if n[2]<skip: continue
        p=n*r+V(0,y,z)
        q=p+Y*length*(1+.22*math.sin(i*7))+n*reach+np.cross(Y,n)*(.027*math.cos(i*4))
        m.lock(p,q,n,w,d,col,.008*math.sin(i*3))

def face():
    h=Part()
    h.loft([(-.207,.10,.118,.016,.52),(-.132,.174,.176,.02,.68),(-.035,.218,.204,.014,.85),(.093,.215,.194,.019,1),(.174,.185,.16,.026,1.07),(.223,.144,.146,.006,1.02),(.268,.092,.091,-.021,.96)],ROOT,10 if lite else 14,True)
    # Jaw and cheek bones are solid in profile.
    h.loft([(-.211,.064,.053,-.158,.54),(-.182,.119,.078,-.162,.78),(-.130,.14,.088,-.181,.94),(-.086,.143,.091,-.184,1.13),(-.049,.119,.086,-.181,1.),(.001,.069,.061,-.19,.84)],HIDE,10 if lite else 16)
    h.loft([(-.064,.066,.056,-.218,.66),(-.038,.106,.064,-.231,1.08),(-.009,.095,.063,-.233,1.17),(.016,.054,.04,-.211,.96)],'493139',10 if lite else 14)
    for s in [-1,1]:
        h.loft([(-.106,.037,.057,-.128,.63,.123*s),(-.04,.084,.085,-.136,1.02,.117*s),(.035,.081,.069,-.138,.65,.107*s),(.112,.071,.074,-.127,.82,.099*s)],'583536',8)
        # Eye planes follow the cheek angle. Positive X is the wearer's right.
        x=unit(X+Z*.46*s)
        normal=unit(np.cross(Y,x))
        eye=V(.093*s,.026,-.222)
        if not lite: h.trim=5 # Eye, iris and lip IDs are reserved by coat.gdshader.
        h.disk(eye,-x,Y,.057,.036,INK)
        h.disk(eye+normal*.002,-x,Y,.044,.027,'f5cb92')
        if not lite: h.trim=6
        h.disk(eye+normal*.004,-x,Y,.027,.027,'ee8917')
        h.disk(eye+normal*.006,-x,Y,.017,.021,'261320',9)
        h.disk(eye+normal*.008+Y*.012+X*.008,-x,Y,.005,.006,'fff4bc',6)
        h.trim=0
        brow=[(.009,.053,-.246),(.049,.061,-.244),(.113,.082,-.215),(.171,.098,-.172),(.199,.095,-.128)]
        h.pipe([V(s*a,b,c) for a,b,c in brow],[.012,.03,.033,.027,.008],'452529',6 if lite else 9)
        if not lite:
            # Copper lower eyelids, a tapered bridge and short cheek wisps.
            h.pipe([V(.046*s,.009,-.238),V(.096*s,-.008,-.226),V(.147*s,.018,-.197)],[.004,.008,.003],'aa6b4c',5)
            for i in range(3):
                h.lock((s*(.12+i*.018),-.026-i*.032,-.172),(s*(.201+i*.015),-.108-i*.035,-.145),V(s*.38,.01,-1),.033,.026,FUR,.008)
        nostril=V(.046*s,-.031,-.295)
        h.disk(nostril,-x,unit(Y+.54*s*X),.023,.012,'170f1b',8)
        if not lite:
            h.pipe([V(s*.017,-.015,-.296),V(s*.048,-.008,-.294),V(s*.079,-.017,-.279)],[.002,.007,.002],'8f6252',5)
            h.pipe([V(s*.055,.001,-.236),V(s*.104,-.012,-.218),V(s*.16,.004,-.204)],[.003,.009,.002],'80534a',5)
            h.pipe([V(s*.088,-.048,-.262),V(s*.119,-.078,-.24),V(s*.127,-.112,-.222)],[.004,.008,.003],'775145',5)
        for i,(a,b,c,u,v,r) in enumerate([(.143,.121,-.068,.218,.14,.01),(.155,.077,-.074,.243,.015,-.118),(.167,.045,-.085,.274,-.055,-.121),(.162,-.009,-.092,.26,-.122,-.132),(.148,-.046,-.104,.218,-.193,-.141),(.121,-.079,-.122,.165,-.233,-.151)]):
            if lite and i in (1,4): continue
            h.lock((s*a,b,c),(s*u,v,r),V(.62*s,0,-1),.05,.042,RUST if i in (0,3) else FUR,s*.015,True)
        h.lock((s*.062,.083,-.18),(s*.226,.189,-.085),F,.057,.039,FUR,.012*s,True)
        h.lock((s*.104,-.125,-.127),(s*.065,-.241,-.167),F,.061,.041,FUR,.008,True)
    h.lock((0,-.165,-.188),(.005,-.265,-.164),F,.07,.043,RUST,.006,True)
    if not lite: h.trim=7
    h.pipe([V(-.119,-.109,-.231),V(-.089,-.127,-.254),V(-.05,-.135,-.267),V(0,-.137,-.272),V(.062,-.131,-.263),V(.101,-.12,-.246),V(.122,-.101,-.23)],[.002,.005,.005,.005,.005,.006,.003],INK,5)
    if not lite:
        h.pipe([V(-.082,-.143,-.252),V(-.026,-.156,-.27),V(.038,-.152,-.269),V(.081,-.139,-.255)],[.003,.008,.007,.002],'a0695a',5)
    h.trim=0
    # Swept auburn crest, locks over the brow, swept nape.
    for i,(p,q,w,curve) in enumerate([
        ((-.025,.115,-.109),(.245,.224,-.048),.069,-.063),
        ((-.088,.135,-.068),(.207,.314,.01),.087,-.092),
        ((-.112,.103,-.041),(.098,.338,.076),.084,-.077),
        ((.04,.132,-.142),(-.138,.231,-.035),.069,.016),
        ((.024,.107,-.137),(-.192,.174,-.113),.047,.015),
        ((-.076,.145,.041),(.151,.292,.163),.094,-.057),
        ((-.009,.151,-.016),(.229,.171,.089),.078,-.055),
        ((.013,.11,-.139),(.202,.142,-.124),.047,-.021)]):
        if lite and i in [3,5,7]: continue
        h.lock(p,q,V(0,.38,-1),w,.069,[RUST,FUR,FUR,ROOT,RUST,ROOT,FUR,FUR][i],curve,True)
    mane(h,.105,.147,.025,-.11,.105,.086,.055,8 if lite else 12,.2,-.18)
    if not lite: mane(h,.015,.166,.024,-.152,.092,.084,.047,12,.64,-.25,ROOT)
    mane(h,-.046,.147,.036,-.176,.068,.082,.046,8 if lite else 12,.19,-.1)
    if not lite:
        for i in [-1,0,1]:
            h.lock((i*.084,.159,.094),(i*.103+.054,.065,.247),Z,.081,.064,FUR,.015,True)
        h.lock((-.127,.144,-.091),(.083,.298,-.084),V(0,.39,-1),.079,.039,'b74c27',-.04,True)
    # Ear and an arched leather band. One brass radio cup on the right.
    h.loft([(-.026,.018,.02,.01,.7,-.218),(.025,.049,.043,.012,.94,-.219),(.092,.027,.02,.018,1.2,-.21)],HIDE,8)
    h.trim=1
    arc=[V(.255*math.cos(t),.039+.241*math.sin(t),-.049) for t in np.linspace(.08,3.04,13 if not lite else 9)]
    h.pipe(arc,.025,'48282a',6)
    if not lite: h.pipe([p-.023*Z for p in arc],.006,'bb7242',4)
    n=unit(V(.81,0,-.59))
    side=np.cross(Y,n)
    cup=V(.233,.025,-.078)
    for off,r,d,c in [(0,.106,.029,INK),(.03,.095,.02,BRONZE),(.057,.084,.019,STEEL)]:
        h.sweep([(cup+(off-t)*n,r*k,r*k,k) for t,k in [(d,.88),(0,1.),(-d,.9)]],side,Y,c,8 if lite else 12)
    if not lite:
        for i in range(-1,3):
            p=cup+n*.079+Y*(i*.024-.012)
            h.pipe([p-side*(.056-.006*abs(i)),p+side*(.056-.006*abs(i))],.0065,'ffc481',5)
        h.disk(cup+n*.079+Y*.056,side,Y,.009,.009,'ff832d',8)
    if not lite:
        h.pipe([V(.204,-.109,.112),V(.226,-.064,.067),V(.246,-.027,-.045)],.017,DARK,6)
    h.finish("Head",[0,1.58,0])

def torso():
    m=Part()
    m.loft([(-.321,.082,.08,.019,.54),(-.239,.186,.157,.028,.76),(-.088,.244,.21,.03,.87),(.096,.329,.244,.03,1),(.184,.337,.221,.039,.91),(.259,.224,.183,.034,.68),(.358,.138,.119,.022,.47)],'783225',10 if lite else 14,True)
    # Large tapered overlapping tufts form a V to finish the floating waist.
    for s in [-1,1]:
        for j,(x,y,z,tx,ty,tz,w,d) in enumerate([
            (.12,.21,-.087,.41,.186,-.094,.109,.074),
            (.103,.208,-.111,.342,.085,-.163,.09,.065),
            (.235,.138,-.103,.007,-.048,-.208,.113,.07),
            (.239,.043,-.114,.008,-.153,-.18,.089,.057),
            (.186,-.062,-.106,.006,-.253,-.133,.074,.05),
            (.164,-.143,-.059,.011,-.364,-.094,.068,.046),
            (.091,.259,-.076,.218,.153,-.193,.059,.046),
            (.269,.097,-.042,.206,-.144,-.117,.067,.053)]):
            if lite and j in [1,4,6,7]: continue
            m.lock((x*s,y,z),(tx*s,ty,tz),V(.29*s,0,-1),w,d,[RUST,FUR,FUR,'933925',FUR,ROOT,RUST,FUR][j],.014*s,True)
        m.lock((.113*s,.245,.023),(.452*s,.17,.12),V(.1*s,1,.4),.117,.083,FUR,.02,True)
        if not lite:
            m.lock((.203*s,.214,.032),(.41*s,.146,.17),Z,.107,.079,RUST,.02,True)
    m.lock((0,.214,-.158),(0,-.121,-.222),F,.086,.057,'8f3925',0,True)
    if not lite:
        for i in [-1,1]:
            m.lock((i*.149,.137,-.161),(i*.045,-.115,-.203),V(i*.2,0,-1),.065,.047,'a14529',-.031*i,True)
            m.lock((i*.17,-.017,-.136),(i*.019,-.234,-.163),V(i*.2,0,-1),.066,.038,'8c3424',-.018*i,True)
            m.lock((i*.121,-.138,-.095),(i*.039,-.323,-.122),F,.058,.041,'8a3225',-.012*i,True)
    m.lock((0,-.19,-.089),(0,-.422,-.054),F,.113,.051,FUR,0,True)
    for i in range(2 if lite else 3):
        mane(m,.11-.135*i,.193-.016*i,.045,-.178,.092-.023*i,.099,.063,8 if lite else 12,.32+i*.41,-.42,FUR if i!=1 else ROOT)
    m.trim=2
    # Retro receiver and straps on the back. The cable enters a collar socket
    # rather than crossing a moving neck joint.
    for s in [-1,1]:
        m.pipe([V(.128*s,.046,.289),V(.26*s,.047,.227),V(.31*s,.055,.139)],.024,'4d2922',5)
    m.box(V(0,.049,.297),X,Y,Z,.158,.135,.064,DARK)
    m.box(V(0,.052,.356),X,Y,Z,.144,.123,.018,BRONZE)
    m.box(V(0,.05,.377),X,Y,Z,.131,.111,.012,STEEL)
    m.pipe([V(-.119,.155,.31),V(-.119,.402,.31)],[.016,.01],DARK,6)
    if not lite:
        m.pipe([V(-.119,.394,.31),V(-.119,.417,.31)],.014,'cf8150',6)
        for i in range(5):
            m.pipe([V(-.098,.023+.024*i,.394),V(.098,.023+.024*i,.394)],.008,'e8b273',5)
        for x in [-.081,-.027,.073]:
            m.pipe([V(x,-.018,.388),V(x,-.018,.411)],.019 if x<0 else .029,BRONZE if x<0 else DARK,8)
        m.disk(V(.073,-.018,.413),X,Y,.017,.017,'ff9935',9)
    wire=[]
    for i,t in enumerate(np.linspace(0,1,6 if lite else 28)):
        wire.append(V(.027+.173*t,.157+.231*t,.319-.169*t*t))
    m.pipe(wire,[.017 if i%2 else .022 for i in range(len(wire))],DARK,4 if lite else 6)
    m.finish('Chest',[0,1.064,.07])

def transform(a,b):
    v=unit(b-a)
    # Match the Y-axis segment convention used by Crew.link in the game.
    x=unit(np.cross(v,Z))
    z=np.cross(x,v)
    mat=np.column_stack([x,v,z])
    j=int(np.argmax(np.diag(mat)))
    k,l=(j+1)%3,(j+2)%3
    q=np.zeros(4)
    q[j]=math.sqrt(1+mat[j,j]-mat[k,k]-mat[l,l])*.5
    q[k]=(mat[k,j]+mat[j,k])/(4*q[j])
    q[l]=(mat[l,j]+mat[j,l])/(4*q[j])
    q[3]=(mat[l,k]-mat[k,l])/(4*q[j])
    return dict(rotation=unit(q).tolist(),scale=[1.,np.linalg.norm(b-a),1.])

def arms(s,side):
    a=V(.345*s,1.243,.075)
    b=V(.517*s,.8,.081)
    c=V(.569*s,.332,-.086)
    for fore in (False,True):
        m=Part()
        if fore:
            levels=[(-.292,.063,.071,0,.62),(-.2,.127,.134,0,.88),(-.026,.144,.142,0,1.),(.11,.137,.129,0,.92),(.207,.091,.092,0,.77),(.27,.066,.059,0,.6)]
        else:
            levels=[(-.344,.068,.069,0,.92),(-.285,.145,.154,0,1.17),(-.191,.175,.174,0,1.07),(-.078,.153,.151,0,.93),(.084,.131,.14,0,.84),(.193,.124,.124,0,.82),(.296,.084,.085,0,.71)]
        m.loft(levels,'903825',8 if lite else 12,True)
        for j in range(1 if lite else 3):
            y=(-.046 if lite else -.155+j*.072) if fore else (-.20 if lite else -.265+j*.13)
            r=([.085,.106,.1] if fore else [.11,.128,.097])[j]
            mane(m,y,r,0,.153 if fore else .207,.071 if j!=2 else .054,.077 if not lite else .104,.046,6 if lite else 10,.1+j*.41,-2,[RUST,FUR,'893729'][j])
        if not lite:
            # Taper long outer locks past the elbow, leaving the inside of the bend clear.
            for j in [-1,0,1]:
                n=unit(V(-s,0,j*.92))
                root=n*(.104 if fore else .116)+Y*(-.182 if fore else -.136)
                tip=n*(.194 if fore else .205)+Y*(.063 if fore else .148)
                m.lock(root,tip,n,.066,.042,'9e4026',s*.015,True)
            if not fore:
                mane(m,.064,.101,0,.154,.059,.059,.038,8,.35,-2,'783122')
        if fore and s<0:
            m.trim=3
            m.loft([(.107,.155,.155,0,.73),(.123,.159,.159,0,1),(.21,.117,.117,0,.99),(.227,.111,.111,0,.69)],STEEL,10)
            for y,r in [(.128,.159),(.211,.119)]:
                m.loft([(y-.004,r,r,0,.78),(y+.004,r,r,0,1.1)],DARK,10)
            if not lite:
                for i in range(3):
                    m.pipe([V(-.025,.145+.021*i,-.155+.009*i),V(.025,.145+.021*i,-.155+.009*i)],.0055,'ffae57',5)
        if not fore and s>0:
            m.trim=4
            # One shoulder flash, laid on the outer front of the upper arm.
            m.loft([(-.302,.086,.037,-.147,.95),(-.231,.12,.044,-.169,1.),(-.139,.102,.044,-.163,.94),(-.073,.056,.03,-.148,.89)],'a94626',10,True)
            pts=[(.03,-.291),(-.081,-.196),(-.026,-.199),(-.063,-.111),(.061,-.225),(.006,-.225)]
            bolt=[V(x,y,-.221+abs(x)*.042+max(0,abs(y+.201)-.05)*.32) for x,y in pts]
            for i,j,k in [(0,1,2),(0,2,5),(2,4,5),(2,3,4)]: m.front([bolt[i],bolt[j],bolt[k]],'ffb047')
        m.p=[p*V(1,1/.48,1) for p in m.p]
        m.n=[n*V(1,.48,1) for n in m.n]
        start,end=(b,c) if fore else (a,b)
        m.finish(('Forearm' if fore else 'Upper')+side,(start+end)*.5,**transform(start,end))
    hand=Part()
    hand.loft([(-.071,.077,.062,-.027,.69),(-.036,.1,.087,-.018,.94),(.028,.095,.082,-.016,1.09),(.072,.063,.062,.007,.86)],'493036',8)
    for i in range(4):
        x=(i-1.5)*.045*s
        l=[.174,.191,.18,.15][i]
        hand.pipe([V(x,-.012,-.06),V(x*1.08,-.003,-.12),V(x*.99,-.036,-l),V(x*.87,-.068,-l+.008)],[.028,.026,.022,.015],'49303a',4 if lite else 6)
    hand.pipe([V(-s*.065,.014,-.005),V(-s*.118,-.015,-.044),V(-s*.132,-.055,-.095),V(-s*.118,-.077,-.113)],[.044,.034,.026,.017],'573943',5)
    if not lite:
        for i in range(4):
            x=(i-1.5)*.045*s
            hand.pipe([V(x*.88,.053,-.017),V(x,.049,-.051),V(x*1.06,.021,-.11)],[.01,.015,.008],'805656',4)
    hand.p=[p*1.12 for p in hand.p]
    hand.finish('Hand'+side,c,rotation=[-.42,0,0,math.sqrt(1-.42**2)])

def silhouette():
    # Keep the negative-Z muzzle, crest, shoulder line and true IK endpoints.
    h=Part()
    h.loft([(-.18,.15,.15,0,.68),(.01,.227,.2,.01,.9),(.16,.19,.17,0,1.1),(.26,.08,.08,-.02,1)],ROOT,8,True)
    h.loft([(-.19,.084,.063,-.16,.63),(-.084,.146,.1,-.18,1.11),(.019,.076,.065,-.19,.89)],HIDE,7)
    for s in (-1,1):
        h.disk(V(s*.092,.033,-.207),-X,Y,.056,.031,INK,6)
        h.disk(V(s*.092,.031,-.211),-X,Y,.024,.016,GOLD,5)
        h.lock((s*.138,.051,-.079),(s*.261,-.126,-.118),F,.064,.057,RUST)
        h.trim=1
        h.pipe([V(.204*s,.03,0),V(.26*s,.03,0)],.102,STEEL,6)
        h.trim=0
    h.lock((0,.176,0),(.143,.339,.062),F,.115,.091,FUR)
    h.finish("Head",[0,1.58,0])
    m=Part()
    m.loft([(-.318,.086,.081,0,.54),(-.11,.25,.21,0,.83),(.157,.363,.24,.03,1),(.34,.14,.12,.02,.65)],ROOT,8,True)
    m.loft([(-.22,.07,.031,-.146,.71),(.045,.215,.056,-.18,.99),(.183,.14,.04,-.16,.81)],HIDE,6)
    m.finish("Chest",[0,1.064,.07])
    for s,side in [(-1,'Left'),(1,'Right')]:
        a,b,c=V(.345*s,1.243,.075),V(.517*s,.8,.081),V(.569*s,.332,-.086)
        for label,start,end,r in [('Upper',a,b,.186),('Forearm',b,c,.154)]:
            arm=Part()
            arm.loft([(-.57,r*.73,r*.79,0,1.12),(-.17,r,r,0,.98),(.56,r*.67,r*.69,0,.74)],'903825',6,True)
            arm.finish(label+side,(start+end)*.5,**transform(start,end))
        hand=Part()
        hand.loft([(-.085,.087,.07,-.09,.7),(-.012,.118,.123,-.079,1.08),(.072,.073,.082,-.036,.91)],'493036',6)
        hand.finish('Hand'+side,c,rotation=[-.42,0,0,math.sqrt(1-.42**2)])

def build(low,far=False):
    global lite,meshes,views,access,data,nodes
    lite=low
    meshes,views,access,data,nodes=[],[],[],bytearray(),[]
    if far:
        silhouette()
    else:
        face()
        torso()
        arms(-1,'Left')
        arms(1,'Right')
    path=OUT/('operator_far.glb' if far else 'operator_lite.glb' if lite else 'gorilla.glb')
    scene=dict(asset=dict(version='2.0',generator='BagaBoo Ultimate • Radio Operator C'),scene=0,
        scenes=[dict(nodes=list(range(len(nodes))))],nodes=nodes,meshes=meshes,
        bufferViews=views,accessors=access,buffers=[dict(byteLength=len(data))],
        materials=[dict(name='Copper',pbrMetallicRoughness=dict(metallicFactor=0,roughnessFactor=1))])
    js=json.dumps(scene,separators=(',',':')).encode()
    js+=b' '*(-len(js)%4)
    path.write_bytes(struct.pack('<4sIIII',b'glTF',2,28+len(js)+len(data),len(js),0x4e4f534a)+js+struct.pack('<II',len(data),0x004e4942)+data)
    counts=[access[m['primitives'][0]['indices']]['count']//3 for m in meshes]
    print(path.name,path.stat().st_size,"bytes",sum(counts),"triangles",counts)
if __name__=='__main__':
    build(False)
    build(True)
    build(True,True)
