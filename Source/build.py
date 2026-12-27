"""Campus • 01 Vo Van Ngan. Rebuild in a NEW background Blender session only.
Run: blender -b --factory-startup --python-exit-code 1 -P Source/build.py
Shapes modelled in metres. Origin is A1, front of all facades looks towards -Y.
"""
import os,sys,random,math,csv,json
from math import sin,cos,pi,tau,sqrt,atan2,radians
from pathlib import Path
import bpy, bmesh
from mathutils import Vector as V, Matrix
import numpy as np
here=Path(__file__).resolve().parent
root=Path(os.environ.get('UTE_OUT',str(here.parent/'Rebuilt'))).resolve()
root.mkdir(exist_ok=True,parents=True)
sys.path.insert(0,str(here))
import kit as K
s=K.reset(12,(1920,1080))
s.name='HCM-UTE  •  Võ Văn Ngân'
s.cycles.use_denoising=False
s.cycles.max_bounces=4;s.cycles.diffuse_bounces=2;s.cycles.glossy_bounces=2
s.render.resolution_percentage=100
s.render.image_settings.file_format='PNG'
s.view_settings.view_transform='AgX'
s.view_settings.look='AgX - Medium High Contrast'
s.view_settings.exposure=.1
random.seed(1962)
U=random.uniform; pick=random.choice
font=bpy.data.fonts.load(str(here/'DejaVuSansCondensed-Bold.ttf'))
# Small original tileable textures in Blender, no external images.
texdir=root/'Textures'
texdir.mkdir(exist_ok=True)
def texture(name,rgb,mode,amount):
    n=512
    rg=np.random.default_rng(990+sum(map(ord,name)))
    y,x=np.mgrid[0:n,0:n]/n
    layer=rg.normal(0,.38,(n,n))
    for freq in (2,4,8,16,32,64,128):
        noise=rg.standard_normal((freq,freq))
        a,b=x*freq,y*freq
        i,j=a.astype(int),b.astype(int)
        u,v=a-i,b-j
        layer+=sum(noise[(j+dy)%freq,(i+dx)%freq]*(u if dx else 1-u)*(v if dy else 1-v) for dx in (0,1) for dy in (0,1))*.36
    data=np.ones((n,n,4),dtype='f')
    data[:,:,:3]=(np.array(rgb)/255)*(1+layer[:,:,None]*amount)
    if mode in ('brick','paver','tile'):
        rows,cols=(16,6) if mode=='brick' else (10,5) if mode=='paver' else (4,4)
        a,b=x*cols+np.floor(y*rows)%2*(0 if mode=='tile' else .5),y*rows
        edge=(a%1<.011*cols/4)|(b%1<.011*rows/4)
        data[:,:,:3]*=rg.uniform(.9,1.08,(rows,cols))[np.floor(b).astype(int),np.floor(a).astype(int)%cols,None]
        data[edge,:3]*=.50
        data[np.roll(edge,1,axis=0)&~edge,:3]*=1.16
    if mode=='wood':
        data[:,:,:3]*=1+.075*np.sin((y*280+layer*.9)*tau)[:,:,None]
    t=bpy.data.images.new(name,n,n,alpha=False)
    t.colorspace_settings.name='sRGB'
    t.pixels.foreach_set(np.clip(data,0,1).ravel())
    t.filepath_raw=str(texdir/(name+'.png'))
    t.file_format='PNG';t.save();path=t.filepath_raw
    bpy.data.images.remove(t)
    return path
M={};repeat={}
def mat(id,c,rough=.68,metal=0,mode='',sz=2,var=.085,emit=0):
    rgb=tuple(bytes.fromhex(c));cc=K.srgb(*rgb)
    t=texture(id,rgb,mode,var) if mode else None
    m=K.mat('M_'+id,(1,1,1,1) if t else cc,rough,metal,spec=.36,emit=cc if emit else None,strength=emit,tex=t)
    if t:
        # Plain UV inputs keep the image textures portable.
        nd=m.node_tree.nodes
        for x in list(nd):
            if x.type=='MAPPING':nd.remove(x)
    if emit:m.cycles.emission_sampling="NONE"
    m.diffuse_color=cc;M[id]=m;repeat[id]=sz
for id,c,mode,sz,var in [('brick','CF765B','brick',1.5,.11),('chalk','EEE9DC','plaster',3.1,.043),('cement','B2B1A8','stone',2,.09),('road','5B6064','granite',4,.17),('pave','D4BC99','paver',2,.065),('clay','CD7963','tile',1.6,.1),('floor','D5D4C8','tile',2.4,.05),('grass','76954A','lawn',5,.19),('oak','AF6B39','wood',1.5,.10),('soil','816347','soil',2,.21),('basalt','3B404B','stone',1.4,.26)]:
    mat(id,c,mode=mode,sz=sz,var=var)
for kv in ('snow:F8F7F0 linen:E1DBCB sand:EBC795 pink:DC9D85 rose:A74842 wine:702625 butter:FFE299 aqua:5AC4BF tile:9AB8AE ochre:DEA44E mango:FBBD37 yellow:FFDC32 red:E31822 scarlet:BD112C blue:1B4092 royal:1256A1 navy:102D5B dark:182232 ash:627387 teal:146C77 leaf:247655 turquoise:00A5AB orange:E7692E brown:604434 bark:70533A branch:8B7155 muted:8E9E8D rubber:232627 fern:275838 green:3B733D sage:508A49 lime:81B34D spring:648E3C chart:98B949 lawn:377C51 field:438856 flowers:E64C8D lilac:AE3179').split():
    mat(*kv.split(':'))
for i,c in enumerate(['1D4D56','136578','117783','1C8891','269AA7','2EA4AC','51969E','2B5466','447081','629299']):
    mat('g'+str(i),c,.19,.36)
for kv in ('steel:8A999D silver:D1D6D1 rail:545F65 panel:8DBBC0 roof:89A4AB rust:99563E letters:713F38').split():
    mat(*kv.split(':'),.34,.52)
mat('lamp','FFF2D3',emit=1.4);mat('paper','FFF9ED',emit=.23)
# Geometry batching. One local mesh per reusable design, linked instances in the layout.
class Geo:
    def __init__(self):
        self.v=[];self.f=[];self.m=[];self.slots={}
    def add(self,verts,faces,m):
        j=len(self.v)
        self.v.extend(verts)
        self.f.extend([tuple(j+a for a in f) for f in faces])
        self.m.extend([self.slots.setdefault(m,len(self.slots))]*len(faces))
    def bake(self,name):
        o=K.mesh(name,self.v,self.f)
        me=o.data
        for ma in self.slots:me.materials.append(M[ma])
        me.polygons.foreach_set('material_index',self.m)
        # Metric box UVs, repeatable surfaces. Not a second UV for baked lighting.
        L=len(me.loops); P=len(me.polygons)
        vert=np.empty(len(me.vertices)*3,'f');me.vertices.foreach_get('co',vert)
        idx=np.empty(L,'i');me.loops.foreach_get('vertex_index',idx)
        norm=np.empty(P*3,'f');me.polygons.foreach_get('normal',norm)
        ct=np.empty(P,'i');me.polygons.foreach_get('loop_total',ct)
        ii=np.argmax(abs(norm.reshape(-1,3)),axis=1).repeat(ct)
        den=np.array([repeat[k] for k in self.slots],'f')[self.m].repeat(ct)
        a,b,c=vert.reshape(-1,3)[idx].T
        uv=np.stack([np.where(ii==0,b,a)/den,np.where(ii==2,b,c)/den],axis=1)
        me.uv_layers.new(name='UV0').data.foreach_set('uv',uv.ravel())
        me.update()
        return o
g=Geo()
def box(m,x,y,z,w,d,h,an=0):
    a,b,c=w*.5,d*.5,h*.5
    if an:
        X,Y=cos(an),sin(an)
        pts=[(x+i*X-j*Y,y+i*Y+j*X,z+k) for k in (-c,c) for i,j in ((-a,-b),(a,-b),(a,b),(-a,b))]
    else:pts=[(x-a,y-b,z-c),(x+a,y-b,z-c),(x+a,y+b,z-c),(x-a,y+b,z-c),(x-a,y-b,z+c),(x+a,y-b,z+c),(x+a,y+b,z+c),(x-a,y+b,z+c)]
    g.add(pts,[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(3,2,1,0),(4,5,6,7)],m)
def rod(m,p,q,r=.04,r2=None,n=8):
    a,b=V(p),V(q);D=(b-a).normalized()
    u=D.orthogonal().normalized();v=D.cross(u)
    vec=[cos(tau*i/n)*u+sin(tau*i/n)*v for i in range(n)]
    g.add([tuple(a+r*t) for t in vec]+[tuple(b+(r2 if r2!=None else r)*t) for t in vec],[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]+[tuple(reversed(range(n))),tuple(range(n,n*2))],m)
def post(m,x,y,z,h,r=.045,r2=None,n=8):
    rod(m,(x,y,z),(x,y,z+h),r,r2,n)
def path(m,pts,r=.04,n=6):
    for p,q in zip(pts,pts[1:]):rod(m,p,q,r,n=n)
def beam(m,a,b,width,z,h):
    dx,dy=b[0]-a[0],b[1]-a[1]
    box(m,a[0]+dx/2,a[1]+dy/2,z,math.hypot(dx,dy),width,h,atan2(dy,dx))
def ring(m,x,y,z,r,w=.05,plane='xy',n=24,t0=0,t1=tau):
    p=[]
    for i in range(n+1):
        t=t0+(t1-t0)*i/n; a,b=r*cos(t),r*sin(t)
        p.append((x+a,y+b,z) if plane=='xy' else (x+a,y,z+b) if plane=='xz' else (x,y+a,z+b))
    path(m,p,w)
def poly(m,pts):
    g.add(pts,[tuple(range(len(pts)))],m)
def patch(m,xy,h):
    poly(m,[(x,y,h) for x,y in xy])
def front(m,xy,y):
    poly(m,[(x,y,z) for x,z in xy])
def ramp(m,x1,x2,y1,y2,z1,z2,t):
    g.add([(x,y,z+k) for k in (-t,0) for x,y,z in ((x1,y1,z1),(x2,y1,z1),(x2,y2,z2),(x1,y2,z2))],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(3,2,1,0),(4,5,6,7)],m)
bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=1,radius=1);bm.verts.index_update()
iv=[tuple(v.co) for v in bm.verts];iff=[tuple(v.index for v in f.verts) for f in bm.faces];bm.free()
def orb(m,x,y,z,a,b=None,c=None,rough=0):
    b=b or a;c=c or a
    g.add([(x+i*a*U(1-rough,1+rough),y+j*b*U(1-rough,1+rough),z+k*c*U(1-rough,1+rough)) for i,j,k in iv],iff,m)
cache={}
def txt(m,string,x,y,z,w,h,depth=.026,flat=False,flip=False):
    if string not in cache:
        cr=bpy.data.curves.new('Glyph','FONT')
        cr.body=string;cr.font=font;cr.resolution_u=3;cr.extrude=.012
        obj=bpy.data.objects.new('Letters',cr)
        s.collection.objects.link(obj)
        dep=bpy.context.evaluated_depsgraph_get()
        tmp=obj.evaluated_get(dep);me=tmp.to_mesh()
        pts=np.array([tuple(v.co) for v in me.vertices]);faces=[tuple(p.vertices) for p in me.polygons]
        pts=(pts-pts.min(0))/np.maximum(np.ptp(pts,axis=0),1e-7)-.5
        cache[string]=(pts,faces)
        tmp.to_mesh_clear();bpy.data.objects.remove(obj,do_unlink=True);bpy.data.curves.remove(cr)
    pts,faces=cache[string]
    if flat:co=pts*[w,h,depth]+[x,y,z] if not flip else pts*[-w,-h,depth]+[x,y,z]
    else:co=pts[:,[0,2,1]]*[w,-depth,h]+[x,y,z]
    g.add(co.tolist(),faces,m)
data={};templates={};meta={};records=[];counter={}
gen='Thiết kế phục vụ game, không có số đo hoặc vị trí đã kiểm chứng.'
plan='M01/M02 • Vị trí theo sơ đồ. Hình khối, dáng mái và mặt đứng phỏng dựng.'
def group(k):
    global category
    category=k;K.collection(k)
def place(name,x,y,z=0,ang=0,scale=1):
    count=counter.get(name,0);counter[name]=count+1
    if count==0:o=templates[name]
    else:o=K.link(bpy.data.objects.new(name+'_%03d'%count,data[name]))
    status,why=meta[name]
    K.evidence(o,status,why)
    o.location=(x,y,z);o.rotation_euler.z=ang
    o.scale=(scale,)*3 if isinstance(scale,(int,float)) else scale
    o['master']=name
    records.append([name,o.name,o.users_collection[0].name,*o.location,math.degrees(ang),*o.scale])
    return o
def asset(name,x,y,z=0,ang=0,why=gen,status=None,scale=1):
    global g
    assert name not in data,name
    o=g.bake(name);g=Geo()
    data[name]=o.data;templates[name]=o
    meta[name]=(status or ('guessed' if why==gen else 'estimated'),why)
    o.asset_mark();o.asset_data.description=why
    return place(name,x,y,z,ang,scale)
def even(a,b,n):
    return [a+(b-a)*i/(n-1) for i in range(n)] if n>1 else [(a+b)/2]
def star(x,y,z,r):
    front('yellow',[(x+cos(pi/2+i*pi/5)*r*(.4 if i%2 else 1),z+sin(pi/2+i*pi/5)*r*(.4 if i%2 else 1)) for i in range(10)],y)


# ------- Entrance, P01. Front ratios based on January 2026 photograph.
group('01  |  Cong va bien hieu')
gate=(-28,-111)
def flag(x,y,z,h,w,d,m,emblem=0):
    post('silver',x,y,z,h,.036,.018)
    orb('steel',x,y,z+h,.047)
    def pt(u,v,offset=0):
        return (x-u*w,y+.095*sin(9*u+.43*x+v)*u+offset,z+h-.07-d*(1-v)-u*.36+.09*sin(u*6+v)*u)
    for i in range(12):
        for j in range(3):
            poly(m,[pt(u/12,v/3) for u,v in ((i+1,j),(i,j),(i,j+1),(i+1,j+1))])
    if emblem==1:
        poly('yellow',[pt(.5-cos(pi/2+i*pi/5)*.23*(.4 if i%2 else 1),.54+sin(pi/2+i*pi/5)*.34*(.4 if i%2 else 1),-.067) for i in range(10)])
    if emblem==2:
        poly('yellow',[pt(i,j,-.071) for i,j in ((.41,.82),(.58,.82),(.69,.69),(.56,.64),(.34,.22),(.28,.26),(.48,.68),(.37,.73))])
        path('yellow',[pt(.53+.23*cos(t),.59+.30*sin(t),-.076) for t in even(2.4,5.97,11)],.035)
        path('yellow',[pt(.56,.49,-.071),pt(.74,.27,-.071)],.043)
def roundel(x,y,z,r):
    def disk(m,rad,o):rod(m,(x,y-o+.02,z),(x,y-o,z),r*rad,n=56)
    disk('silver',1.05,.02);disk('snow',1,.046);disk('navy',.964,.056);disk('snow',.866,.07)
    def glyph(m,pts,Y=.09):front(m,[(x+a*r,z+b*r) for a,b in pts],y-Y)
    for sign in [-1,1]:
        glyph('red',[(sign*a,b) for a,b in ((.17,-.78),(.46,-.67),(.42,-.43),(.72,-.24),(.45,-.18),(.12,-.3))])
        for j in range(4):glyph('red',[(a*sign,b+j*.085) for a,b in ((.4,-.18),(.73,-.12),(.72,-.045),(.44,-.11))])
        path('navy',[(x+sign*r*a,y-.09,z+r*b) for a,b in ((0,-.2),(.32,-.16),(.48,.36),(.2,.43),(0,.37))],r*.011)
    ring('navy',x,y-.101,z+.11*r,r*.177,.02,'xz',20)
    for t in range(8):
        a=t*tau/8
        rod('navy',(x+r*.135*cos(a),y-.103,z+r*(.11+.135*sin(a))),(x+r*.23*cos(a),y-.103,z+r*(.11+.23*sin(a))),.015)
    box('navy',x,y-.11,z+.13*r,.046,.014,.58*r)
    glyph('red',[(0,.39),(-.095,.48),(-.105,.6),(-.04,.72),(-.07,.92),(.04,.81),(.126,.62),(.09,.45),(.05,.61)])
    glyph('snow',[(-.03,.45),(.04,.52),(-.01,.69)],.112)
box('chalk',0,0,5.48,14.5,4.8,1.52)
for x in even(-7.2,7.2,165):box('linen',x,-2.408,5.48,.009,.017,1.47)
for x,w,h in [(-5.92,.54,4.72), (1.89,3.84,4.72),(6.89,.53,4.72),(-8.86,.52,3.6)]:
    box('basalt',x,0,.32,w+.034,4.55,.64)
    box('brick',x,0,(h+.64)/2,w,4.5,h-.64)
box('brick',5.21,0,3.9,2.82,4.5,1.64)
box('brick',-7.4,0,3.56,2.44,4.5,.88);box('chalk',-7.4,0,4.13,2.46,4.52,.26)
box('basalt',6.86,-2.27,2.51,.48,.09,3.86)
txt('letters','ĐẠI HỌC CÔNG NGHỆ KỸ THUẬT TP. HỒ CHÍ MINH',0,-2.476,5.76,11.97,.55,.086)
txt('letters','HCMC UNIVERSITY OF TECHNOLOGY AND ENGINEERING',0,-2.46,5.09,10.12,.266,.063)
box('dark',3.29,-2.29,4.25,6.57,.13,.86)
box('scarlet',3.29,-2.37,4.25,6.45,.04,.75)
txt('snow','TRƯỜNG ĐẠI HỌC CÔNG NGHỆ KỸ THUẬT TP. HỒ CHÍ MINH',3.17,-2.402,4.36,4.25,.151,.013)
txt('snow','HCMC UNIVERSITY OF TECHNOLOGY AND ENGINEERING',3.17,-2.401,4.125,4.23,.10,.013)
txt('butter','2026',5.909,-2.4,4.25,.85,.36)
roundel(.58,-2.396,4.25,.22)
txt('basalt','SỐ 1 VÕ VĂN NGÂN',1.888,-2.287,3.51,2.43,.259,.045)
roundel(1.89,-2.287,2.19,.694)
txt('dark','HCM-UTE',1.89,-2.31,1.023,1.66,.25,.05)
for j,x in enumerate(even(-6.75,6.75,12)):
    if j in (5,6):flag(x,0,6.24,2.93,1.39,1,'red',j==5 and 2 or 1)
    else:flag(x,0,6.24,1.94,.544,1.03,['mango','royal','scarlet','turquoise','blue'][j%5])
for x in [-5,-2,0,3,6]:
    post('lamp',x,0,4.68,.048,.124)
for x in [-5,-3,2,6]:
    post('steel',x,-2.05,6.24,.35,.021);box('rail',x,-2.05,6.58,.32,.086,.16)
asset('Gate_Main_01',*gate,why='P01 • Cổng 2026. Tỉ lệ từ ảnh mặt tiền, biểu trưng cách điệu. Độ sâu và kích thước ước lượng.')
for x in [-1.6,0,1.6]:
    post('steel',x,0,0,.055,.19,n=12);post('silver',x,0,0,.97,.028);post('steel',x,0,.885,.094,.05)
box('scarlet',0,0,.908,3.2,.01,.075)
asset('Gate_Belt',gate[0]+1.87,gate[1]-2.79)
# ------- Main building. Glass grid, cornices, stair flight, terrace, rooftop equipment.
group('02  |  A1 - A5  •  Trung tam')
def glaze(x,y,z,w,h,nx,nz,side=1,colors=(1,2,3,4,5)):
    dx,dz=w/nx,h/nz
    box('rail',x,y,z,w,.108,h)
    for j in range(nz):
        for i in range(nx):
            a=x-w/2+dx*(i+.5);b=z-h/2+dz*(j+.5)
            col=colors[min(len(colors)-1,max(0,int((j+.5)/nz*len(colors)+U(-.92,.92))))]
            box('g'+str(col),a,y-side*.062,b,dx-.046,.04,dz-.052)
def ac(x,y,z):
    box('linen',x,y,z,.92,.43,.63)
    rod('rail',(x-.092,y-.213,z),(x-.092,y-.237,z),.237,n=14)
    for a in even(-.19,.19,6):box('cement',x-.092,y-.245,z+a,.41,.016,.019)
    box('steel',x+.33,y-.23,z,.08,.02,.39)
def rooftop(w,d,h):
    box('cement',0,0,h,w,d,.24)
    for i in (-1,1):
        box('chalk',i*(w/2-.12),0,h+.36,.24,d,.75)
        box('chalk',0,i*(d/2-.12),h+.36,w-.49,.24,.75)
    for x in [-w*.26,w*.23]:
        box('chalk',x,d*.16,h+.87,w*.18,d*.19,1.72)
        box('rail',x,d*.16,h+1.8,w*.19,d*.2,.19)
        for i in [0,1]:box('ash',x,d*.063,h+.5+i*.45,w*.15,.08,.22)
    for i in range(3):ac((i-1)*1.3,0,h+.47)
# core + stepped sides
box('chalk',0,1,22.44,27.5,36,44.88)
box('chalk',0,-16.5,23.77,19.8,7.9,47.54)
rooftop(27.7,38,44.94)
box('chalk',0,1.5,46.12,12,17,3.4)
for i in (-1,1):
    x=i*12.19
    glaze(x,-17.181,22.61,4.6,44.24,4,30)
    for y in [-15,-8,9,16]:
        box('g8',i*13.8,y,22.27,.23,2.57,43.75)
        for z in even(1,44,13):box('linen',i*13.973,y,z,.21,2.62,.33)
    for j in range(11):
        box('g7',i*13.83,1,2.4+j*3.92,.19,11.4,2.3)
        for y in even(-4.6,6.6,9):box('snow',i*13.96,y,2.4+j*3.92,.2,.17,2.34)
    box('chalk',i*10.08,-18.1,23.74,.72,5.8,47.49)
    for a in (3.11,9.7):
        box('chalk',i*a,-20.87,23.75,.66,1.2,47.5)
    glaze(i*6.405,-20.5,25.7,5.94,42,4,28,colors=(0,0,2,3,4,4,4,1,0))
    box('chalk',i*6.46,-21.14,25.55,.31,1.47,29.3)
    box('rail',i*6.46,-21.89,25.55,.07,.071,29)
    for z in [*even(6,14,18),*even(39,46.35,18)]:
        box('rail',i*6.43,-20.838,z,5.88,.45,.125)
glaze(0,-20.55,27.35,5.6,38.94,4,26)
for j in range(4):box('snow',0,-21.11,8.48+1.69*j,5.7,1.31,.28)
glaze(0,19.09,22.12,13,43.72,9,30,-1,(0,7,8,9))
for i in [-1,1]:
    for z in even(2.1,42.7,11):
        box('g8',i*10.2,19.04,z,3.3,.2,2.15)
        box('chalk',i*10.2,19.48,z+1.24,3.6,.92,.21)
for x in even(-9,9,8):post('steel',x,-20.21,47.5,1.58,.056)
txt('scarlet','ĐẠI HỌC CÔNG NGHỆ KỸ THUẬT',0,-20.55,48.55,18.8,1.26,.15)
# Covered drop-off, entrance stairs and plinths
glaze(0,-20.59,3.87,18.75,6.73,14,4,colors=(0,7,0))
for i in range(9):
    box('basalt',0,-28.64+.38*i,.082*(i+1),15.2,.392,.164*(i+1))
    box('ash',0,-28.811+.38*i,.164*(i+1),15.17,.057,.025)
box('basalt',0,-22.88,.73,15.2,5.14,1.47)
for i in [-1,1]:
    box('chalk',i*7.94,-23.9,3.78,.82,7.05,7.56)
    box('letters',i*7.94,-27.72,1.01,1.13,3.35,2.02)
    box('letters',i*13,-26.68,.752,9.02,2.12,1.5)
    box('basalt',i*13,-26.68,1.54,9.18,2.3,.114)
    txt('butter','HCM-UTE' if i==-1 else '01  VÕ VĂN NGÂN',i*13,-27.765,.8,5.75,.42)
    box('g7',i*2.32,-20.79,3.2,4.54,.13,3.44)
    for k in (-1,1):post('silver',i*2.32+.15*k,-20.935,2.53,1.14,.034)
box('chalk',0,-23.81,7.52,17.6,7.28,.67)
box('linen',0,-24,7.07,16.83,7,.31)
for x in [-4.6,0,4.6]:box('lamp',x,-25.15,6.898,4.13,.81,.048)
asset('A1_ThapTrungTam',0,0,why='P02/P03 • Tháp kính, lam trắng, sảnh. Mặt sau, mái và biển trên cao phỏng dựng.')
def wing(side,rear):
    w=44;d=13.1;H=19.46
    box('chalk',0,.65,9.4,w-1,d-3.5,18.8)
    for i in [-1,1]:
        face=-4.2 if i==-1 else 5.5
        outer=-6.6 if i==-1 else 6.74
        for j in range(5):
            z=j*3.75
            box('chalk',0,(outer+face)*.5,z+.26,w,abs(face-outer)+.39,.43)
            for k in range(8):
                a=(k-3.5)*5.29
                box('g7' if j%2 else 'g8',a,face,z+1.99,4.55,.16,2.57)
                for b in [-1.3,0,1.3]:box('linen',a+b,face+i*.106,z+1.99,.076,.076,2.58)
                box('snow',a,face+i*.109,z+2.75,4.58,.1,.085)
                if i>0 and k%2:ac(a,face+.35,z+.87)
            box('chalk',0,outer,z+.711,w,.228,.64)
            for dz in [1.07,1.39]:box('steel',0,outer,z+dz,w,.074,.076)
            for a in even(-21.4,21.4,32):box('silver',a,outer,z+1.22,.041,.07,.38)
        for a in even(-21.52,21.52,9):
            box('chalk',a,outer,.5*H,.48,.94,H)
            box('chalk',a,outer+i*.52,10,.123,.21,18.9)
        box('chalk',0,outer,H-.4,w,.43,.84)
    for j in range(5):
        x=side*21.586
        box('chalk',x,0,1.9+j*3.76,.57,13.35,3.75)
        for t in [-3,3]:box('g8',x+side*.313,t,j*3.76+1.94,.16,3,1.83)
    box('chalk',0,0,18.95,w,13.65,.35)
    ramp('roof' if rear else 'panel',-22.5,22.5,-7.8,7.55,19.57,20.3,.18)
    for a in even(-22,22,21):rod('silver',(a,-7.8,19.57),(a,7.55,20.31),.051)
    for j in range(5):
        box('g7',-side*21.81,0,1.93+j*3.74,.72,9,3.14)
        box('snow',-side*21.81,0,.29+j*3.74,.89,10,.38)
for side in [-1,1]:
    for rear in [0,1]:
        wing(side,rear)
        asset('A%d_CanhGiangDuong'%(2+rear+(side==1)*2),36.46*side,(11.81 if rear else -10.73),why='M01/P02/P03 • Hành lang, nhịp cột, mái tôn theo ảnh, phía khuất ước lượng.')
    for j in range(5):
        box('chalk',0,0,.2+j*3.75,4.22,10.9,.39)
        for i in [-1,1]:box('chalk',i*2,0,.9+j*3.75,.22,11.04,1.08)
    box('panel',0,0,19.41,4.73,11.53,.165)
    asset('A_CauNoi_'+('Dong' if side==1 else 'Tay'),side*56.26,.48,why=plan)
print('Main tower ready',flush=True)


# ------- Teaching blocks. The open gallery runs the length of each front elevation.
def plate(code,w,d,z,label=''):
    width=min(w*.84,13 if label else 3.2)
    box('navy',0,-d/2-.263,z,width,.16,.91)
    box('mango',0,-d/2-.35,z-.413,width,.028,.046)
    txt('paper',label or code,0,-d/2-.365,z+.025,min(width*.91,.405*len(label or code)),.54,.016)
def school(code,w,d,levels,tint='chalk',top='roof',label='',style=0,openroom=False):
    h=3.62; H=levels*h; n=max(2,round(w/4.4));span=(w-.6)/n;f=-d/2
    body=f+2
    box('basalt',0,0,.146,w+.4,d+.42,.29)
    for j in range(levels):
        a=h*j+.29
        if not j and openroom:
            # Room in A11, local X [-7,7], opening near X=-5
            for sign in [-1,1]:
                box(tint,sign*(w/4+3.5),.92,a+1.7,w/2-7,d-2,3.4)
                box('linen',sign*7,.89,a+1.70,.16,d-2,3.41)
            box('floor',0,1,a+.017,14,d-2,.034)
            box('linen',0,d/2-.13,a+1.72,14,.22,3.44)
            for x in [-4.4,0,4.4]:
                box('g9',x,d/2-.275,2.29,3.6,.093,1.91)
                for k in [-.91,0,.91]:box('snow',k+x,d/2-.36,2.29,.073,.08,1.96)
                box('silver',x,d/2-.39,2.8,3.61,.089,.06)
            box('linen',1.57,body,a+1.7,10.85,.22,3.4)
            box('linen',-6.29,body,a+1.7,1.42,.22,3.4)
            box('linen',-4.7,body,a+2.99,1.89,.22,.85)
            box('snow',0,1,a+3.343,14,d-2,.13)
            box('navy',-4.67,body-.15,3.191,1.66,.1,.447)
            txt('paper','A11  •  101',-4.67,body-.21,3.19,1.36,.235,.012)
        else:box(tint,0,.97,a+1.71,w,d-2,3.42)
        box('chalk',0,-.01,a-.088,w+.2,d+.32,.186)
        for side,Y in [(-1,body-.073),(1,-f+.014)]:
            for i in range(n):
                x=-w*.5+.3+(i+.5)*span
                if openroom and j==0 and abs(x)<8.5:continue
                door=i%3==0 and side==-1
                wid=1.52 if door else span*.765;ht=2.78 if door else 1.84
                z=a+(1.4 if door else 1.877)
                box('rail',x,Y,z,wid,.137,ht)
                box('oak' if door and style!=2 else pick(['g7','g8','g0']),x,Y+.087*side,z,wid-.115,.05,ht-.17)
                box('linen',x,Y+.124*side,z+.37,wid,.064,.075)
                for t in ([0] if door else [-.237,.01,.237]):box('linen',x+wid*t,Y+.124*side,z,.054,.064,ht)
                if side==1:
                    box('chalk',x,Y+.263,z+.99,wid+.39,.59,.144)
                    if i%4==1:ac(x,Y+.253,a+.52)
        if j>0:
            box('chalk' if style==0 else tint,0,f,a+.33,w,.19,.68 if style!=2 else .36)
            box('steel',0,f,a+1.09,w,.077,.068)
            for t in even(-w/2+.16,w/2-.16,int(w/.4)):
                box('silver',t,f,a+.722,.036,.051,.715)
        for i in range(n+1):
            x=-w*.5+.3+i*span
            box('chalk',x,f+.17,a+1.75,.36,.5,3.55)
        for side in [-1,1]:
            for yy in even(f+3.39,-f-1.3,max(2,int(d/3.5))):
                box('g8',side*(w/2+.021),yy,a+1.86,.113,1.49,1.94)
                box('linen',side*(w/2+.092),yy,a+1.87,.118,.068,2)
                box('snow',side*(w/2+.18),yy,a+2.89,.51,1.73,.144)
    for j in [-1,1]:
        box('chalk',j*(w/2-.26),.4,H*.49,.45,d-.55,H)
    box('snow',0,0,H+.22,w+.8,d+.91,.41)
    if style==2:rooftop(w,d,H+.49)
    else:
        for side in [-1,1]:
            ramp(top,-w/2-.5,w/2+.5,min(0,(d/2+.78)*side),max(0,(d/2+.78)*side),H+(.47 if side<0 else 2.07),H+(2.07 if side<0 else .47),.18)
            for xx in even(-w/2,w/2,int(w/2)):
                rod('silver' if top!='rust' else 'rose',(xx,0,H+2.08),(xx,(d/2+.76)*side,H+.47),.048)
            frontx=w/2*side
            poly(tint,[(frontx,f,H+.39),(frontx,-f,H+.39),(frontx,0,H+2.01)])
    box('basalt',0,f-.6,.082,min(6,w*.75),1.5,.164)
    box('linen',0,f-.48,3.083,min(8,w*.79),1.84,.14)
    
    if code not in ('A12','E1'):plate(code,w,d,3.7 if levels>1 else 3.37,label)
def workshop(code,w,d,top,height=6.2,door=True):
    h=height;f=-d/2;n=max(2,int(w/5))
    box('cement',0,0,.167,w+.33,d+.56,.334)
    box('sand',0,0,h*.5,w,d,h)
    for i in [-1,1]:
        y=i*d/2
        ramp(top,-w/2-.48,w/2+.48,min(0,y)-.38,max(0,y)+.38,h if i<0 else h+2.13,h+2.13 if i<0 else h,.183)
        for a in even(-w/2,w/2,int(w/1.46)):
            rod('silver',(a,i*(d/2+.38),h+.038),(a,0,h+2.1),.041,n=5)
        for z in [h-.83,h-.32]:box('steel',0,y,z,w+.12,.28,.089)
        box('g8',0,y,h-.56,w,.096,.53)
        for j in range(n+1):
            x=(j/n-.5)*(w-.32)
            box('chalk',x,y,h*.5,.286,.39,h)
            if j==n:continue
            x+=w/(2*n)
            if i==-1 and j%2==0 and door:
                box('rail',x,y-.134,2.46,w/n*.81,.18,4.5)
                for t in even(.66,4.56,9):box('steel',x,y-.23,t,w/n*.79,.071,.056)
                box('royal',x,y-.355,4.68,w/n*.9,.96,.13)
            else:
                box('g7',x,y,h*.49,w/n*.78,.195,1.81)
                for t in (-.2,0,.2):box('silver',x+t*w/n,y+i*.125,h*.49,.053,.05,1.83)
        x=i*w/2
        poly('chalk',[(x,f,h),(x,-f,h),(x,0,h+2.22)])
        for t in even(f+.42,-f-.42,1+round(d/4)):
            box('linen',x,t,h*.5,.33,.31,h)
        box('g7',x,0,h*.71,.15,d-.46,1.29)
    plate(code,w,d,h-.59)
def archshed(w,d,h,cl='panel',span=2.4):
    for j in range(18):
        y1,y2=[d/2*sin(i*pi/18-pi/2) for i in (j,j+1)]
        z1,z2=[h+span*cos(i*pi/18-pi/2) for i in (j,j+1)]
        ramp(cl,-w/2,w/2,y1,y2,z1,z2,.18)
        for x in [-w/2,w/2]:
            rod('snow',(x,y1,z1),(x,y2,z2),.121)
    for x in even(-w/2,w/2,round(w/5)+1):
        for sign in (-1,1):post('rail',x,sign*d/2,0,h,.14)
        path('rail',[(x,d/2*sin(a),h+span*cos(a)-.31) for a in even(-pi/2,pi/2,13)],.092)
group('03  |  A6 - A13  •  Thu vien')
box('rose',0,0,5.01,34,23,10.02)
box('brick',0,-11.65,4.61,32,.87,9.22)
glaze(0,-12.17,3,23,5.7,14,3,colors=(0,7,8))
for a in even(-15,15,9):box('chalk',a,-12.41,4.67,.46,.9,9.34)
for i in range(5):box('cement',0,-15.1+i*.42,.092*(i+1),28,.425,.184*(i+1))
box('linen',0,-13.17,5.6,30,5.37,.39)
box('wine',0,-13,7.62,19,.42,1.91);txt('butter','HỘI TRƯỜNG LỚN',0,-13.25,7.61,14,.97,.075)
for a in [-1,1]:
    ramp('rust',-18.5,18.5,min(0,13*a),max(0,13*a),10.1 if a<0 else 13,13 if a<0 else 10.1,.31)
    for j in even(-9,9,8):box('sand',a*17,j,5,.66,.73,10)
asset('A6_HoiTruongLon',0,57,why=plan)
archshed(29,32,7.33,'linen',3.45)
box('floor',0,0,.076,29,32,.152)
asset('MaiVom',44,56,why='M02/P03 • Mái vòm sáng cạnh hội trường, bên dưới ước lượng.')
for name,x,y,w,d,n,cl,roof,label in [('A7',-47,90,25,24,3,'sand','roof','A7'),('A8',-24.5,90,17,14,2,'chalk','rust','A8'),('A9',6,90,12,14,2,'linen','rust','A9'),('A10',36,90,33,16,3,'sand','rust','A10'),('A13',28,185,11,17,2,'chalk','roof','ĐOÀN TRƯỜNG')]:
    school(name,w,d,n,cl,roof,label)
    asset(name,x,y,why=plan)
for side in [-1,1]:
    school('A11',62,12,4,'chalk','panel',style=1,openroom=(side==-1))
    asset('A11_'+('Tay' if side<0 else 'Dong'),side*15,130,ang=-side*pi/2,why='M01/P05 • Sân trong và hai dãy hành lang. Một phòng mẫu ở dãy tây.')
    for y in [101,159]:
        if side==1:continue
        for j in range(1,4):
            box('chalk',0,0,j*3.62+.17,18.3,2.5,.26)
            for i in [-1,1]:
                box('linen',0,i*1.17,j*3.62+.71,18.3,.16,.93)
                box('steel',0,i*1.17,j*3.62+1.32,18.3,.085,.089)
        asset('A11_Cau_'+str(y),0,y,why=plan)
school('A12',38,21,4,'chalk','panel','THƯ VIỆN',style=2)
glaze(0,-10.85,8.44,12,12.6,8,7,colors=(1,2,5))
box('chalk',0,-12.09,4.09,16,4.4,.44)
for j in [-1,1]:
    box('chalk',j*6.34,-11.21,7.49,.7,1.67,14.99)
    post('snow',j*7,-13.51,0,4.1,.27)
box('teal',0,-13.976,4.41,13,.79,1.46);txt('snow','THƯ VIỆN',0,-14.4,4.45,9,.87)
asset('A12_ThuVien',0,176,why=plan)
group('04  |  B - C - D  •  Giang duong')
for side in (-1,1):
    school('B1',65,14,4,'sand','tile','B1')
    asset('B1_'+('Tay' if side<0 else 'Dong'),side*21,236,ang=-side*pi/2,why=plan)
school('B1',27,12,4,'linen','tile','B1')
asset('B1_CauNgang',0,235,why=plan)
for code,x,y,w,d,n,l in [('B2',52,259,14,21,2,'TRẠM Y TẾ'),('B3',52,221,18,14,3,'B3'),('B4',88,264,23,9,1,'B4'),('B5',93,233,14,13,2,'B5')]:
    school(code,w,d,n,'chalk','rust',l)
    if code=='B2':
        box('red',0,-10.68,5.62,1.57,.39,.4);box('red',0,-10.68,5.62,.4,.39,1.57)
    asset(code,x,y,why=plan)
for code,y,w in [('C',235,72),('D',133,55)]:
    school(code,w,13,4,'chalk','panel',code,style=1)
    asset(code+'_Dien',-51,y,ang=pi/2,why=plan)


# ------- West precinct E
group('05  |  E  •  Cong nghe va xuong')
school('E1',53,18,5,'brick','panel','KHOA CƠ KHÍ CHẾ TẠO MÁY',style=2)
for i in [-1,1]:
    box('brick',i*21.5,-9,8.94,9,2.9,17.89)
    for j in range(5):
        glaze(i*21.5,-10.53,j*3.62+1.92,8.23,2.15,5,2,colors=(7,8,9))
        box('chalk',i*21.5,-10.83,j*3.62+.66,9.4,1,.38)
    box('chalk',i*7,-9.7,9.2,.51,1.95,18.44)
ramp('g4',-9,9,-15,-9.4,4.5,5,.12)
for a in even(-8.87,8.87,11):rod('silver',(a,-15,4.57),(a,-9.4,5.07),.081)
box('navy',0,-10.1,9.5,16,.48,1.58);txt('butter','KHOA CƠ KHÍ CHẾ TẠO MÁY',0,-10.41,9.51,14.5,.89)
asset('E1_CongNgheCao',-161,32,why='M01/M02/P06 • Cánh tường gạch, dải cửa, mái sảnh lấy cảm hứng ảnh khoa.')
for code,x,y,w,d,levels,lab in [('E2',-201,9,13,16,2,'E2'),('E8',-226,-86,33,10,2,'E8'),('E10',-167,-103,24,19,3,'KHOA CNTT'),('E11',-235,-109,36,10,1,'E11'),('E12',-294,-89,20,23,3,'E12'),('E15',-204,-109,10,9,1,'E15')]:
    school(code,w,d,levels,'linen' if code!='E10' else 'sand','rust' if levels<3 else 'panel',lab)
    asset(code,x,y,why=plan)
for code,x,y,w,d,col in [('E3',-227,25,32,38,'tile'),('E4',-268,7,21,42,'roof'),('E5',-259,-58,12,42,'tile'),('E6',-226,-52,34,54,'panel'),('E7',-171,-39,16,26,'roof')]:
    workshop(code,w,d,col)
    asset(code,x,y,why=plan)
# Two bow-shaped classroom galleries around a circular courtyard
for sign in [-1,1]:
    for k in range(7):
        t=pi/2+(k-3)*.179+(pi if sign<0 else 0)
        a,b=cos(t),sin(t);ang=t-pi/2
        def sector(m,r,z,w,d,h):box(m,r*a,r*b,z,w,d,h,ang)
        sector('sand',17,5.43,3.31,9,10.86)
        for i in range(3):
            sector('g8',21.59,i*3.62+1.96,3.34,.21,2.24)
            sector('g7',12.42,i*3.62+1.72,2.16,.15,2.84)
            sector('snow',16.5,i*3.62+.22,3.94,12,.38)
            sector('chalk',10.78,i*3.62+.74,1.94,.24,1.05)
            sector('chalk',11,i*3.62+1.84,.23,.31,3.7)
        q=[(r*cos(alpha),r*sin(alpha),h) for h in (10.86,11.38) for r,alpha in ((10.42,t-.0895),(22.78,t-.0895),(22.78,t+.0895),(10.42,t+.0895))]
        g.add(q,[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(3,2,1,0),(4,5,6,7)],'rust')
        rod('rose',q[4],q[5],.061)
post('pave',0,0,0,.075,10.31,n=36)
ring('clay',0,0,.08,7,.19,n=40)
asset('E9_SanTron',-133,-85,why='M01/M02 • Hai dãy cong và khoảng trống giữa. Chi tiết ước lượng.')
for code,x,y,label in [('E13',-96,2,'SIÊU THỊ SINH VIÊN'),('E14',-96,35,'CĂN TIN A')]:
    box('floor',0,0,.12,28,22,.24)
    for side in [-1,1]:
        ramp('roof' if code=='E13' else 'tile',-15,15,min(0,side*12),max(0,side*12),5 if side<0 else 7,7 if side<0 else 5,.21)
        for a in even(-13.88,13.88,7):box('linen',a,side*10.87,2.58,.37,.39,5.16)
        box('chalk',side*13.93,0,2.52,.26,22,5.04)
    box('chalk',0,11,2.5,28,.3,5)
    if code=='E13':
        for i in [-1,1]:glaze(i*8,-10.91,2.38,11.84,4.32,8,3,colors=(0,7,8))
        for i in [-10,-6,-2,2,6,10]:
            box('steel',i,1,1.49,1.62,12,2.51)
            for j in range(5):box(pick(['mango','teal','red','blue']),i,1,.61+.45*j,1.71,12.14,.29)
    else:
        box('sand',0,8,.86,24,4,1.3)
        box('steel',0,8,1.56,24.32,4.31,.14)
    plate(code,28,22,4.49,label)
    asset(code+'_'+('SieuThi' if code=='E13' else 'CanTin'),x,y,why=plan)
# ------- East precinct • Hangars, industrial labs and the high-rise
group('06  |  F  •  Viet Duc va xuong')
box('chalk',0,0,4.8,46,21,9.6)
archshed(47,22,9.76,'tile',1.96)
glaze(0,-10.72,4.34,32,7.89,12,4,colors=(0,7,8))
for sign in [-1,1]:box('ash',sign*17,-12.27,4.2,1.3,3.2,8.4)
box('ash',0,-12.23,8.16,35,3.53,1.49)
txt('snow','TRUNG TÂM VIỆT ĐỨC',0,-14.055,8.16,17,.83,.061)
asset('F1_VietDuc',101,61,why='M01/P04 • Khung lối vào, mái cong và chữ. Số nhịp ước lượng.')
box('pink',0,0,16,46,16,32)
glaze(1,-8.23,17.05,40,29.04,25,16,colors=(0,7,8,7))
for x in [-21.5,-13.3,21.6]:box('sand',x,-8.48,16,2.79,3,32)
box('pink',4,-8.76,29.84,34.2,1.6,2.16)
box('pink',17,-8.76,17,3.86,1.6,25)
box('pink',3,-8.76,5.14,34,1.6,1.7)
for i in range(7):
    z=7+i*3.31
    box('chalk',0,-8.83,z,26,1.11,1.56)
    box('linen',-17.65,-9.12,z,5.4,1.63,1.18)
    box('g8',0,8.045,z,39,.18,2.01)
    box('chalk',0,8.26,z+1.15,44,.47,.41)
rooftop(46,16,32.32)
asset('F_KhoiCaoTang',101,84,why='P04 • Khung hồng, dải ngang và thang bên. Đặt gần F1, không gán mã phòng.')
for code,x,y,w,d,roof,ang in [
 ('F2',102,111,46,16,'tile',0),('F3',102,137,44,19,'rust',0),('F4',89,179,18,36,'roof',0),('F5',119,179,18,36,'tile',0),('F6',102,210,34,14,'roof',0),('F7',136,211,11,19,'panel',.38),('F8',156,177,12,27,'panel',.48),('F9',173,144,9,24,'roof',.5),('F10',148,80,18,92,'tile',0),('F11',169,80,18,92,'panel',0),('F12',190,111,12,18,'tile',0),('F13',205,83,14,46,'panel',.03)]:
    workshop(code,w,d,roof,height=8.23 if code in ('F10','F11') else 6.2)
    asset(code+'_Xuong',x,y,ang=ang,why=plan)
group('07  |  KTX  •  Nha o')
for name,x,y,w,h,ang in [('KB',182,-35,73,5,pi/2),('KC',-96,-71,72,4,-pi/2),('KD',49,294,66,5,0),('KD_Canh',6,305,35,5,1.79)]:
    school(name,w,12,h,'sand','rust','KÝ TÚC XÁ '+name[:2],style=1)
    for j in range(h):
        for a in even(-w/2+2,w/2-2,int(w/5)):
            box(pick(['turquoise','blue','snow','rose','mango','navy']),a,-6.134,1.19+j*3.62,.81,.079,.74)
    asset(name+'_KTX',x,y,ang=ang,why='M01 • Dấu vết ký túc xá trên sơ đồ cũ. Chưa xác minh hiện trạng.',status='guessed')
print('Buildings ready',len(data),flush=True)


# ------- Site at grade. +Y points into the campus, not true north.
group('08  |  Mat bang va giao thong')
bound=[(-310,-115),(146,-115),(195,-92),(225,-27),(225,95),(209,131),(85,326),(6,345),(-69,304),(-69,57),(-284,57),(-310,-58)]
patch('road',bound,-.012)
for a,b in zip(bound,bound[1:]+bound[:1]):
    beam('cement',a,b,1.4,-.092,.136)
asset('Site_MatDuong',0,0,why='M01/M02 • Biên giản lược. Không đo địa chính.')
# Internal roads read as the gaps between facilities.
for x,y,w,d in [(0,0,122,44),(0,88,123,23),(0,129,46,62),(0,176,43,26),(-51,134,19,60),(-51,234,20,79),(0,235,61,69),(103,72,55,45),(-162,34,61,24),(-96,19,33,60),(-227,-57,40,81),(-225,24,39,47),(-272,5,31,51),(159,80,46,102)]:
    box('cement',x,y,-.037,w,d,.067)
# Median, edge lines, crosswalks and street
box('road',-40,-128.54,-.108,556,27.1,.19)
box('pave',-40,-146,-.027,556,8,.304)
for a,b in [(-318,-219),(-201,-39),(-16,227)]:
    for y in [-128.65,-128.33]:box('yellow',(a+b)/2,y,.007,b-a,.113,.021)
    for j in range(int((b-a)/6)):
        for y in [-122,-135]:box('snow',a+j*6+2,y,.011,3,.16,.02)
    box('cement',(a+b)/2,-116,.009,b-a,2.15,.137)
for x in [-193,-9,72]:
    for y in range(-140,-117,2):box('snow',x,y,.008,4.5,.77,.032)
for y in [-100,30,194,278]:
    for x in range(-62,62,7):
        box('linen',x,y,.005,3,.119,.019)
for x in [-68,68]:
    for y in range(-88,275,7):box('linen',x,y,.006,.127,3,.018)
for x in [-30.9,-23]:
    box('snow',x,-106,.011,.23,3.55,.024)
    patch('snow',[(x-.68,-104.6),(x+.68,-104.6),(x,-103.25)],.025)
asset('Site_VoVanNgan',0,0,why='M01/M02 • Đường trước trường và sơn kẻ cách điệu.')
# Main plaza and two asymmetric lawns, paths
box('clay',0,-74,.031,10.45,45,.073)
for i in [-1,1]:
    box('pave',i*4.89,-74,.074,.34,45,.026)
    box('chalk',i*5.34,-74,.048,.39,45,.121)
    box('floor',i*33,-23.4,.018,52,8,.045)
    box('grass',i*35,-30.5,.022,41,6,.076)
    box('cement',i*35,-33.5,.047,41,.19,.179)
    for x1 in (15.5,54.5):
        post('grass',i*x1,-30.51,0,.053,3,n=20)
    box('pave',i*38,-40,.045,44,3.82,.114)
box('pave',0,-41,.064,37,9,.14)
post('pave',0,-42,.006,.116,18.45,n=64)
ring('clay',0,-42,.13,17.91,.27,n=64,t0=pi,t1=tau)
for a in even(3.35,6.08,13):
    beam('clay',(cos(a)*5,-42+sin(a)*5),(cos(a)*17.92,-42+sin(a)*17.92),.118,.132,.03)
txt('rose','HCMUTE',0,-47.85,.164,21.24,3.66,.044,True,True)
txt('rose','60',0,-53.6,.164,6.25,3.42,.044,True,True)
for i in [-1,1]:
    pts=[(5.58,-96),(59,-96),(61,-91),(61,-44),(59,-42),(19,-42)]+[(18.8*cos(t),-42-18.8*sin(t)) for t in even(.08,1.27,13)]
    pts=[(x*i,y) for x,y in pts][::i]
    patch('grass',pts,.05)
    for a,b in zip(pts,pts[1:]+pts[:1]):
        beam('cement',a,b,.33,.079,.154)
asset('Site_QuangTruong60',0,0,why='P02/P03 • Họa tiết kỷ niệm 60 theo ảnh trên cao, có thể khác hiện tại.')
# Fence in 4 m bays with openings at three gates
def fence(a,b):
    x,y=a;dx=b[0]-x;dy=b[1]-y
    n=max(1,round(math.hypot(dx,dy)/4.1))
    for j in range(n+1):
        u=j/n;xx=x+dx*u;yy=y+dy*u
        box('brick',xx,yy,1.07,.38,.38,2.14)
        box('linen',xx,yy,2.16,.5,.5,.16)
    for m,w,z,h in [('basalt',.25,.21,.42),('rail',.077,1.92,.094),('rail',.085,.64,.08)]:beam(m,a,b,w,z,h)
    for j in range(n*10):
        u=(j+.5)/(n*10);box('rail',x+u*dx,y+u*dy,1.25,.042,.051,1.68)
for a,b in [(-307,-218),(-202,-37.12),(-20.8,151)]:
    fence((a,-111),(b,-111))
for k in [((-307,-111),(-307,-58)),((-307,-58),(-283,55)),((-283,55),(-68,55)),((-68,55),(-68,298)),((-68,298),(5,341)),((5,341),(85,324)),((85,324),(208,130)),((208,130),(223,95)),((223,95),(223,21)),((223,5),(223,-26)),((223,-26),(193,-89)),((193,-89),(151,-111))]:fence(*k)
asset('Site_HangRao',0,0,why=plan)
for k in (-1,1):
    box('brick',k*7.3,0,2.39,1.1,3.52,4.78)
    box('basalt',k*7.3,0,.36,1.17,3.58,.72)
box('chalk',0,0,5,16.76,3.87,1.14)
txt('letters','ĐẠI HỌC CÔNG NGHỆ KỸ THUẬT TP. HỒ CHÍ MINH',0,-2,5.06,14,.57,.055)
asset('Gate_Phu',-210,-111,why=plan);place('Gate_Phu',222,13,ang=pi/2)
# Guard booth
box('chalk',0,0,.69,3.3,3.26,1.38)
box('g7',0,0,2.03,3.18,3.14,1.32)
for i in [-1,1]:
    for j in [-1,0,1]:
        box('linen',i*1.6,j*1.58,2,.126,.126,1.42)
        box('linen',j*1.6,i*1.58,2,.126,.126,1.42)
box('navy',0,0,2.89,4,3.96,.42)
txt('snow','BẢO VỆ',0,-2,2.89,1.51,.28)
box('rail',0,-1.68,1.17,1.01,.19,2.34)
box('g8',0,-1.79,1.64,.8,.045,1.12)
asset('TramBaoVe',-18.28,-106)
for x,y in [(-200,-107),(217,23),(146,-95)]:place('TramBaoVe',x,y)
# ------- Sports
group('09  |  G1 va the thao')
def stripe(x1,y1,x2,y2,w=.122):beam('snow',(x1,y1),(x2,y2),w,.087,.018)
def boundary(x,y,w,d):
    for a in [-1,1]:
        stripe(x+a*w/2,y-d/2,x+a*w/2,y+d/2)
        stripe(x-w/2,y+a*d/2,x+w/2,y+a*d/2)
box('green',0,0,.017,62,90,.076)
for j in range(18):box('field' if j%2 else 'lawn',0,(j-8.5)*5,.058,62,5,.022)
boundary(0,0,56,84);stripe(-28,0,28,0)
ring('snow',0,0,.088,8.5,.064,n=48)
post('snow',0,0,.078,.033,.22)
for i in [-1,1]:
    boundary(0,i*34,38,16);boundary(0,i*39.4,17.8,5.2)
    post('snow',0,31*i,.072,.034,.19)
    ring('snow',0,31*i,.088,8,.065,n=22,t0=-2.46+(pi if i<0 else 0),t1=-.68+(pi if i<0 else 0))
    for j in [-1,1]:
        post('linen',j*28,i*42,.05,1.52,.039)
        front('mango',[(j*28,1.57),(j*28+.48,1.44),(j*28,1.22)],i*42)
        post('rail',29*j,43*i,0,16,.212,.106)
        box('rail',29*j,43*i,16,3,.53,1.66)
        for a in [-1,0,1]:
            for z in [15.65,16.36]:box('lamp',29*j+a,42.716*i,z,.79,.093,.6)
asset('G1_SanBong',106,-37,why='M01/P03 • Vị trí và sọc sân theo ảnh. Sân thu gọn cho game.')
for i in [-1,1]:
    post('snow',i*3.66,0,0,2.46,.072)
    path('silver',[(i*3.66,0,2.46),(i*3.66,1.9,0),(i*3.66,0,0)],.043)
rod('snow',(-3.66,0,2.46),(3.66,0,2.46),.074)
for x in even(-3.66,3.66,30):rod('linen',(x,0,2.44),(x,1.9,0),.009,n=4)
for i in range(10):rod('linen',(-3.66,i*.19,2.46-i*.246),(3.66,i*.19,2.46-i*.246),.008,n=4)
asset('KhungThanh',106,5,.08);place('KhungThanh',106,-79,.08,pi)
box('lawn',0,0,.03,19,35,.072)
box('clay',0,0,.066,11,24,.026)
boundary(0,0,11,24);boundary(0,0,8.2,24);boundary(0,0,8.2,13)
stripe(0,-6.5,0,6.5)
for x in [-6,6]:post('rail',x,0,0,1.2,.067)
for i in range(13):box('rail',0,0,.1+i*.078,12,.02,.021)
box('snow',0,0,1.11,12,.033,.067)
asset('SanTennis',-287,-46,why=plan)
box('teal',0,0,.03,18,32,.076)
boundary(0,0,15,28);stripe(-7.5,0,7.5,0)
ring('snow',0,0,.081,1.78,.062)
for i in [-1,1]:
    boundary(0,11*i,4.9,6)
    ring('snow',0,8*i,.096,1.8,.049)
    post('rail',0,14.67*i,0,3.45,.088)
    box('rail',0,13.9*i,3.39,.13,1.6,.13)
    box('snow',0,13.12*i,3.52,1.89,.12,1.11)
    box('rose',0,13.04*i,3.4,.65,.06,.53)
    ring('orange',0,12.78*i,3.05,.24,.023)
asset('SanBongRo',50,138,why=gen)
# Gardens and courts use a common raised kerb.
group('10  |  G2 - G10  •  San vuon')
parks=[('G2',-201,-6,18,18),('G3',-158,-1,48,23),('G4',-47,181,28,25),('G5',40,117,27,20),('G6',-43,56,34,30),('G7',103,39,47,13),('G8',-34,220,9,38),('G9',-34,255,9,23),('G10',-188,-74,30,31)]
for code,x,y,w,d in parks:
    box('cement',0,0,.058,w+.47,d+.47,.14)
    box('grass',0,0,.113,w,d,.055)
    if code not in ('G8','G9'):
        for a in [-1,1]:
            beam('pave',(-w*.43,-d*.41*a),(w*.43,d*.41*a),1.52,.144,.023)
        post('clay',0,0,.124,.045,min(w,d)*.19,n=24)
    asset(code+'_SanVuon',x,y,why=plan)
box('floor',0,0,.029,18,54,.093)
box('grass',0,0,.089,9,52,.056)
path('pave',[(sin(a/4.65)*2.04,a,.141) for a in range(-25,26)],.22,n=6)
asset('A11_VuonTrong',0,130,why='P05 • Vườn giữa hai dãy hành lang.')
# Student parking
group('11  |  Nha xe')
for i in (-1,1):
    ramp('roof',-4.12,4.12,min(0,i*9),max(0,i*9),3.16 if i<0 else 4.22,4.22 if i<0 else 3.16,.123)
    for x in (-3.7,3.7):
        post('rail',x,i*8,0,3.24,.085)
        rod('silver',(x,i*8,2.03),(x,i*6,3.34),.064)
        rod('steel',(x,i*9,3.05),(x,0,4.09),.085)
    for x in even(-3.9,3.9,12):rod('silver',(x,0,4.24),(x,i*9,3.2),.028)
    for x in even(-3.9,3.9,9):box('linen',x,i*6.33,.005,.04,3,.014)
box('navy',0,-9.15,3.06,4.49,.23,.55)
txt('snow','NHÀ XE',0,-9.28,3.08,2.58,.4,.011)
asset('NhaXe_MaiDoi',148,-67,why='P03 • Dãy nhà xe mái tôn, ghép từ mô đun.')
for x in [148,156.4,164.8]:
    for y in [-67,-45,-23,-1]:
        if (x,y)!=(148,-67):place('NhaXe_MaiDoi',x,y)
for x in [-79,-277]:
    for y in [-91,-71]:place('NhaXe_MaiDoi',x,y)
print('Site ready',len(data),flush=True)


# ------- Botanical palette. Each tree is a fully modelled mesh, no crossed pictures.
group('12  |  Cay xanh')
def canopy(variant):
    palettes=[('fern','green','sage','spring'),('green','spring','lime','chart'),('fern','green','spring','sage')]
    colors=palettes[variant]
    post('brown',0,0,0,.5,.59,.396,10)
    rod('bark',(0,0,.43),(.17,0,4.8),.41,.247,10)
    for t in even(0,5.45,7):
        rod('bark',(.05,0,.48),(cos(t)*1.08,sin(t)*1.08,.04),.2,.031,6)
    for j in range(10):
        t=j*2.401+variant;r=(4.56-j*.305)*U(.8,1.09)
        x,y=cos(t)*r,sin(t)*r
        z=6+j*.56+U(-.64,.42)
        a=(.14,0,3.1+j*.168);b=(x*.47,y*.47,z*.78)
        rod('bark',a,b,.182,.102,7);rod('branch',b,(x,y,z),.106,.042,6)
        for sign in [-1,1]:
            X=x+sign*.92*sin(t);Y=y-sign*.92*cos(t)
            rod('bark',b,(X,Y,z-.41),.064,.028,5)
            orb(colors[1],X,Y,z,2.31,2.27,1.94,.27)
            for k in range(11):
                v=U(-1,1);p=U(0,tau);rad=sqrt(1-v*v)*1.82
                cx=X+rad*cos(p);cy=Y+rad*sin(p);cz=z+v*1.63
                col=colors[max(0,min(3,int(1.61+v*1.51+U(-.71,.72))))]
                orb(col,cx,cy,cz,U(.75,1.55),U(.9,1.54),U(.58,1.32),.29)
                for _ in range(4):
                    xx=cx+U(-1,1);yy=cy+U(-1,1);zz=cz+U(-.72,.88)
                    poly(pick([col,colors[2]]),[(xx,yy,zz),(xx+.34,yy-.2,zz+.18),(xx-.11,yy+.26,zz+.27)])
for k in range(3):
    canopy(k);asset('CayTanRong_'+str(k),-50+k*17,-89,why='P03 • Cây tán rộng minh họa, cành lá tự dựng.',scale=.94)
def tree(x,y,r=1):
    place('CayTanRong_'+str(random.randrange(3)),x,y,0,U(-pi,pi),r)
for i in [-1,1]:
    for y in [-87,-77,-67]:
        tree(i*9.22,y,U(.49,.67))
    for x in [19,32,45,56]:
        for y in [-49,-66,-84]:
            if (x==19 and y==-49) or (i==-1 and x!=56 and y==-84):continue
            tree(i*x+U(-2,2),y+U(-1,1),U(.68,1.12))
    for x in (26,46,56):tree(i*x,-30.7,U(.47,.64))
for x,y,r in [(-43,-106,1.52),(-39,-97,1.19),(-14,-105,1.55),(-5,-105,1.1),(-37,-85,1.31),(-30,-79,1.14),(-16,-90,1.28)]:tree(x,y,r)
for a,b,n in [((-302,-106),(-264,-106),4),((-6,-106),(140,-106),13),((-64,-86),(-64,284),30),((63,-86),(63,274),29),((-109,-99),(-109,-22),7),((-279,52),(-70,52),16),((-59,35),(56,35),12),((130,20),(207,20),8),((73,-82),(73,5),9),((141,-87),(141,3),9),((-33,105),(-33,169),7),((26,102),(26,169),7),((-60,282),(74,282),12),((132,39),(132,191),13),((-190,-52),(-190,-19),4),((-150,-46),(-150,-22),4),((-252,-13),(-252,40),6),((-14,195),(14,195),4),((218,91),(202,132),5),((-155,-93),(-155,-59),4),((-115,16),(-115,44),4)]:
    for x,y in zip(even(a[0],b[0],n),even(a[1],b[1],n)):
        tree(x+U(-.75,.75),y+U(-.72,.72),U(.6,1.03))
for _,x,y,w,d in parks:
    for a in [-1,1]:
        tree(x+a*w*(.444 if _=='G7' else .3),y,U(.61,.81))
        if w>15 and _!='G7':tree(x,y+a*d*.35,U(.62,.85))
def palm():
    for j in range(19):
        post('branch' if j<14 else 'green',0,0,j*.474,.482,.229-j*.0048,.21-j*.0048,9)
        post('brown',0,0,j*.474,.041,.234-j*.0048)
    for j in range(17):
        t=j*2.399;dx,dy=cos(t),sin(t)
        length=U(2.54,4.57);height=-2.71+j*.311
        def fr(u,l=0):
            return (dx*u*length+l*dy,dy*u*length-l*dx,8.65+u*height+4*u*(1-u)*1.3)
        path('green',[fr(a) for a in even(0,1,7)],.04,5)
        for sign in [-1,1]:
            for u in even(.086,.95,17):
                b=U(.55,.92)*sin(u*pi)**.6
                q=V(fr(u+.126,b*sign));q.z-=.27
                poly(pick(['green','spring','sage','leaf']),[fr(u),fr(u+.065),q+V((dx*.076,dy*.076,.018)),q])
    for _ in range(5):orb('spring',U(-.3,.31),U(-.31,.3),8.51,.26,.26,.32)
palm()
asset('CauVua',-12.65,-22.91,why='P02 • Hàng cau trước sảnh.')
for i in [-1,1]:
    for x in [12.65,17.51,22.38,27.24,32.12,37,41.84,46.8,51.67]:
        if i<0 and x==12.65:continue
        place('CauVua',i*x,-22.91,0,U(0,tau),U(.92,1.14))
    for y in [46,55,64,73,103,115,128,154,168,179,191]:
        place('CauVua',i*24.1,y,0,U(0,tau),U(.87,1.12))
for variant in range(2):
    if variant==1:
        post('clay',0,0,0,.62,.43,.81,16)
        post('wine',0,0,.59,.115,.86,n=16)
        post('soil',0,0,.71,.026,.78,n=16)
        post('bark',0,0,.71,.88,.093,.05)
    for i in range(20):
        x,y=U(-.77,.77),U(-.68,.68)
        z=U(.29,.64)+variant*1.17
        if variant:rod('bark',(0,0,1.19),(x,y,z),.026,n=5)
        orb(pick(['green','sage','lime']),x,y,z,.48,.46,.49,.19)
        if variant:
            for j in range(4):orb(pick(['flowers','lilac','flowers']),x+U(-.4,.4),y+U(-.41,.36),z+U(.16,.52),.16,.17,.113)
    asset(['BuiXanh','ChauHoaGiay'][variant],-10.5,-30.86+variant*2.32)
for i in [-1,1]:
    for x in even(16,55,31):place('BuiXanh',i*x,-32.71,0,U(0,pi),U(.58,.97))
    for y in even(-94,-62,18):place('BuiXanh',i*6.41,y,.047,0,.62)
    for x in [8.5,18.44,31.43,43.5]:
        place('ChauHoaGiay',i*x,-28.22,0,0,U(1.03,1.41))
    for y in [105,113,121,130,139,147,156]:place('BuiXanh',i*3.4,y,.1)
    for x in [7.88,18.55]:place('ChauHoaGiay',x*i,-43.9,.13)
for x,y in [(-24,-92),(-22,-92),(11,-92),(13,-92),(36,-64),(-44,-57),(-7,160),(7,160),(-12,41),(12,41),(-21,70),(21,70),(-177,19),(-145,19),(119,43),(83,43)]:place('ChauHoaGiay',x,y)
# ------- Urban furniture
group('13  |  Thiet bi ngoai troi')
post('rail',0,0,0,.29,.227,.168)
post('steel',0,0,.29,4.88,.109,.064)
post('rail',0,0,5.12,.26,.14,.24)
post('lamp',0,0,5.38,.54,.21,.17)
post('rail',0,0,5.92,.22,.35,.04)
asset('DenVuon',-5.96,-91,why='P02 • Chiếu sáng sân vườn.')
for i in [-1,1]:
    for y in [-91,-76,-61]:
        if i==1 or y!=-91:place('DenVuon',i*5.96,y)
    for x in [19.4,31.3,45.7,57]:
        for y in [-33.18,-44.12]:place('DenVuon',i*x,y)
    for y in range(-82,268,19):place('DenVuon',i*62.11,y)
    for y in [104,121,137,154]:place('DenVuon',i*4.48,y,.13)
post('rail',0,0,0,.89,.168,.12)
post('steel',0,0,.82,7.24,.121,.059)
path('steel',[(0,0,8),(0,-.31,8.5),(0,-2.42,8.89)],.069)
box('rail',0,-2.71,8.89,.53,1.09,.18);box('lamp',0,-2.71,8.79,.41,.91,.039)
box('red',0,-.16,4.92,1,.083,2.21);star(0,-.208,5.21,.366)
txt('butter','HCM-UTE',0,-.22,4.24,.82,.172,.012)
asset('DenDuong_Co',-51,-114)
for x in range(-291,206,21):
    if min(abs(x+28),abs(x+210),abs(x+51))>10:place('DenDuong_Co',x,-114)
for i in [-1,1]:
    for y in range(-80,221,30):place('DenDuong_Co',i*72,y,ang=-i*pi/2)
for x in [-.71,.71]:
    box('cement',x,0,.22,.145,.47,.44)
    box('cement',x,.203,.64,.132,.098,.54)
box('pave',0,0,.475,1.88,.53,.103)
box('pave',0,.218,.802,1.88,.086,.268)
txt('teal','HCM-UTE',0,.16,.8,.56,.104,.012)
asset('GheDa',-13,-65,.06,pi/2)
for sign in [-1,1]:
    for x in [21,29,38,50]:
        place('GheDa',x*sign,-34,0)
    for y in [-57,-72,-85]:place('GheDa',7.61*sign,y,.069,-sign*pi/2)
    for _,x,y,w,d in parks:place('GheDa',x+sign*w*.23,y-1.86,.139,(-1 if sign<0 else 1)*-pi/2)
post('leaf',0,0,.06,.885,.299,.339,12)
post('green',0,0,.91,.125,.36,.31,12)
post('dark',0,0,1.036,.027,.184,n=12)
box('snow',0,-.319,.58,.295,.034,.272)
asset('ThungRac',-20,-34)
for x,y in [(20,-34),(-8,-57),(8,-57),(-7,-85),(7,-85),(72,-57),(145,-33),(-113,17),(-137,15),(-17,36),(145,-96)]:place('ThungRac',x,y)
for k,cl in enumerate(['red','turquoise','mango','blue','green']):
    post('basalt',0,0,0,.34,.34)
    flag(0,0,.31,9.83,1.5,.96,cl,int(k==0))
    asset('CoSan_'+str(k),-(21+k*4.84),-26.55,why='P02 • Hàng cờ trước tòa trung tâm.')
    place('CoSan_'+str(k),21+k*4.84,-26.55)
for x in [-1.4,1.4]:post('silver',x,0,0,3,.055)
box('navy',0,0,2.07,3.17,.169,1.71)
for j,l in enumerate(['←   KHU E','↑   KHU A • B • C • D','KHU F   →']):
    txt('snow',l,0,-.102,2.58-j*.516,min(len(l)*.143,2.81),.28,.016)
asset('BienChiDuong',-36,-98)
for x,y in [(-60,31),(63,29),(-60,-38),(62,-39),(-62,75)]:place('BienChiDuong',x,y)
box('tile',0,0,2.67,8.18,2.21,.166)
for a in [-3.86,0,3.86]:post('steel',a,.69,0,2.68,.079)
box('g8',0,.81,1.51,7.75,.079,1.87)
box('royal',0,-1.06,2.48,8.19,.13,.33)
txt('snow','TRẠM XE BUÝT    •    VÕ VĂN NGÂN',0,-1.151,2.48,5.18,.21,.015)
asset('TramXeBuyt',21,-114.71)
for i in [-1,1]:place('GheDa',21+i*1.5,-114.74,.069)
print('Trees and outdoor props ready',len(records),flush=True)


# ------- Scooters and street businesses. Vehicles are static props.
group('14  |  Phuong tien')
def wheel(y,z,r):
    ring('rubber',0,y,z,r-.055,.058,'yz',16)
    ring('silver',0,y,z,r-.123,.023,'yz',16)
    rod('rail',(-.071,y,z),(.071,y,z),.071,n=10)
    for t in even(0,tau*.8333,6):rod('steel',(0,y,z),(0,y+cos(t)*(r-.12),z+sin(t)*(r-.12)),.016,n=5)
def fairing(m,sections):
    vs=[];fs=[]
    for j,(y,z,w,h) in enumerate(sections):
        for i in range(10):
            a=tau*i/10;vs.append((w*cos(a),y,z+h*sin(a)))
            if j:
                t=(j-1)*10+i;u=(j-1)*10+(i+1)%10
                fs.append((t,t+10,u+10,u))
    g.add(vs,fs+[tuple(range(10)),tuple(reversed(range(len(vs)-10,len(vs))))],m)
def scooter(col):
    for y in [-.621,.621]:wheel(y,.276,.277)
    for x in [-.089,.089]:
        rod('steel',(x,-.62,.27),(x,-.4,.924),.03)
        rod('rail',(x,.6,.27),(x,.03,.32),.053)
        rod('silver',(x,.64,.27),(x,.56,.63),.032)
        rod('rubber',(x,.55,.64),(x,.61,.4),.052)
        rod('steel',(x,-.46,1.03),(x*3,-.53,1.23),.012)
        orb('rail',x*3.14,-.54,1.24,.093,.036,.058)
    box('rubber',0,0,.318,.39,.77,.096)
    fairing(col,[(-.12,.45,.155,.131),(.14,.5,.223,.203),(.47,.55,.252,.19),(.72,.623,.203,.12),(.85,.692,.108,.061)])
    fairing('rubber',[(.012,.724,.15,.034),(.172,.737,.202,.077),(.64,.793,.217,.078),(.798,.787,.144,.034)])
    fairing(col,[(-.658,.84,.11,.098),(-.491,.68,.259,.276),(-.344,.53,.203,.182),(-.273,.39,.163,.079)])
    fairing(col,[(-.83,.476,.068,.036),(-.601,.547,.118,.047),(-.378,.472,.099,.064)])
    rod('rail',(0,-.515,.695),(0,-.426,1.066),.061)
    rod('rubber',(-.363,-.425,1.043),(.363,-.425,1.043),.027)
    orb(col,0,-.468,1.029,.261,.133,.097)
    orb('paper',0,-.582,1.026,.146,.041,.072)
    box('red',0,.838,.671,.238,.048,.068)
    box('snow',0,.843,.533,.162,.017,.112)
    rod('rail',(.169,.21,.23),(.191,.798,.33),.077,n=9)
    rod('steel',(-.084,.109,.3),(-.245,.12,0),.016)
for j,m in enumerate(['scarlet','navy','linen','dark']):
    scooter(m);asset('XeMay_'+str(j),-51+j*1.13,-142.97,.14,.35)
for x in [148,156.4,164.8,-79,-277]:
    for y in ([-67,-45,-23,-1] if x>0 else [-91,-71]):
        for sign in [-1,1]:
            for xx in even(-3.15,3.15,7):
                if U(0,1)<.76:place('XeMay_'+str(random.randrange(4)),x+xx+U(-.04,.04),y+sign*6.43,0,(pi if sign<0 else 0)+U(-.09,.09))
for x,y,ang in [(-163,15,.11),(77,33,.07),(-50,-36,1.16),(-90,-14,.25),(139,-92,2.24),(-203,-25,.49),(-31,-143,.37),(-12,-143,.26)]:
    for j in range(5):place('XeMay_'+str(random.randrange(4)),x+1.12*j,y,.133 if y<-140 else 0,ang+U(-.07,.16))
# Student shuttle
box('leaf',0,0,1.055,2.42,8.96,1.356)
box('linen',0,0,2.241,2.39,8.85,1.596)
box('snow',0,0,3.08,2.49,9,.17)
for a in [-1,1]:
    for y in [-2.92,2.92]:
        x=a*1.143
        rod('rubber',(x-a*.17,y,.471),(x+a*.14,y,.471),.477,n=16)
        rod('silver',(x+a*.133,y,.471),(x+a*.166,y,.471),.29,n=12)
    for j in range(7):box('g7',a*1.201,(j-3)*1.216,2.248,.05,1.137,1.16)
    box('g7',0,a*4.45,2.26,2.21,.096,1.33)
    box('mango',a*1.22,0,1.43,.044,8.92,.11)
    box('paper',a*.885,-4.507,.936,.43,.077,.23)
    box('red',a*.9,4.497,.973,.24,.046,.37)
box('dark',0,-4.528,2.707,2.18,.067,.412)
txt('mango','08   THỦ ĐỨC',0,-4.573,2.72,1.72,.282)
box('g0',1.231,-3.12,1.644,.096,1.46,2.43)
asset('XeBuyt',39,-118.78,ang=-pi/2)
# ------- Classroom in west A11. Front is local -X (world -Y).
group('15  |  A11  •  Phong hoc mau')
box('oak',0,0,.774,1.89,.532,.057)
box('oak',0,-.227,.619,1.779,.052,.29)
for x in [-.82,.82]:
    for y in [-.185,.185]:box('rail',x,y,.381,.046,.05,.761)
    box('steel',x,0,.044,.067,.528,.061)
box('rail',0,0,.315,1.66,.063,.072)
asset('BanHoc',-13.58,126.4,.328)
box('oak',0,0,.461,1.79,.335,.052)
for x in [-.748,.748]:
    for y in [-.131,.131]:box('rail',x,y,.224,.042,.041,.449)
    box('rail',x,0,.041,.064,.377,.061)
box('rail',0,0,.235,1.55,.062,.065)
asset('GheBang',-13.58,126.95,.328)
for x in [-18.41,-16,-13.58]:
    for y in even(126.4,134.46,7):
        if x!=-13.58 or y!=126.4:
            place('BanHoc',x,y,.328);place('GheBang',x,y+.55,.328)
box('silver',0,0,.783,5.48,.123,1.569)
box('fern',0,-.076,.78,5.39,.047,1.47)
box('silver',0,-.109,.069,5.48,.148,.05)
for i in range(5):box('snow',i*.16,-.14,.128,.082,.022,.023)
txt('paper','HCM-UTE     /     A11',0,-.109,1.264,2.11,.168,.011)
txt('paper','P(A ∩ B) = P(A | B) P(B)',-.79,-.11,.717,2.95,.226,.011)
asset('BangPhan',-16,123.23,1.22,pi)
box('oak',0,0,.488,1.32,.69,.975);box('brown',0,0,.993,1.44,.78,.084)
box('linen',0,-.356,.5,.876,.027,.46);txt('navy','HCM-UTE',0,-.381,.53,.719,.16)
asset('BucGiang',-18.59,124.47,.32,pi)
post('steel',0,0,0,.412,.029);post('tile',0,0,-.083,.165,.134,n=14)
for j in range(3):
    t=tau*j/3;box('tile',.398*cos(t),.398*sin(t),0,.661,.142,.032,t)
asset('QuatTran',-14,128,3.245)
for x,y in [(-18,128),(-14,133),(-18,133)]:place('QuatTran',x,y,3.245)
box('rail',0,0,0,1.42,.32,.058)
box('lamp',0,0,-.039,1.32,.26,.051)
asset('DenTuyp',-13.5,125,3.567)
for x in [-18.5,-16,-13.5]:
    for y in [125,130,135]:
        if (x,y)!=(-13.5,125):place('DenTuyp',x,y,3.567)
for i,y in enumerate([125,129,133,135.7]):
    d=bpy.data.lights.new('DenPhong','AREA');d.energy=360;d.shape='RECTANGLE';d.size=4;d.size_y=2.2
    o=K.link(bpy.data.objects.new('DenPhong',d));o.location=(-16,y,3.43)
    K.evidence(o,'guessed',gen)
# ------- Streetscape. Original shop names. Front towards the campus.
group('16  |  Quan sinh vien')
for j,(name,title,sub,cl,accent) in enumerate([
    ('Com','CƠM SINH VIÊN','CƠM SƯỜN    •    CƠM GÀ    •    CANH', 'scarlet','butter'),
    ('Cafe','CÀ PHÊ  01','CÀ PHÊ PHIN     /     BẠC XỈU','teal','paper'),
    ('Photo','PHOTOCOPY','IN MÀU     •     ĐÓNG TẬP','royal','mango'),
    ('Tra','TRÀ SỮA','TRÀ ĐÀO     •     TRÀ CHANH','orange','paper'),
    ('BanhMi','BÁNH MÌ','BÁNH MÌ NÓNG     /     XÔI MẶN','mango','wine'),
    ('Net','PHÒNG MÁY','GAME     /     INTERNET','navy','aqua')]):
    x=-49.5+j*9
    box('basalt',0,0,-.27,8.99,9,.548);box('floor',0,0,.087,8.92,9,.176);box('chalk',0,4.4,2,8.9,.2,4)
    for i in [-1,1]:
        box('linen',4.35*i,0,2,.17,8.85,4)
        box('rail',4.27*i,-4.51,2,.13,.19,4)
        post('silver',4.03*i,-6.7,0,2.97,.052)
        box('dark',3.97*i,-4.36,1.41,.43,.27,2.88)
    box('chalk',0,0,4,8.9,9,.34)
    for t in range(18):
        ramp(cl if t%2 else 'linen',-4.41+t*.49,-3.92+t*.49,-6.88,-4.5,2.93,3.43,.063)
        box(cl if t%2 else 'linen',-4.165+t*.49,-6.87,2.845,.489,.045,.187)
    box(cl,0,-4.57,4.24,8.91,.36,1.73)
    txt(accent,title,0,-4.783,4.51,6.81,.817,.056)
    txt(accent,sub,0,-4.782,3.87,6.32,.237,.032)
    levels=[2,1,2,2,1,3][j]
    box(pick(['sand','chalk','tile','linen']),0,.34,4.56+levels*1.59,8.83,8.19,levels*3.18+1.12)
    for k in range(levels):
        z=5.28+k*3.18
        glaze(0,-3.84,z+1.47,6.43,2.51,6,2,colors=(7,8,9))
        box('snow',0,-4.26,z+.086,8.78,1.9,.21)
        box('rail',0,-5.11,z+1.18,8.65,.062,.081)
        for a in even(-4.26,4.26,28):box('steel',a,-5.11,z+.666,.051,.052,1.07)
        ac(-3.59,-4.22,z+.59)
    box('roof',0,.14,5.37+levels*3.18,8.97,9.11,.25)
    post('steel',2,1,5.5+levels*3.18,1.78,.807,n=14)
    for y in [-2.21,2.22]:box('lamp',0,y,3.79,4.21,.136,.083)
    box('oak',0,2.49,.682,6.39,1.13,1.08)
    box('linen',0,2.49,1.23,6.55,1.32,.111)
    box(cl,0,4.23,2.29,5.9,.17,1.47)
    txt(accent,title,0,4.11,2.29,4.67,.59)
    asset('Pho_'+name,x,-154.35,.126,pi)
# Outdoor seating
post('steel',0,0,0,.046,.342,n=16);post('silver',0,0,.04,.666,.046)
post('steel',0,0,.69,.065,.507,n=24)
asset('BanInox',-51,-147,.13)
for cl in ['red','blue']:
    box(cl,0,0,.381,.337,.337,.066)
    for i in [-1,1]:
        for j in [-1,1]:
            rod(cl,(i*.163,j*.163,.017),(i*.118,j*.118,.37),.037,n=5)
        box(cl,i*.14,0,.16,.04,.31,.042)
    asset('GheNhua_'+cl,-51+(.71 if cl=='red' else -.71),-147,.13)
for x in [-48,-42,-39,-23,-20,-15,-12]:
    place('BanInox',x,-146.73,.126)
    for a in [.48,2.53,4.57]:place('GheNhua_'+pick(['red','blue']),x+.73*cos(a),-146.73+.73*sin(a),.13,a)
for x in even(-106,-86,6):
    for y in [28,31,34,37]:
        place('BanInox',x,y,.24)
        for a in [-1,1]:place('GheNhua_blue',x+.69*a,y,.24)
post('steel',0,0,0,2.21,.031)
post('basalt',0,0,0,.104,.37,n=10)
for j in range(12):
    a=j*tau/12;b=(j+1)*tau/12
    poly('red' if j%2 else 'linen',[(0,0,2.58),(1.48*cos(a),1.48*sin(a),2.03),(1.48*cos(b),1.48*sin(b),2.03)])
    rod('rail',(0,0,2.563),(1.48*cos(a),1.48*sin(a),2.012),.017)
asset('DuCheNang',-42,-146.01,.13)
for x in [-48,-23,-15]:place('DuCheNang',x,-146.01,.13)
for i in [-1,1]:
    for j in [-1,1]:
        post('silver',i*.84,j*.361,.18,1.71,.032)
        rod('rubber',(i*.84-.036,j*.36,.106),(i*.84+.036,j*.36,.106),.106)
box('steel',0,0,.557,1.72,.778,.816)
box('mango',0,-.402,.561,1.65,.048,.673)
txt('wine','BÁNH MÌ',0,-.44,.563,1.39,.36)
for z in [.98,1.41,1.89]:
    box('silver',0,0,z,1.829,.837,.062)
    if z<1.8:
        for x in even(-.66,.66,6):orb('sand',x,0,z+.139,.121,.33,.107)
box('scarlet',0,0,1.97,2,.95,.138)
asset('XeBanhMi',-16,-144.34,.13,pi)
for x,y in [(-45,-144.9),(-19,-144.9)]:place('XeBanhMi',x,y,.133,pi)
print('Furniture ready',len(records),flush=True)


# ------- Paved entries, landscaped islands, court details
group('17  |  Duong dao va via he')
for x,y,w,d in [(-26,307,55,18),(-19,285,82,8),(52,279,36,5),(60,316,41,13),(84,247,21,9),(40,241,9,19),(-55,194,14,4),(-37,149,8,25),(-37,116,8,21),(-29,181,4,21),(45,179,18,30),(-202,-39,6,29),(-126,-38,34,19),(-249,0,11,36),(-248,-59,4,58),(-190,-69,6,19),(-130,20,6,41),(-156,50,65,6),(-65,-30,2,42),(72,81,3,89),(192,63,12,52),(207,30,18,8),(199,-33,14,72),(151,-88,37,8),(126,149,4,16),(90,154,12,4),(93,124,32,4),(-13,67,9,2),(34,-104,75,4),(103,-97,49,4)]:
    box('cement',x,y,.039,w+.37,d+.37,.129)
    box('grass',x,y,.09,w,d,.064)
for i in [-1,1]:
    box('grass',i*8.94,252,.049,7,21,.13)
    box('grass',i*8.94,219,.05,7,20,.124)
    box('pave',i*32,24,.03,56,2.58,.064)
    box('cement',i*61,-8,.039,2.36,49,.088)
    box('pave',i*6.4,56,.015,2.2,37,.04)
for x,y,w,d in [(-204,-15,171,2.48),(-152,16,66,2.18),(-179,-21,3,62),(135,82,2.43,105),(102,46,50,2.6),(73,169,2.4,72),(107,179,2.03,41),(-42,235,2.13,76),(-43,133,2.08,54),(33,212,2.76,55),(-31,137,2.38,64),(64,200,2.04,117),(171,-41,2.3,78),(7,139,2.92,35),(74,-43,2.21,96),(-57,36,10,2.31)]:
    box('pave',x,y,.011,w,d,.036)
asset('Site_BonCo',0,0,why='M01/P03 • Tiểu cảnh và lối phụ phỏng dựng.',status='guessed')
for x,y in [(-44,306),(-26,306),(-7,305),(49,315),(69,316),(38,240),(86,249),(43,189),(41,171),(-128,-36),(-249,13),(-249,-12),(190,60),(193,83),(199,-20),(199,-46),(199,-63),(161,-89),(138,-89),(9,217),(-8,250),(-6,219),(9,255),(-136,-37)]:
    tree(x,y,.79)
# Sports equipment and rest areas
post('cement',0,0,0,.108,2.83,n=8)
for k in range(8):
    a=k*tau/8;b=(k+1)*tau/8
    post('oak',2.36*cos(a),2.36*sin(a),.102,2.93,.088)
    poly('rust',[(0,0,4.29),(3.09*cos(a),3.09*sin(a),3),(3.09*cos(b),3.09*sin(b),3)])
    rod('wine',(0,0,4.26),(3.09*cos(a),3.09*sin(a),3),.062)
post('oak',0,0,.1,.762,.176)
post('oak',0,0,.84,.11,1.12,n=14)
asset('ChoiTuHoc',-158,-1,.17)
for x,y in [(-47,181),(-43,56),(40,117),(-188,-74)]:place('ChoiTuHoc',x,y,.17)
for j in range(5):
    box('steel',0,.58*j,.18+j*.354,12,.57,.329)
    for x in even(-5.65,5.65,18):
        box('royal' if j%2==0 else 'linen',x,.58*j,.397+j*.354,.512,.452,.131)
        box('royal' if j%2==0 else 'linen',x,.58*j+.19,.585+j*.354,.512,.084,.404)
asset('KhanDai',89,10)
for x in (103,117):place('KhanDai',x,10)
# Computer stations, printer, café supplies
group('18  |  Thiet bi quan va phong may')
box('dark',0,0,.016,.34,.2,.032)
box('rail',0,0,.16,.071,.08,.292)
box('rubber',0,0,.326,.62,.051,.368)
box('g8',0,-.028,.326,.589,.017,.342)
box('dark',0,-.27,.023,.42,.135,.044)
for j in range(5):box('rail',0,-.315+j*.021,.044,.386,.013,.012)
orb('dark',.329,-.262,.027,.046,.079,.04)
asset('MayTinh',-4.5,-156.92,1.414,pi)
for x in [-7,-5.8,-3.2,-2]:place('MayTinh',x,-156.92,1.414,pi)
box('linen',0,0,.474,.81,.81,.942)
for z in [.17,.34,.51]:box('rail',0,-.411,z,.62,.055,.048)
box('dark',0,-.184,.79,.711,.49,.22)
box('silver',0,0,.991,.836,.857,.11)
box('chalk',0,0,1.09,.74,.74,.115)
asset('MayPhoto',-30.5,-152.3,.31,pi);place('MayPhoto',-33,-152.3,.31,pi)
post('paper',0,0,0,.128,.058,.072,12);post('brown',0,0,.127,.004,.062,n=12)
rod('red',(0,0,.121),(.032,0,.23),.005,n=6)
asset('LyCaPhe',-42,-146.73,.881)
for x in [-23,-20,-39,-15,-12]:place('LyCaPhe',x,-146.73,.881)
for x in [-1.1,1.1]:
    post('steel',x,0,0,2.06,.055)
box('navy',0,0,1.27,2.23,.138,1.33)
txt('paper','GIỮ XE SINH VIÊN',0,-.092,1.46,1.98,.312)
txt('mango','P    →',0,-.092,.975,.833,.34)
asset('BangGiuXe',137,-91);place('BangGiuXe',-87,-100)
# Continue the streetscape on both sides with sparse shopfronts.
for n,x in enumerate([-58.5,-67.5,-76.5,-85.5,4.5,13.5,22.5,31.5]):
    place(['Pho_Tra','Pho_Net','Pho_Cafe','Pho_Com'][n%4],x,-154.35,.126,pi)
for x in [-94,-83,-62,3,15,30,51,70,94,133]:
    tree(x,-143.4,.86)
for x in [-94,-62,6,32,54]:place('DenDuong_Co',x,-142.5,.126,pi)
print('Final count',len(data),len(records),flush=True)
exec(compile((here/'finish.py').read_text(encoding='utf8'),'finish.py','exec'))

