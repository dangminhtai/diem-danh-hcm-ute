"""Outdoor structures in the A1 metric frame. The .blend and the game use this geometry.
XZ is the ground, +Z faces Võ Văn Ngân. See Source/field/README.md for evidence."""
from mesh import Geo, Source, root, models, np, json, pi, sin, cos, atan2, tau
import random
from contextlib import contextmanager
from math import hypot

source = json.loads((root.parent/'Source/field/footprints.json').read_text('utf8'))
def geo(i):
    return source['ways'][str(i)]['points']

def compile_site(assets):
    global g,s,rng,shapes,marks,cover
    g,s,rng=Geo(),assets,random.Random(217)
    shapes,marks,cover=[],{},[]
    g.meta.update(shapes=shapes,refs=marks,cover=cover,roads=[],credit=source['attribution'])
    g.palette.update(vertexblue=[.018,.15,.36,1],sea=[.028,.26,.26,1],ochre=[.69,.45,.19,1],terracotta=[.5,.14,.052,1],zinc=[.18,.32,.31,1],chalkblue=[.36,.55,.62,1])
    grounds()
    atria()
    teaching()
    workshops()
    food()
    sports()
    landscape()
    entrance_context()
    g.write('Grounds')

def section(name,ref):
    g.section=name
    marks[name]=ref

def rect(x,z,w,d,kind='building',a=0):
    q=[]
    for dx,dz in [(-1,-1),(1,-1),(1,1),(-1,1)]:
        u,v=dx*w/2,dz*d/2
        X,y,Z=g.w((x+u*cos(a)+v*sin(a),0,z-u*sin(a)+v*cos(a)))
        q.append([round(X,3),round(Z,3)])
    shapes.append([q,kind])
    if kind=='roof':cover.append(q)
def wall(x,z,w,d,h=6,mat='stucco'):
    g.box(mat,x,h/2,z,w,h,d,solid=True)
    rect(x,z,w,d)
def strip(a,b,width,height,y,mat,solid=False):
    x,z=a;X,Z=b
    g.box(mat,(x+X)/2,y,(z+Z)/2,hypot(X-x,Z-z),height,width,atan2(z-Z,X-x),solid)
def road(points,width,paint=True):
    g.meta['roads'].append([points,width])
    for i,(a,b) in enumerate(zip(points,points[1:])):
        x,z=a;X,Z=b
        length=hypot(X-x,Z-z)
        if length<.1: continue
        with g.local(x,0,z,atan2(z-Z,X-x)):
            g.box('asphalt',length*.5,-.016+i*.0001,0,length+1,.056,width)
            if paint:
                for j in range(2,int(length)-1,5):
                    g.box('ochre',j,.016,0,2,.006,.12)
                for k in [-1,1]:
                    g.box('sheet',length/2,.015,k*(width/2-.17),length,.004,.096)
                    g.box('cement',length/2,.033,k*(width/2+.05),length,.105,.24)
def crossing(x,z,a=0):
    with g.local(x,0,z,a):
        for i in range(-4,5):g.box('sheet',i*.87,.027,0,.43,.01,3.55)
def grounds():
    section('Terrain','OSM 218273808 • campus base')
    g.box('asphalt',-25,-.1,-105,580,.18,580)
    # Street markings at the playable street bay outside the gate.
    for x in range(-75,38,7):g.box('ochre',x,.009,145,3,.015,.14)
    for x in [-61,-9]:
        for z in range(132,154,2):g.box('sheet',x,.009,z,4.2,.013,.78)
    boundary=geo(218273808)[:-1]
    # The gate occupies the kink in the source boundary. Attach the western
    # fence to the masonry, then enclose the story's street spawn on 3 sides.
    ring=boundary[:2]+[[-37.14,142.6],[-37.14,144.],[-19.,144.],[-19.,134.],[-20.8,134.],[-20.8,126.75]]+boundary[4:]
    # Centre the E opening over the OSM entrance node. Move the fence
    # subdivision slightly west so the entire opening lies in segment 1.
    ring[1]=[-210,158.74]
    g.meta['border']=ring
    # Gates are on the intersection of the road axis with the fence. B is
    # beside the dormitory, separated from the workshop entrance.
    gates={1:[(-198,'E','VÕ VĂN NGÂN')],9:[(232.4,'F','LÊ VĂN CHÍ')],11:[(117.8,'KỸ XƯỞNG','LÊ VĂN CHÍ'),(91.3,'B','LÊ VĂN CHÍ')]}
    for n,(p,q) in enumerate(zip(ring,ring[1:]+ring[:1])):
        x,z=p;dx,dz=q[0]-x,q[1]-z
        if n in (2,3,4,5,6):continue
        length=hypot(dx,dz)
        a=atan2(-dz,dx)
        section('Boundary_%02d'%n,'OSM 218273808 • gate positions inferred from roads + fig. 1')
        with g.local(x,0,z,a):
            g.solid(length/2,1,0,length+.25,2.4,.52)
            pieces=[];lo=0
            for gx,code,street in gates.get(n,[]):
                mid=(gx-x)/dx*length
                assert 5<mid<length-3,(n,mid,length)
                half=min(5.6,mid-1,length-mid-.45)
                pieces.append((lo,mid-half));lo=mid+half
                with g.local(mid,0,0):
                    # The inward face is local -Z for this winding.
                    for k in [-1,1]:
                        g.box('brick',k*half,1.66,0,.83,3.32,1.02)
                        g.box('cement',k*half,3.28,0,1.01,.21,1.17)
                        g.box('lampcold',k*half,3.51,0,.49,.26,.56)
                    for y in [.32,1.2,2.06]:g.box('iron',0,y,0,half*2,.1,.1)
                    for xx in np.arange(-half+.31,half,.21):g.box('iron',xx,1.18,0,.055,2.16,.057)
                    g.box('file',0,1.52,-.1,4.55,1.16,.12)
                    g.sign('CỔNG '+code,0,1.74,-.176,.395,'ivory',pi,0,'bold',True)
                    g.sign(street+'   /   ĐÃ ĐÓNG',0,1.27,-.178,.205,'amber',pi,0,'bold',True)
                    g.light(0,3.4,-1,'red',3.3,8,'blink')
                    g.meta.setdefault('gates',{})[code]=[round(t,2) for t in g.w((0,0,0))[::2]]
            pieces.append((lo,length))
            for start,end in pieces:
                if end-start<.2:continue
                c=(start+end)/2;w=end-start
                g.box('brick',c,.34,0,w,.68,.44)
                for y in [.68,2.12]:g.box('cement',c,y,0,w,.12,.53)
                for xx in np.linspace(start,end,2+int(w/4)):g.box('stucco',xx,1.15,0,.32,2.3,.48)
                for xx in np.arange(start,end,.31):g.box('iron',xx,1.4,0,.034,1.47,.04)
    # Close just the sides of the gate bay. The two open lanes stay free.
    for x,z,d in [(-37.12,136,17),(-20.86,131,6.2)]:
        g.box('iron',x,.75,z,.16,1.5,d,solid=True)
        g.box('redink',x,1.39,z,.17,.11,d)
    g.solid(-19.9,1,134,2,2,.24)
    section('Roads','OSM service roads • widths interpreted from 021, 037, 053, 079, 111')
    for wid in source['groups']['roads']:
        points=geo(wid)
        if wid==32577427:points=points[1:]
        if wid==224492699:points=[[-29.5,127]]+points[1:]
        if wid==607291206:continue # semicircular forecourt takes precedence
        foot=wid in (293328210,849427488)
        road(points,4 if foot else (9 if wid in (256497912,32587062,607291204,224492699) else 7.25),not foot)
    for line in [[(-72,36),(-73,-29),(-73,-190),(-73,-285),(-32,-286)], [(-73,-191),(4,-202),(77,-201)],[(77,-252),(74,-267),(32,-289),(-32,-286)],[(77,-252),(77,-313)],[(-199,131),(-180,131),(-177,91),(-166,36)]]:
        road(line,5.2,False)
    for x,z,a in [(-29,117,0),(-18,103.4,pi/2),(71,40,0),(-73,29,0),(-202,128,.06),(90,-28,pi/2),(77,-118,0),(77,-274,0),(215,-27,pi/2),(-73,-118,0)]:
        crossing(x,z,a)
    for x in [-31,-23]:g.box('sheet',x,.027,121,.14,.012,4.1)
    rect(0,0,34.6,39)
    g.solid(0,8,0,28.2,16,38.5)

def arch(w,d,eave,rise,material):
    for i in range(16):
        def point(k):
            t=k/8-1
            return w*t/2,eave+rise*(1-t*t)
        x,y=point(i);X,Y=point(i+1)
        g.polygon(material,[(x,y,d/2),(X,Y,d/2),(X,Y,-d/2),(x,y,-d/2)])
        for z in np.linspace(-d/2,d/2,2+int(d/5)):
            g.rod('enamel',(x,y-.08,z),(X,Y-.08,z),.082,n=5,cap=False)
        if i%2==0:g.box('metal',x,y-.024,0,.065,.098,d)

def picnic(x,z):
    with g.local(x,0,z):
        for side in (-1,1):
            for end in (-1,1):
                g.rod('iron',(.91*end,.08,side*.58),(.91*end,.76,-side*.25),.051,n=5)
            g.box('table',0,.465,.73*side,2.53,.105,.32)
            g.box('iron',0,.39,.73*side,2.25,.07,.09)
        for k in range(-2,3):g.box('table',0,.813,k*.158,2.6,.092,.149)
        g.solid(0,.441,0,2.57,.882,1.78)

def atria():
    for side,front,rear in [(-1,2,3),(1,4,5)]:
        cx=side*40.3
        # The white classroom wings have a covered central light well.
        for number,z in [(front,12.5),(rear,-11.1)]:
            section('A%d_gallery'%number,'OSM 527116693–696 • tour 015/038 • aerial 2024')
            with g.local(cx,0,z):
                s.put(g,'A%d_CanhGiangDuong'%number,(0,0,0),0)
                rect(0,0,44,13.5)
                g.solid(0,7,.6,43.6,14,9.6)
                for k in [-1,1]:
                    for x in np.linspace(-21.52,21.52,9):
                        g.solid(x,3,k*6.67,.55,6,1.06)
                inside=-1 if number==front else 1
                g.box('stucco',0,3.8,inside*6.67,43.95,.93,.24)
                for x in [-13.,13.]:
                    g.sign('A%d'%number,x,3.77,inside*6.824,.79,'ink',pi if inside<0 else 0)
                    g.light(x,3.31,inside*6.97,'moon',2.6,8.6,'blink' if x==13 and side==1 else 'steady')
        section('Atrium_A%d_A%d'%(front,rear),'015/038 • benches, translucent barrel vault, plant troughs, bridge levels')
        with g.local(cx,0,.63):
            g.box('tile',0,.008,0,44,.077,10.84)
            rect(0,0,44,10.2,'roof')
            for dz in [-4.6,4.6]:g.box('iron',0,.049,dz,44,.017,.31)
            for u in [-15,-7,1,9,17]:
                for k in [-1,1]:picnic(u,k*2.65)
            for u in [-11,-3,5,13]:
                g.box('cement',u,.43,0,1.16,.79,1,solid=True)
                g.box('ink',u,.843,0,1.1,.046,.94)
                for i in range(9):
                    angle=i*2.4
                    g.rod('leaf1',(u,.83,0),(u+.54*cos(angle),1.12+.065*i,.54*sin(angle)),.115,.025,n=5)
            with g.local(0,0,0,pi/2):arch(11.1,44,19.7,1.8,'chalkblue')
            for x in (-side*21,side*20):
                for y in range(1,5):
                    g.box('stucco',x,3.75*y,0,4.1,.34,11.15)
                    for end in [-1,1]:g.box('stucco',x+end*1.94,3.75*y+.55,0,.16,1.08,11.15)
            g.box('stucco',-side*24,9.5,0,5.3,19,10.7,solid=True)
            for x in [-16,0,16]:
                g.box('lampcold',x,3.51,4.99,1.67,.062,.17)
                g.light(x,3.36,4.51,'teal',2.9,9.1)
            g.sign('A%d     /     A%d'%(rear,front),side*22.16,3.64,0,.55,'ivory',side*pi/2,0,'bold',True)
        if side<0:
            section('Beehive','099 • west facade, marker over basement access')
            g.box('file',-62.56,3.33,.55,.32,.82,6.5)
            g.sign('BEEHIVE',-62.74,3.34,.55,.53,'amber',-pi/2,0,'bold',True)
            g.light(-63.3,3.2,.6,'amber',4,9)

def gallery(name,x,z,w,d,floors,reference,a=0,skin='brick',label='',solid_rails=False):
    section(name,reference)
    with g.local(x,0,z,a):
        step=3.61
        h=step*floors
        n=max(2,round(w/4.4))
        span=(w-.5)/n
        wall(0,0,w,d-3.65,h,skin)
        g.box('cement',0,.011,0,w,.08,d)
        g.box('metal',0,h+.24,0,w+.65,.21,d+.84)
        g.box('stucco',0,h+.06,0,w+.32,.21,d+.34)
        # Dark vents and a stairwell window on the end returns.
        for side in [-1,1]:
            for j in range(floors):
                g.box('glass',side*(w/2+.05),j*step+1.78,0,.14,1.74,d*.31)
                for k in [-1,0,1]:g.box('enamel',side*(w/2+.14),j*step+1.78,k*d*.084,.08,1.8,.055)
        for side in [-1,1]:
            with g.local(0,0,0,0 if side==1 else pi):
                outer=d/2-.16
                f=d/2-1.82
                for i in range(n+1):
                    X=-w/2+.25+i*span
                    g.box('stucco',X,h/2,outer,.37,h,.42,solid=True)
                for j in range(floors):
                    y=j*step
                    g.box('stucco',0,y+step-.085,outer-.84,w,.32,2.52)
                    if j:
                        g.box('stucco',0,y+(.51 if solid_rails else .22),outer,w,1.05 if solid_rails else .52,.185)
                        g.box('enamel',0,y+1.134,outer,w,.074,.07)
                        if not solid_rails:
                            for k in range(n*9):
                                g.box('iron',(k/(n*9)-.5)*(w-.35),y+.81,outer,.041,.67,.044)
                    for i in range(n):
                        X=(i-(n-1)/2)*span
                        if i%3==1:
                            g.box('door',X,y+1.39,f,1.63,2.78,.11)
                            g.box('glass',X,y+2.28,f+.06,1.45,.79,.04)
                            g.box('enamel',X,y+1.16,f+.07,.048,2.31,.05)
                            g.box('file',X-1.22,y+2.3,f+.039,.59,.29,.085)
                        else:
                            g.box('glass' if rng.random()>.035 else 'window',X,y+1.86,f,span*.78,1.91,.096)
                            for k in [-1,0,1]:g.box('enamel',X+k*span*.196,y+1.87,f+.067,.06,1.91,.077)
                            g.box('cement',X,y+.894,f+.056,span*.82,.108,.227)
                            g.box('enamel',X,y+2.53,f+.076,span*.8,.072,.089)
                g.box('file',0,3.51,outer+.29,min(w-.5,9),.947,.17)
                g.sign(label or name,0,3.51,outer+.39,.38 if len(label)>11 else .59,'ivory',0,0,'bold',True)
                g.box('lampcold',0,3.05,outer+.131,1.57,.095,.13)
                g.light(0,2.87,outer+.45,'sick',3.45,9.1,'blink' if side<0 else 'steady')

def teaching():
    # Multipolygon 3235987 is separated at the courtyards and walk-throughs.
    gallery('A6',3,-60.7,41,28,2,'239828237 • Fig.1 • 039 (interior)',label='HỘI TRƯỜNG LỚN',solid_rails=True)
    g.box('cement',3,4.02,-44,19.73,.47,5.98)
    for x in (-5,11):g.box('brick',x,2,-42,.58,4,.58,solid=True)
    g.box('glass',3,1.64,-44.85,16,3.3,.21,solid=True)
    gallery('A_West',-47,-89,42,30,3,'239828237 • Fig.1',label='KHU A')
    gallery('A_East',45,-92,38,21,2,'239828237 • Fig.1',label='KHU A')
    gallery('A11_W',-11.3,-135.7,58,14.4,2,'239828233/237 • 103/115',-pi/2,label='KHU A')
    gallery('A11_E',19,-135.7,58,14.4,2,'239828233/237 • 103/115',pi/2,label='KHU A')
    gallery('Library',4,-181.6,44.8,31.5,2,'239828237 • 034/115 • Fig.1',label='THƯ VIỆN')
    section('A11_Bridges','103/115 • courtyard + raised rails + library landing')
    for z in [-110,-137,-163]:
        g.box('tile',4,.026,z,20,.122,3.1)
        for k in (-1,1):
            g.box('enamel',4,.94,z+1.44*k,16,.07,.07)
            for x in np.arange(-4,12,.52):g.box('enamel',x,.51,z+1.44*k,.038,.88,.043)
            g.solid(4,.52,z+1.44*k,16,1,.095)
        g.box('stucco',4,3.61,z,16,.24,3.04)
        g.box('lampcold',4,3.46,z,1.63,.054,.16)
        g.light(4,3.34,z,'moon',2.6,6.2)
    for z in (-123,-150):
        g.box('ground',4,0,z,13.2,.13,19)
        rect(4,z,13.2,19,'park')
    gallery('B_W',-14.8,-241,70,16.4,3,'239828234 • 070',-pi/2,skin='stucco',label='KHU B',solid_rails=True)
    gallery('B_E',24.9,-240,68,15.4,3,'239828234 • 070',pi/2,skin='stucco',label='KHU B',solid_rails=True)
    gallery('B_Cross',5.2,-238,23.5,15,3,'239828234 • 070',skin='stucco',label='KHU B',solid_rails=True)
    gallery('C',-48,-239,81,16.8,4,'239828235 • 037/110',pi/2,label='KHU C')
    gallery('D',-48,-137.4,56.5,16,4,'239828238 • 073/110',pi/2,label='KHU D')
    gallery('Infirmary',43,-274,22,13.6,1,'Fig.1 • 012/062 • inferred footprint',pi/2,label='TRẠM Y TẾ')
    gallery('Offices',55,-237,24,17,2,'305448092 • Fig.1',label='KHU B')
    gallery('A_EastOffice',39,-177,11,20,2,'305448091 • Fig.1',label='KHU A')
    gallery('B_Lab',77,-286,32,16,2,'305448094 • Fig.1',label='THÍ NGHIỆM')
    gallery('Dorm_D',34,-306.2,63,10,5,'239828236 • Fig.1 • 088 (interior)',label='KÝ TÚC XÁ D')
    gallery('Dorm_D_return',-3,-317,27,9,5,'239828236 • Fig.1',-1.04,label='KTX D')
    section('CoveredCourt','Fig.1 + 2024 aerial • arched sheet roof')
    with g.local(46,0,-56):
        arch(32,38,7.55,4.1,'enamel')
        rect(0,0,32,38,'roof')
        g.box('tile',0,.018,0,32,.056,38)
        for i in range(8):
            for k in [-1,1]:
                g.box('iron',k*15.72,3.8,-19+i*38/7,.38,7.6,.38,solid=True)
                g.box('cement',k*15.72,.55,-19+i*38/7,.78,1.1,.78)
        for Z in [-13,0,13]:
            g.box('lampcold',0,9.56,Z,2.1,.15,.23)
            g.light(0,8.6,Z,'teal',4,15,'blink')

def shed(name,x,z,w,d,ref,a=0,h=6.4,paint='zinc'):
    section(name,ref)
    with g.local(x,0,z,a):
        wall(0,0,w,d,h,paint)
        for side in [-1,1]:
            # Folded sheet ridges, louvres, steel shutters, gable vents.
            k=side*(w/2+.04)
            g.polygon('metal',[(0,h+1.8,d/2+.55),(k*1.04,h,d/2+.55),(k*1.04,h,-d/2-.55),(0,h+1.8,-d/2-.55)][::side])
            for dz in np.linspace(-d/2,d/2,int(d/3)+1):
                g.box('iron',k,h/2,dz,.135,h,.145)
                g.rod('enamel',(k*1.04,h+.036,dz),(0,h+1.83,dz),.046,n=4,cap=False)
            with g.local(0,0,0,pi if side<0 else 0):
                f=d/2+.02
                g.polygon(paint,[(-w/2,h,f),(w/2,h,f),(0,h+1.82,f)])
                g.box('metal',0,2.3,f,6,4.6,.115)
                for y in np.arange(.35,4.57,.25):g.box('iron',0,y,f+.064,6,.049,.078)
                for k in [-1,1]:
                    for y in [1.7,3.4]:g.box('glass',k*(w/4+1.48),y,f,w/2-3.8,1.14,.074)
                    g.box('cement',k*3.12,2.45,f,.26,4.9,.44)
                g.box('file',0,5.38,f+.13,6.83,.84,.26)
                g.sign(name.replace('_',' '),0,5.38,f+.28,.42,'ivory',0,0,'bold',True)
                g.box('lampcold',0,4.81,f+.38,1.3,.1,.15)
                g.light(0,4.55,f+.8,'teal',2.35,9,'blink')
def workshops():
    section('E1','239935697 • 101/134 • orange spandrels, five white fins, glazed canopy')
    with g.local(-162,0,-21.5):
        wall(0,-3.1,52.6,15.55,16.6,'stucco')
        for x,w in [(-17.77,17),(13.84,24.89)]:wall(x,7.33,w,6.21,16.6,'stucco')
        for x,w,z in [(-17.77,17,10.45),(13.84,24.89,10.45),(-3.93,10.4,4.73)]:
            n=round(w/4.4)
            for j in range(4):
                y=j*4.08
                g.box('terracotta',x,y+.67,z,w,1.3,.13)
                for i in range(n):
                    xx=x+(i+.5-n/2)*w/n
                    g.box('glass',xx,y+2.61,z,w/n-.49,2.45,.089)
                    for v in range(7):
                        g.box('enamel',xx,y+1.72+.31*v,z+.071,w/n-.44,.05,.07)
                    g.box('stucco',xx-w/n/2,y+2.11,z,.34,4.16,.6)
            g.box('stucco',x,16.76,z,w,.5,1.82)
        for j in range(5):g.box('stucco',-9+j*2.63,10.63,9.48,.28,13.84,.48)
        g.box('vertexblue',-3.85,6.98,9.83,11.2,1.46,.25)
        g.sign('KHOA CƠ KHÍ CHẾ TẠO MÁY',-3.85,7,10,.63,'ivory',0,0,'bold',True)
        g.box('sea',-4,4.41,9,12,.21,8.33)
        for i in range(8):g.box('enamel',-9.6+i*1.6,4.46,9,.063,.13,8.34)
        g.box('glass',-4,1.69,4.93,7.32,3.38,.13)
        g.light(-4,4,8,'moon',5,10)
        g.box('tile',-4,.029,23,4.12,.047,36)
        for sign in [-1,1]:
            for a in [15,25,34]:
                g.box('leaf1',-4+3*sign,.39,a,1.2,.8,7.9)
            s.put(g,'CauVua',(-4+sign*8,0,14),0)
            g.solid(-4+sign*8,2,14,.51,4,.51)
    for args in [
        ('IN',-231,-8,21.35,43.9,'239936156 • Fig.1',.088),
        ('HÀN',-265.7,12.5,21.5,42,'239936157 • Fig.1',.08),
        ('E0',-233.4,78.9,36.5,60,'239934211 • 003',.071,8.3),
        ('E3',-174,60,16.8,28.4,'239936581 • Fig.1',.079),
        ('CƠ_ĐỘNG',106.6,-139.7,47,19,'239828241 • Fig.1',-.026),
        ('NHIỆT_LẠNH',94.3,-183.9,22.8,38.3,'239936715 • Fig.1'),
        ('KHUNG_GẦM',127,-183.7,22.4,40,'239828242 • Fig.1'),
        ('THỰC_TẬP_GỖ',100.6,-225.2,34.6,21.3,'239936716 • Fig.1'),
        ('ĐỘNG_LỰC',155.8,-195.5,16.4,31,'239936714 • Fig.1'),
        ('ĐIỆN_Ô_TÔ',134,-225,14.5,21,'Fig.1 • inferred'),
        ('CƠ_KHÍ',178,-159,14,37,'Fig.1 • inferred',.6),
        ('MAKER_SPACE',172.6,-82.7,40,90.3,'239936713 • Fig.1 • 001',0,8.5,'enamel'),
        ('THỰC_HÀNH',213,-84,28,81,'Fig.1 • inferred',0,7.6),
    ]:shed(*args)
    gallery('E_Office',-230.6,115.3,36,12.4,2,'239936158',.068,label='KHU E')
    gallery('L',-239,150.4,43,12,2,'294914212 • Fig.1',.086,label='KHU L')
    gallery('E_Annex',-171,140.6,18,13,2,'294914213',.09,label='KHU E')
    gallery('E_Lab',-124,83.8,45,12,2,'590275790/791',1.49,label='THỰC HÀNH')
    section('E4_Round','239936582/583 • Fig.1 • older game code E9')
    with g.local(-140,0,122.6,.06):
        for side in [-1,1]:
            for j in range(-3,4):
                a=j*.218
                with g.local(side*13.62*sin(a),0,side*13.62*cos(a),a):
                    wall(0,0,4.53,9.5,10.4,'terracotta')
                    for k in [-1,1]:
                        for level in range(3):
                            g.box('glass',0,2.08+3.37*level,k*4.76,3.96,1.73,.12)
                            g.box('stucco',0,3.36+3.37*level,k*4.86,4.54,.24,.49)
                        g.box('stucco',2.12,5.25,k*4.83,.22,10.5,.28)
        g.rod('tile',(0,-.025,0),(0,.044,0),8.2,n=32)
        g.rod('ground',(0,.01,0),(0,.13,0),3.6,n=28)
        g.rod('cement',(0,.01,0),(0,.18,0),1.31,n=18)
    section('F1','239828240 • aerial • tour 092/111 • interrupted horizontal strip glazing')
    with g.local(112,0,-107.2):
        wall(2,0,39,27.9,31.95,'stucco')
        wall(-19, -7.2,6.74,13.66,32,'stucco')
        g.box('tile',0,.026,16.4,49,.081,5.8)
        for h in range(8):
            y=2.04+h*3.98
            for k in [-1,1]:
                g.box('sea',2,y,k*14.02,35,2.26,.17)
                g.box('enamel',2,y+1.22,k*14.12,35,.18,.49)
                for i in range(-8,9):g.box('iron',2+i*2,y,k*14.12,.045,2.35,.052)
            g.box('glass',-17.64,y,6.51,.32,2.42,11.5)
            g.box('stucco',-20,y-1.55,3.85,5.2,.67,8.5)
        for k in [-1,1]:
            g.box('stucco',2+k*18.05,17,14.4,2.83,34,1.1)
            g.box('terracotta',2+k*16.25,19.2,14.42,.68,27,.41)
        g.box('glass',0,2.28,14.33,19,4.56,.32)
        g.box('stucco',0,4.89,15.7,23,.58,4.6)
        g.sign('F1',-16.18,6.1,15.03,1.2,'ink')
        g.light(0,4.3,16,'teal',6,14)
    section('VietDuc','239828239 • 092/111 • curved roof seen opposite F1')
    with g.local(110,0,-66):
        wall(0,0,49,28.8,6.2,'brick')
        with g.local(0,0,0,pi/2):arch(30.5,51,6.22,5.84,'zinc')
        for k in [-1,1]:
            for i in range(11):
                g.box('glass',-22+i*4.4,3.25,k*14.42,3.62,3.68,.22)
                g.box('enamel',-22+i*4.4,5.47,k*14.66,4.24,.43,.53)
            g.box('vertexblue',0,5.11,k*14.99,19,1.2,.33)
            g.sign('TRUNG TÂM VIỆT ĐỨC',0,5.11,k*15.18,.65,'ivory',0 if k>0 else pi,0,'bold',True)
            g.light(0,4.3,k*15.83,'teal',4,12)
            for i in range(-4,5):
                height=5.7*(1-(i/5)**2)
                g.box('iron',k*24.5,6.2+height*.5,i*3,.19,height,2.96)

def food():
    for label,cx,cz,w,d,code in [('CĂN TIN',-102.4,-22.8,24.7,22,239935805),('SIÊU THỊ',-103.8,14.9,29.6,31.4,239935806)]:
        cafe=code==239935805
        section('Canteen' if cafe else 'Shop',str(code)+' • tour 099 • furniture is set dressing')
        with g.local(cx,0,cz):
            g.box('tile',0,.002,0,w,.077,d)
            g.box('cement',0,4.16,0,w,.36,d)
            g.box('stucco',0,6.16,0,w,3.83,d)
            g.box('metal',0,8.14,0,w+.87,.25,d+.85)
            rect(0,0,w,d,'roof')
            for k in [-1,1]:
                g.box('glass',0,6.21,k*d*.5,w-.78,2.36,.12)
                for x in np.arange(-w/2+.25,w/2,2.22):
                    g.box('enamel',x,6.21,k*(d*.5+.09),.105,2.5,.091)
                g.box('file' if cafe else 'redink',0,3.8,k*(d*.5+.14),w,1.05,.29)
                g.sign(label,0,3.8,k*(d*.5+.31),.59,'ivory',pi if k<0 else 0,0,'bold',True)
                for x in np.linspace(-w/2+.23,w/2-.23,7):
                    g.box('stucco',x,1.91,k*(d/2-.15),.39,3.85,.45,solid=True)
                for zz in np.linspace(-d*.33,d*.33,4):
                    g.box('stucco',k*(w/2-.15),1.99,zz,.37,4,.41,solid=True)
                for zz in (-6,1,7):
                    g.box('lampcold',k*6,3.87,zz,1.32,.104,.2)
                    g.light(k*6,3.69,zz,'sick',2.52,8,'blink' if k<0 else 'steady')
            if cafe:
                g.box('paint',0,1.96,-10.85,w,4,.21,solid=True)
                g.box('metal',0,.59,-7.45,w-2,1.18,1.04,solid=True)
                for x in [-7,0,7]:
                    for z in [-3,1,5]:
                        s.put(g,'BanInox',(x,.043,z),0)
                        g.solid(x,.46,z,1.94,.91,.73)
                        for k in [-1,1]:
                            for j in [-.63,.63]:
                                moving=x==0 and z==5 and k==1 and j<0
                                if moving:g.section='MovingChair'
                                s.put(g,'GheNhua_blue',(x+j,.043,z+.88*k),0)
                                if moving:g.section='Canteen'
            else:
                for x in [-11,-7,-3,3,7,11]:
                    g.box('enamel',x,1,0,1.64,2,20.4,solid=True)
                    for y in [.33,.86,1.41,1.95]:g.box('iron',x,y,0,1.8,.063,20.56)
                    for k in [-1,1]:
                        for j in range(22):
                            g.box(rng.choice(['file','board','manila','redink']),x+k*.76,1.63,j*.8-8.4,.19,.39,.62)
    section('GateB_ReadCafe','053 • canopy, crossing, reading café close to gate B')
    with g.local(75,0,-321.3,0):
        wall(0,-1.7,17,7,3.58,'brick')
        g.box('stucco',0,3.68,0,18,.32,12)
        g.box('zinc',0,3.13,6,17,.82,.27)
        g.sign('KHÔNG GIAN ĐỌC SÁCH',0,3.19,6.16,.46,'ivory',0,0,'bold',True)
        for x in [-7,-3,3,7]:
            g.box('iron',x,1.65,5.94,.12,3.3,.12,solid=True)
            picnic(x,3.62)
        g.light(0,3,5,'amber',3.2,10)
def sports():
    section('Football','239934210 • 132 • alternating grass and cross-pitches')
    with g.local(118.6,0,39,.029):
        s.put(g,'G1_SanBong',(0,0,0),0)
        rect(0,0,65.3,95.6,'park')
        for k in [-1,1]:
            angle=pi if k==1 else 0
            s.put(g,'KhungThanh',(0,.079,42*k),angle)
            g.solid(0,1.32,42.92*k,7.48,2.56,1.99)
            for end in [-1,1]:
                g.solid(k*29,3,end*43,.52,6,.52)
                g.light(k*29,15,end*43,'moon',7,32,'steady',False,51,-78)
            for z in [-26,0,26]:
                # Small goals seen across the pitch, open mouth toward centre.
                for v in [-1,1]:
                    g.rod('enamel',(k*28,0,z+v*2.33),(k*28,2.11,z+v*2.33),.062)
                    g.rod('enamel',(k*28,2.11,z+v*2.33),(k*29.51,.14,z+v*2.33),.042)
                g.box('enamel',k*28,2.12,z,.13,.13,4.74)
                g.solid(k*28.75,1.1,z,1.6,2.2,4.74)
    section('Tennis','292832529 • Fig.1')
    s.put(g,'SanTennis',(-280,0,78),.045)
    rect(-280,78,19,35,'park',.045)
    g.solid(-280,.64,78,12,1.3,.17,.045)
    # Tile the OSM motorcycle-parking polygon, not the former KB footprint.
    for i,x in enumerate([161,171,181,191,201,211,221]):
        section('Parking_%d'%i,'527116697 • aerial + parking notice • number of bays approximate')
        for j,z in enumerate([-6,15,36,57,78]):
            if x==161 and z<15 or x>191 and z>57 or x>201 and z>36 or x>211 and z>15:continue
            with g.local(x,0,z):
                s.put(g,'NhaXe_MaiDoi',(0,0,0),0)
                rect(0,0,8.25,18,'roof')
                for k in [-1,1]:
                    for side in [-1,1]:g.solid(k*3.7,1.72,side*8,.22,3.44,.22)
                if (i+j)%2==0:
                    g.box('lampcold',0,3.44,0,1.37,.12,.19)
                    g.light(0,3.24,0,'teal',2.08,8,'blink' if j==1 else 'steady')
                for k in range(-2,3):
                    if rng.random()<.39:continue
                    zz=6.1*(-1 if (i+j)%2 else 1)
                    s.put(g,'XeMay_'+str(rng.randrange(4)),(k*1.08,0,zz),rng.uniform(-.11,.11)+(pi if zz<0 else 0))
                    g.solid(k*1.08,.67,zz,.75,1.36,1.99)
def landscape():
    section('Park_CD','110/037/073 • tiled study area, hedges and concrete benches')
    for x,z,w,d in [(-49,-182,38,24),(50,-138,38,47),(-163,16,44,33),(38,-244,4,69),(3,-221,17,19),(3,-259,17,19),(-43,-57,45,21),(116,-11,65,17),(-89,89,29,81),(-161,95,18,31),(-234,15,38,3),(-132,39,57,4),(-47,-25,31,8),(45,-24,31,7),(13,-52,15,9),(36,-347,37,12)]:
        g.box('ground',x,.002,z,w,.062,d)
        rect(x,z,w,d,'park')
    g.box('tile',-49,.019,-182,35,.061,20)
    g.box('tile',-63,.015,-188,6,.066,166)
    for z in [-260,-224,-194,-186,-179,-172,-150,-124]:
        s.put(g,'GheDa',(-63,.05,z),pi/2)
        g.solid(-63,.53,z,.61,1.05,1.86)
    for x in [-55,-46,-37]:
        for z in [-188,-177]:
            g.box('cement',x,.49,z,1.85,.12,1.01,solid=True)
            for off in [-.63,.63]:g.box('cement',x+off,.24,z,.19,.46,.9)
            for off in [-1.1,1.1]:s.put(g,'GheDa',(x,.051,z+off),pi if off>0 else 0)
            g.solid(x,.46,z,1.91,.92,2.79)
    # Sparse trees along the roads, grouped away from entrances and pedestrian aisles.
    section('Trees','021/037/053/079/101/110/133 • individual trees are illustrative')
    def tree(x,z,scale=1):
        g.prop('tree',x,scale,z,rng.random()*tau)
        g.solid(x,2,z,.78*scale,4,.78*scale)
    for x,z in [(4,-123),(4,-151),(-54,-183),(-46,-182),(-34,-183),(-40,-60),(-53,-49),(-32,-62),(-13,104),(46,82),(3,-260),(5,-221),(36,-265),(126,-13),(84,-12),(-142,10),(-185,15),(57,-119),(55,-143),(37,-133)]:
        tree(x,z,1.16)
    for x,z,X,Z,count in [(-78,-46,-78,-277,17),(-59,-116,-59,-270,13),(-31,-123,-31,-269,11),(69,-47,69,-270,16),(82,-117,82,-152,3),(83,7,83,82,6),(65,23,65,88,6),(-67,34,-67,83,5),(-183,27,-136,28,5),(-191,54,-192,143,7),(-208,61,-208,107,4),(-89,56,-89,133,6),(-142,102,-122,103,3),(13,110,162,96,13),(45,-117,45,-157,5),(137,-43,88,-43,5),(135,97,159,95,3),(-108,-40,-198,-40,7),(156,-33,205,-33,5),(-256,55,-256,103,4),(43,-201,65,-201,3)]:
        for i in range(count):
            u=i/(count-1)
            tree(x+(X-x)*u+rng.uniform(-.9,.9),z+(Z-z)*u+rng.uniform(-.88,.88),rng.uniform(.82,1.31))
    for z in [-89,-72,-55]:
        for x in [-104,-97]:tree(x,z,.94)
    for i in range(8):
        t=i*pi/4
        g.box('cement',-45+5.65*cos(t),.34,-57+5.65*sin(t),4.62,.74,.43,-t-pi/2)
    section('Lamps','021/053/079/133 • approximate lighting for the night scene')
    for line in [[(-67,z) for z in range(-279,36,23)],[(71,z) for z in range(-289,4,24)],[(78,z) for z in range(33,96,21)],[(x,-21) for x in range(88,222,21)],[(x,42) for x in range(-238,-75,22)],[(x,96) for x in range(30,162,23)],[(x,-199) for x in range(-31,66,26)],[(-198,z) for z in range(56,150,22)],[(x,-308) for x in [68,82]],[(x,-258) for x in [81,94]],[(x,-104) for x in [-31,6,33,62]],[(x,114) for x in [-15,-44]],[(x,-183) for x in [-40,-58]],[(x,34) for x in [-50,50]]]:
        for i,(x,z) in enumerate(line):
            s.put(g,'DenVuon',(x,0,z),0)
            g.solid(x,2,z,.42,4,.42)
            g.light(x,5.1,z,'amber' if i%2 else 'moon',4.35,12,'blink' if i%5==4 else 'steady')
    for pos,ang,label in [((-33,112),0,'CỔNG A'),((-75,7),pi/2,'BEEHIVE'),((76,-74),-pi/2,'KHU F'),((-70,-144),-pi/2,'KHU D'),((67,-289),pi,'KÝ TÚC XÁ D')]:
        x,z=pos
        g.box('iron',x,2,z,.077,4,.077,solid=True)
        g.box('redink',x,2.89,z,.74,1.85,.044,ang)
        g.sign('UTE',x+.04*sin(ang),3.34,z+.04*cos(ang),.24,'ivory',ang)

def entrance_context():
    section('A_Gate_Plaza','023 / 079 • brick return, western fence, tree, banners, guard booth and shops')
    # Short return wing and the pavilion visible on the right of gate A.
    g.box('brick',-43,1.02,128,12,2.04,.46,solid=True)
    g.box('cement',-43,2.07,128,12,.19,.66)
    for i in [-37.65,-43,-48.6]:g.box('stucco',i,1.53,128,.49,3.1,.73)
    for x in np.arange(-48.3,-37.8,.23):g.box('iron',x,2.41,128,.041,1.3,.059)
    g.sign('UTE',-42.6,1.33,128.3,1.05,'ivory',0,0,'bold',False)
    for x,z in [(-40,126),(-54,116),(-17,127.8),(-6,122),(17,125),(33,119),(44,118),(-64,134),(-41,109),(-12,109)]:
        g.prop('tree',x,1.17,z,rng.random()*tau)
        g.solid(x,2,z,.78,4,.78)
    with g.local(-2,0,120,.086):
        for i in range(5):
            x=-8+i*8
            wall(x,0,7.97,9.4,4.18,'stucco')
            g.box('metal',x,1.71,4.7,7.3,3.39,.11)
            for y in np.linspace(.12,3.28,25):g.box('iron',x,y,4.79,7.23,.034,.07)
            g.box('redink' if not i else 'vertexblue',x,3.77,4.91,7.97,.88,.38)
            g.box('cement',x,4.28,0,8,.21,11.02)
            g.box('file',x,2.04,-4.7,7.08,2.96,.155)
            g.box('metal',x,3.62,-5.32,8,.18,1.63)
            g.box('stucco',x-3.84,2,-5.74,.25,4,.29,solid=True)
        g.sign('DỊCH VỤ SINH VIÊN',-8,3.76,5.13,.41,'ivory',0,0,'bold',True)
        g.sign('GIFT SHOP',-8,3.19,-4.85,.42,'ivory',pi,0,'bold',True)
        g.light(-8,3.7,5.87,'red',2.4,11)
    for z in [54,68,82,95]:
        for side in (-1,1):
            x=side*(7 if z>54 else 19)
            g.box('iron',x,2.75,z,.085,5.5,.085,solid=True)
            g.box('redink',x+.53*side,4.12,z,.91,2.55,.064)
            for k in (-1,1):g.sign('UTE',x+.53*side,4.53,z+.05*k,.32,'ivory',pi if k<0 else 0,0,'bold',False)
    section('B_Gate_Detail','053 • café awning, cables, road markings and green corrugated shed')
    with g.local(81,0,-313,pi/2):
        for i in range(-4,5):g.box('sheet',i*.78,.021,0,.4,.011,3.1)
        for side in (-1,1):
            g.box('iron',side*5,3.85,0,.16,7.7,.16,solid=True)
            for h in [6.9,7.3,7.5]:
                g.rod('rubber',(side*5,h,-25),(side*5,h-.52,-12),.023,n=4)
                g.rod('rubber',(side*5,h-.52,-12),(side*5,h,0),.023,n=4)
    g.box('vertexblue',91.25,4.37,-313.04,.37,1.03,10.76,.651)
    for k in (-1,1):
        g.box('brick',91.25+3.22*k,2.38,-313.04+4.24*k,.82,4.76,.8,solid=True)
    g.light(88,4.04,-313,'teal',3.3,9)
    for x,z in [(59,-316),(67,-316),(82,-318),(81,-306),(65,-296),(49,-293),(164,-17),(154,-21),(-191,143),(-205,139),(-216,152),(-191,127),(-185,128)]:
        g.prop('tree',x,1.06,z,rng.random()*tau)
        g.solid(x,1.8,z,.88,3.6,.88)

if __name__=='__main__':compile_site(Source())
