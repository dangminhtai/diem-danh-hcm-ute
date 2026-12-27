"""Offline level compiler. glTF coordinates are metres, +Y up, forward is -Z."""
import math, struct, json, random
from pathlib import Path
from collections import defaultdict
from contextlib import contextmanager
import numpy as np
from math import pi,cos,sin,sqrt,atan2,tau
root=Path(__file__).resolve().parents[1]
models=root/'Game'/'Models'

def unit(v):
    l=sqrt(sum(t*t for t in v)) or 1
    return tuple(t/l for t in v)
def cross(a,b):return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def sub(a,b):return tuple(i-j for i,j in zip(a,b))
def add(a,b):return tuple(i+j for i,j in zip(a,b))
def mul(a,d):return tuple(i*d for i in a)
def rot(v,ang):
    x,y,z=v
    c,s=cos(ang),sin(ang)
    return (x*c+z*s,y,z*c-x*s)
class Batch:
    def __init__(self):
        self.pos=[];self.norm=[];self.uv=[];self.ix=[]
    def face(self,points,normals,uv):
        k=len(self.pos)
        self.pos.extend(points);self.norm.extend(normals);self.uv.extend(uv)
        for i in range(1,len(points)-1):self.ix.extend([k,k+i,k+i+1])
    def insert(self,p,n,uv,ix):
        k=len(self.pos);self.ix.extend((ix.astype(np.int64)+k).tolist())
        self.pos.extend(p.tolist());self.norm.extend(n.tolist());self.uv.extend(uv.tolist())
class Geo:
    def __init__(self):
        self.batches=defaultdict(lambda:defaultdict(Batch))
        self.meta={k:[] for k in ['solid','sign','light','use','fx','prop']}
        self.section='Base'
        self.origin=(0,0,0);self.yaw=0
        self.palette={}
    def w(self,p):return add(self.origin,rot(p,self.yaw))
    @contextmanager
    def local(self,x,y,z,a=0):
        origin,yaw=self.origin,self.yaw
        self.origin=self.w((x,y,z));self.yaw+=a
        yield
        self.origin,self.yaw=origin,yaw
    def batch(self,m):return self.batches[self.section][m]
    def solid(self,x,y,z,w,h,d,a=0):
        self.meta['solid'].append([*self.w((x,y,z)),w,h,d,a+self.yaw])
    def sign(self,text,x,y,z,size,color='ivory',a=0,angle=0,face='bold',lit=False):
        self.meta['sign'].append([text,*self.w((x,y,z)),size,color,a+self.yaw,angle,face,lit])
    def light(self,x,y,z,color,energy,radius,mode='steady',shadow=False,cone=0,pitch=-90,a=0):
        self.meta['light'].append([*self.w((x,y,z)),color,energy,radius,mode,shadow,cone,pitch,a+self.yaw])
    def use(self,key,x,y,z,a=0,r=2.0):
        self.meta['use'].append([key,*self.w((x,y,z)),a+self.yaw,r])
    def fx(self,key,x,y,z,a=0):
        self.meta['fx'].append([key,*self.w((x,y,z)),a+self.yaw])
    def prop(self,key,x,y,z,a=0):
        self.meta['prop'].append([key,*self.w((x,y,z)),a+self.yaw])
    def polygon(self,m,points,uv=None,normals=None,scale=1):
        pts=[self.w(p) for p in points]
        if normals is None:
            normal=unit(cross(sub(pts[1],pts[0]),sub(pts[2],pts[0])))
            normals=[normal]*len(pts)
        else:normals=[rot(n,self.yaw) for n in normals]
        if uv is None:
            n=normals[0];axis=max(range(3),key=lambda i:abs(n[i]))
            uv=[((z if axis==0 else x)/scale,(z if axis==1 else -y)/scale) for x,y,z in pts]
        self.batch(m).face(pts,normals,uv)
    def box(self,m,x,y,z,w,h,d,a=0,solid=False,scale=1):
        if solid:self.solid(x,y,z,w,h,d,a)
        center=self.w((x,y,z)); ang=self.yaw+a
        pts=[add(center,rot((i*w/2,j*h/2,k*d/2),ang)) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
        b=self.batch(m)
        for face,normal,u,v in [
            ((4,5,7,6),(0,0,1),w,h),((1,0,2,3),(0,0,-1),w,h),
            ((5,1,3,7),(1,0,0),d,h),((0,4,6,2),(-1,0,0),d,h),
            ((6,7,3,2),(0,1,0),w,d),((0,1,5,4),(0,-1,0),w,d)]:
            p=[pts[i] for i in face];n=rot(normal,ang)
            U,V=(center[0]+center[2]*.41)*.37/scale,(center[1]-.28*center[2])/scale
            uv=[(U,V),(U+u/scale,V),(U+u/scale,V-v/scale),(U,V-v/scale)]
            b.face(p,[n]*4,uv)
    def rod(self,m,a,b,r,r2=None,n=10,cap=True,scale=1):
        if r2 is None:r2=r
        diff=sub(b,a);l=sqrt(sum(x*x for x in diff))
        if l<.00001:return
        direction=unit(diff)
        u=unit(cross(direction,(1,0,0) if abs(direction[0])<.85 else (0,0,1)))
        v=cross(direction,u)
        normals=[add(mul(u,cos(i*tau/n)),mul(v,sin(i*tau/n))) for i in range(n)]
        p=[add(a,mul(t,r)) for t in normals];q=[add(b,mul(t,r2)) for t in normals]
        for i in range(n):
            j=(i+1)%n;f=tau*r/n/scale
            self.polygon(m,[p[i],p[j],q[j],q[i]],[(i*f,0),((i+1)*f,0),((i+1)*f,-l/scale),(i*f,-l/scale)], [normals[i],normals[j],normals[j],normals[i]])
        if cap:
            self.polygon(m,p[::-1],scale=scale);self.polygon(m,q,scale=scale)
    def line(self,m,pts,r,n=6):
        for a,b in zip(pts,pts[1:]):self.rod(m,a,b,r,n=n,cap=False)
    def orb(self,m,x,y,z,w,h,d,seg=14,rings=9):
        def sample(i,j):
            a=tau*i/seg;t=pi*(j/rings-.5)
            f=(cos(t)*sin(a),sin(t),cos(t)*cos(a))
            return ((x+w*f[0],y+h*f[1],z+d*f[2]),unit((f[0]/w,f[1]/h,f[2]/d)),(i/seg,1-j/rings))
        for i in range(seg):
            for j in range(rings):
                p,n,u=zip(*(sample(a,b) for a,b in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]))
                self.polygon(m,p,u,n)
    def write(self,name,meta=True):
        j={'asset':{'version':'2.0','generator':'Diem Danh / level compiler'},'scene':0,'scenes':[{'nodes':[]}],
           'nodes':[],'meshes':[],'accessors':[],'bufferViews':[],'buffers':[],'materials':[]}
        buf=bytearray();mats={};tris=0
        def array(data,kind):
            i=len(j['accessors'])
            v=np.array(data,dtype='<u4' if kind=='SCALAR' else '<f4')
            a={'bufferView':i,'componentType':5125 if kind=='SCALAR' else 5126,'count':len(v),'type':kind}
            if kind=='VEC3':a.update(min=v.min(0).tolist(),max=v.max(0).tolist())
            j['bufferViews'].append({'buffer':0,'byteOffset':len(buf),'byteLength':v.nbytes,'target':34963 if kind=='SCALAR' else 34962})
            buf.extend(v.tobytes());j['accessors'].append(a)
            return i
        for group,batches in self.batches.items():
            entries=list(batches.items())
            for chunk in range(0,len(entries),23):
                part=group if chunk==0 else group+'_'+str(chunk)
                index=len(j['nodes']);j['nodes'].append({'name':part,'mesh':index})
                j['scenes'][0]['nodes'].append(index)
                mesh={'name':part,'primitives':[]};j['meshes'].append(mesh)
                for m,b in entries[chunk:chunk+23]:
                    if not b.pos:continue
                    if m not in mats:
                        mats[m]=len(mats);c=self.palette.get(m,[.52,.52,.52,1])
                        j['materials'].append({'name':m,'doubleSided':True,'pbrMetallicRoughness':{'baseColorFactor':c,'metallicFactor':0,'roughnessFactor':.7}})
                    mesh['primitives'].append({'material':mats[m],'attributes':{'POSITION':array(b.pos,'VEC3'),'NORMAL':array(b.norm,'VEC3'),'TEXCOORD_0':array(b.uv,'VEC2')},'indices':array(b.ix,'SCALAR')})
                    tris+=len(b.ix)//3
        j['buffers']=[{'byteLength':len(buf)}]
        raw=json.dumps(j,separators=(',',':')).encode();raw+=b' '*((-len(raw))%4)
        with (models/(name+'.glb')).open('wb') as file:
            file.write(struct.pack('<4sIII4s',b'glTF',2,28+len(raw)+len(buf),len(raw),b'JSON'));file.write(raw)
            file.write(struct.pack('<I4s',len(buf),b'BIN\0'));file.write(buf)
        print(name, len(j['nodes']),'meshes',tris,'triangles',len(buf)//1024,'KiB', {k:len(v) for k,v in self.meta.items()},flush=True)
        if meta:(models/(name+'.json')).write_text(json.dumps(self.meta,ensure_ascii=False,separators=(',',':')),encoding='utf8')
class Source:
    """Read original HCM-UTE glTF primitives without mutating or re-exporting the .blend."""
    def __init__(self):
        self.b=(root.parent/'HCM_UTE.glb').read_bytes()
        n=struct.unpack_from('<I',self.b,12)[0];self.base=28+n
        self.j=json.loads(self.b[20:20+n])
        self.library={nd['name']:nd for nd in self.j['nodes']}
    def read(self,i):
        a=self.j['accessors'][i];v=self.j['bufferViews'][a['bufferView']]
        size={'SCALAR':1,'VEC3':3,'VEC2':2}[a['type']]
        dtype={5126:'<f4',5125:'<u4',5123:'<u2',5121:'B'}[a['componentType']]
        return np.frombuffer(self.b,dtype,a['count']*size,self.base+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,size)
    def put(self,g,name,here=None,angle=None,skip=(),remap=None):
        nd=self.library[name]
        if here is None:here=nd.get('translation',[0,0,0])
        if angle is None:
            q=nd.get('rotation',[0,0,0,1]);angle=2*atan2(q[1],q[3])
        ang=angle+g.yaw;c,s=cos(ang),sin(ang)
        R=np.array([[c,0,-s],[0,1,0],[s,0,c]])
        for p in self.j['meshes'][nd['mesh']]['primitives']:
            mat=self.j['materials'][p['material']]; key=mat['name'][2:]
            if key in skip:continue
            m=(remap or {}).get(key,'M_'+key)
            g.palette[m]=mat['pbrMetallicRoughness'].get('baseColorFactor',[1,1,1,1])
            att=p['attributes']
            pos=self.read(att['POSITION'])*nd.get('scale',[1,1,1])@R+g.w(here)
            normal=self.read(att['NORMAL'])@R
            uv=self.read(att['TEXCOORD_0']);ix=self.read(p['indices']).ravel()
            g.batch(m).insert(pos,normal,uv,ix)
