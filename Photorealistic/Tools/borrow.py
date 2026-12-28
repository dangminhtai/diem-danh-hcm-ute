"""Blender 4.3+ --background --factory-startup --python-exit-code 1 --python borrow.py
Local coordinates in Godot metres, entrance at (0,0,0). No web or extra assets.
"""
from pathlib import Path
from math import pi,cos,sin
from mathutils import Vector
from collections import defaultdict
import bpy,json,random
R=random.Random(218)
ROOT=Path(__file__).resolve().parents[1]
DST=ROOT/'Game'/'Models'
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.unit_settings.scale_length=1
scene['campus_offset_xz']=[4.,-165.85]
scene['scope']='Library study, synthetic plan. Field 103,115,034,065,094. No survey.'
P=dict(plaster='ded4b4',pine='d5a769',oak='824622',wood='ac6739',iron='29353a',silver='aab3ad',tile='c5bca2',grout='797668',brick='9b5134',soil='373c27',bricktop='c58757',bark='604932',leaf='55743a',moss='355431',ink='101c21',slate='234944',mint='4c9482',felt='304357',umber='653729',blue='325277',red='ac3b2d',ochre='e5a642',page='eee2bf',white='e9ebd8',glass='548584',night='233742',gold='f8bb50',tube='d6ffff',diode='ef5543',green='72ffbf',shade='182025')
D=dict(solid=[],use={},doors={},sign=[],light=[],origin=[4,0,-165.85],
  anchors={'court':[0,7,0],'desk':[0,-3.6,0],'read':[-6.7,-3.8,0],'one':[-3.55,-18,-90],'two':[6.7,-18,-90],'latch':[7,-5.3,90]})
M={}
for k,h in P.items():
 m=bpy.data.materials.new(k);m.use_nodes=True
 c=tuple((int(h[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
 b=m.node_tree.nodes.get('Principled BSDF')
 b.inputs['Base Color'].default_value=c;b.inputs['Roughness'].default_value=.56
 if k in ('tube','gold','green','diode'):
  b.inputs['Emission Color'].default_value=c;b.inputs['Emission Strength'].default_value=1.4
 m.diffuse_color=c;M[k]=m
groups=defaultdict(lambda: [[],[],[]])
zone='Yard'
def mesh(k,v,faces,obj=''):
 vs,fs,ms=groups[obj or zone]
 i=len(vs);vs.extend((x,-z,y) for x,y,z in v);fs.extend(tuple(j+i for j in f) for f in faces);ms.extend([k]*len(faces))
def solid(x,y,z,w,h,d):D['solid'].append([x,y,z,w,h,d,0])
def box(k,x,y,z,w,h,d,col=False,o='',yaw=0):
 if col:solid(x,y,z,w,h,d)
 vs=[(x+a*w*cos(yaw)/2+c*d*sin(yaw)/2,y+b*h/2,z+c*d*cos(yaw)/2-a*w*sin(yaw)/2)for c in [-1,1]for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)]]
 mesh(k,vs,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],o)
def rod(k,a,b,r,r2=None,o='',n=9):
 a=Vector(a);b=Vector(b);d=(b-a).normalized();u=d.orthogonal().normalized();v=d.cross(u)
 arr=[p+(u*cos(2*pi*i/n)+v*sin(2*pi*i/n))*rad for p,rad in [(a,r),(b,r if r2 is None else r2)] for i in range(n)]
 mesh(k,arr,[(i,(i+1)%n,(i+1)%n+n,i+n)for i in range(n)]+[tuple(reversed(range(n))),tuple(range(n,n*2))],o)
def sign(t,x,y,z,size=.15,yaw=0,color='white',key=''):
 D['sign'].append([t,x,y,z,size,yaw,P[color],key])
def use(key,t,x,y,z,r=2.3):D['use'][key]=[t,x,y,z,r]
def lamp(x,y,z,col,e,r,key=''):D['light'].append([x,y,z,col,e,r,key])
def seat(x,z,name='',flip=1,yaw=0,k='wood',collide=False):
 if collide:solid(x,.47,z,.48,.94,.5)
 def p(m,dx,y,dz,w,h,d):
  box(m,x+dx*cos(yaw)+dz*sin(yaw),y,z-dx*sin(yaw)+dz*cos(yaw),w,h,d,False,name,yaw)
 for a in [-.194,.194]:
  for b in [-.181,.181]:
   p('iron',a,.23,b,.032,.46,.032);p('ink',a,.025,b,.052,.05,.052)
  p('iron',a,.68,.18*flip,.034,.51,.034)
 p(k,0,.466,0,.47,.042,.45);p(k,0,.832,.189*flip,.48,.213,.042)
 p('silver',0,.26,0,.396,.024,.025)
def table(x,z,w,d,h=.78,m='pine'):
 box(m,x,h-.041,z,w,.082,d,True)
 box('oak',x,h-.092,z,w-.039,.04,d-.03)
 for a in (-1,1):
  for b in (-1,1):
   box('iron',x+a*(w/2-.095),h*.5,z+b*(d/2-.095),.06,h,.06)
def stack(x,y,z,n=3):
 for j in range(n):
  rot=R.uniform(-.27,.27)
  box(R.choice(['blue','slate','umber','red','white']),x,y+.012+j*.042,z,.26,.021,.33,yaw=rot)
  box('page',x,y+.033+j*.042,z,.25,.023,.326,yaw=rot)
def shelf(x,z,w=3.2,h=1.91):
 solid(x,h/2,z,w,h,.64)
 for a in [-1,1]:box('oak',x+a*(w/2-.034),h/2,z,.068,h,.64)
 box('slate',x,h*.5,z,w-.09,h,.06)
 for j in range(5):
  y=.14+j*.362
  box('wood',x,y,z,w,.037,.63)
  xx=x-w*.5+.1
  while xx<x+w*.5-.16:
   tw=R.uniform(.043,.128);th=R.uniform(.197,.32)
   if R.random()>.086:
    box(R.choice(['slate','umber','blue','iron','red','page','oak','white']),xx+tw/2,y+.02+th/2,z,tw-.005,th,.54)
    box('page',xx+tw/2,y+.085,z,tw*.78,.032,.545)
   xx+=tw
 box('wood',x,h,z,w+.05,.064,.68)
def fern(x,z,s=1):
 rod('brick',(x,.01,z),(x,.41*s,z),.17*s,.26*s)
 rod('soil',(x,.41*s,z),(x,.43*s,z),.235*s)
 for j in range(19):
  t=j*2.4;r=R.uniform(.22,.55)*s;y=R.uniform(.74,1.53)*s
  a=(x,.43*s,z);b=(x+cos(t)*r*.73,y,z+sin(t)*r*.73)
  rod('moss',a,b,.011*s)
  rod('leaf'if j%2 else'moss',b,(x+r*cos(t),y-.165*s,z+r*sin(t)),.079*s,.004,n=6)
# The walkable slice fits inside field_site.py Library's 44.8 x 31.5 m outline.
box('tile',0,-.12,-12,32,.24,24,True)
box('tile',0,-.12,2,32,.24,4,True)
box('tile',0,-.13,9,4,.26,10,True)
for x in (-9,9):
 box('soil',x,-.16,9,14,.26,10)
 for a in [x/abs(x)]:
  box('silver',a*2,.92,9,.06,.06,10)
  for j in range(26):box('silver',a*2,.46,4+j*.4,.035,.92,.035)
 solid(x/abs(x)*2,.43,9,.07,.86,10)
for x in [-6,6]:
 box('brick',x,3.4,9.04,.24,6.8,10,True)
 for h in [0,3.36]:
  box('plaster',x,h+1,9,.3,1.5,12)
  box('plaster',x,h+3.04,9,.4,.66,12)
  for j in range(5):
   box('night',x,h+2.22,4.82+j*2.37,.32,1.23,2.13)
   box('silver',x,h+2.22,4.82+j*2.37,.34,1.23,.05)
  box('plaster',x*.82,h+3.28,9,2.8,.19,12)
  for z in [4,8,12]:box('plaster',x*.67,h+1.65,z,.27,3.29,.27)
 a=x*.593
 rod('bark',(a,0,9),(a-.23,4.9,9.25),.32,.16)
 for j in range(18):
  t=j*2.39;b=(a+cos(t)*R.uniform(.8,2.2),R.uniform(3.55,7.26),9+sin(t)*R.uniform(1.,2.6))
  rod('bark',(a-.12,2+j*.123,9.15),b,.115,.026)
  for k in range(6):
   v=Vector(b)+Vector([R.uniform(-.88,.88),R.uniform(-.6,.6),R.uniform(-.9,.9)])
   rod(R.choice(['leaf','moss']),v,v+Vector((.08,.82,.05)),R.uniform(.56,1.05),.36,n=7)
box('brick',0,3.52,14.1,16,7,.32,True)
for y in [0,3.37]:
 for x in [-5,-2.5,0,2.5,5]:
  box('night',x,y+1.98,13.88,2.25,1.64,.15)
  for dx in [-1.13,0,1.13]:box('silver',x+dx,y+1.98,13.77,.045,1.69,.08)
  box('plaster',x,y+1.09,13.6,2.5,.136,.54)
 box('plaster',0,y+3.2,13.7,14,.34,1.25)
box('gold',0,5.35,13.79,2.13,1.54,.024,o='OnlyWindow')
for x in (-9,9):
 solid(x,.9,4,14,1.8,.17)
 box('silver',x,.92,4,14,.06,.055)
 for j in range(35):box('silver',x-6.79+j*.4,.46,4,.036,.92,.035)
for x in (-15.93,15.93):box('plaster',x,1.8,-10,.14,3.6,28,True)
box('plaster',0,1.8,-24,32,3.6,.18,True)
box('plaster',0,3.67,-10,32,.22,28)
for x in range(-16,17):
 box('grout',x,.0003,-10,.008,.001,28)
 box('silver',x,3.55,-12,.022,.022,24)
for z in range(-24,5):
 box('grout',0,.0003,z,32,.001,.008)
 box('silver',0,3.55,z,32,.022,.022,.023)
for x in [-12,-4,4,12]:
 box('plaster',x,1.78,3.6,.41,3.56,.41,True)
 box('brick',x,.37,3.6,.45,.74,.45)
for x in [-8.65,8.65]:
 box('wood',x,1.8,0,14.7,3.6,.18,True)
 for i in range(6):
  a=(2.54+i*2.33)*(1 if x>0 else -1)
  box('night',a,1.8,0,2.18,1.63,.22)
  box('silver',a,1.8,0,.047,1.67,.26)
  box('plaster',a,.91,0,2.28,.14,.42)
box('slate',0,2.91,.16,5.26,.76,.19)
sign('THƯ VIỆN   /   KHU A',0,2.94,.272,.32)
sign('DỊCH VỤ THÔNG TIN',0,2.83,-9.842,.235)
for x in (-2.11,2.11):fern(x,.74,1.14)
for x in (-4,0,4):
 box('tube',x,3.45,1.66,1.82,.048,.141)
 lamp(x,3.11,1.65,'ffda9f',1.17,5.3)
lamp(0,5.9,8,'88baf2',2.1,10)
# Door records and openings are authored together. Closed colliders are dynamic.
def door(k,x,z,ax,w,a,b,legend):
 D['doors'][k]=[x,z,ax,w,a,b]
 use(k,legend,x,1.25,z,2.55)
 def part(m,u,y,v,l,h,d,o=''):
  if ax:box(m,x+v,y,z+u,d,h,l,o=o)
  else:box(m,x+u,y,z+v,l,h,d,o=o)
 for side in [-1,1]:
  part('silver',side*w/2,1.28,0,.087,2.56,.26)
  part('iron',0,2.48,0,w,.135,.28)
  part('slate',0,2.92,.12*side,w+.3,.56,.072)
  yaw=90*side if ax else (0 if side>0 else 180)
  sign(legend.upper(),x+(.17*side if ax else 0),2.92,z+(0 if ax else .17*side),.148,yaw)
 name='Door_'+k
 part('slate',0,1.22,0,w,2.44,.104,name)
 for y,h in [(.42,.7),(2.23,.28)]:part('wood',0,y,0,w-.14,h,.12,name)
 part('night',0,1.43,0,w-.16,1.14,.12,name)
 for s in [-1,1]:part('gold',-.39*w,1.12,.135*s,.063,.51,.062,name)
door('entry',0,0,0,2.6,'court','desk','Thư viện')
def divide(x,a,b,glazed=False):
 mid=(a+b)/2;d=abs(b-a)
 if glazed:
  solid(x,1.8,mid,.16,3.6,d)
  box('felt',x,.4,mid,.16,.8,d);box('glass',x,1.61,mid,.033,1.62,d)
  box('iron',x,2.41,mid,.15,.105,d)
  for z in [a,b,mid]:box('iron',x,1.62,z,.132,1.65,.065)
 else:box('plaster',x,1.21,mid,.16,2.42,d,True)
 box('plaster',x,3.01,mid,.177,1.2,d)
 box('oak',x,.114,mid,.195,.225,d)
for x,low in [(-5,-3.8),(5,-4.8)]:
 divide(x,0,low+1)
 divide(x,low-1,-10,x>0)
 divide(x,-10,-17,x>0)
 divide(x,-19,-24)
for k,x,z,a,b,t in [('read',-5,-3.8,'desk','read','Phòng đọc'),('one',-5,-18,'read','one','Nhóm 01'),('two',5,-18,'one','two','Nhóm 02'),('cut',5,-4.8,'two','desk','Về quầy')]:door(k,x,z,1,2.,a,b,t)
box('plaster',0,1.8,-10,10,3.6,.18,True)
for x in [-16,16]:
 a=x*.992
 for z in range(-22,-1,3):
  box('night',a,1.93,z,.08,1.65,2.84)
  for y in (1.14,2.67):box('silver',a,y,z,.14,.064,2.86)
  for y in (0,1):box('silver',a,1.92,z+y*1.36,.13,1.59,.055)
  for j in range(5):box('pine',a*.995,2.69-j*.079,z,.08,.038,2.82)
for x in [-13,-8,-2,2,8,13]:
 for z in [-2,-7,-12,-17,-22]:
  for dx in [-.099,.099]:
   box('tube' if x>-5 else 'silver',x+dx,3.465,z,.085,.072,1.79)
  box('iron',x,3.514,z,.36,.038,1.97)
  if x>-5:lamp(x,3.09,z,'c2e6dd' if x<5 else '9ac8e4',.84 if x<5 else .66,6.42)
zone='Service'
box('oak',-.1,.491,-6.9,6.8,.982,1.14,True)
box('wood',-.1,.89,-6.9,6.78,.12,1.17)
box('pine',-.1,1.016,-6.9,6.98,.074,1.23)
for i in range(66):box('wood',-3.42+i*.102,.423,-6.322,.043,.754,.031)
box('slate',0,2.82,-9.873,5.46,.573,.025)
box('slate',-.1,.65,-6.284,2.91,.45,.032)
sign('QUẦY TRẢ PHÒNG',-.1,.65,-6.255,.193)
box('page',0,1.213,-6.88,.68,.32,.49)
box('ink',0,1.275,-6.624,.53,.065,.04)
box('iron',0,1.39,-6.88,.57,.05,.38)
box('green',.265,1.27,-6.62,.036,.054,.03)
for i in range(2):
 box('page',.04*i,1.267,-6.45,.35,.009,.37,o='Slip'+str(i))
 for j in range(6):box('ink',.04*i,1.273,-6.56+j*.045,.24 if j%2 else .19,.003,.005,o='Slip'+str(i))
use('printer','Xem máy in',0,1.29,-6.44)
box('slate',-2.32,1.079,-6.81,.82,.048,.52)
for a in [-1,1]:
 box('page',-2.32+a*.197,1.109,-6.81,.379,.019,.479)
 for j in range(8):box('iron',-2.32+a*.197,1.12,-7.03+j*.058,.349,.002,.004)
box('red',-2.112,1.124,-6.73,.193,.006,.012,yaw=.173)
rod('iron',(-1.8,1.085,-6.99),(-1.7,1.085,-6.72),.013)
use('book','Mở sổ mượn',-2.32,1.23,-6.59)
box('blue',2.33,1.064,-6.73,.34,.018,.214)
box('page',2.33,1.079,-6.73,.315,.013,.136)
box('red',2.23,1.087,-6.73,.063,.005,.09)
use('card','Lật thẻ nhóm trưởng',2.33,1.23,-6.6)
stack(1.36,1.06,-6.99,6);stack(-1.14,1.06,-6.91,2)
for x in [-2.68,2.67]:
 box('ink',x,1.482,-7.22,.744,.438,.074)
 box('iron',x,1.209,-7.22,.08,.335,.07)
 box('slate',x,1.485,-7.179,.702,.39,.018)
 sign('02  18',x,1.483,-7.16,.14,0,'green')
box('oak',-4.84,1.63,-1.41,.16,1.41,2.23)
for j in range(3):
 box('page',-4.741,1.59,-2.007+j*.61,.06,.77,.54)
 box('red',-4.701,1.91,-2.007+j*.61,.023,.026,.47)
sign('LỊCH MƯỢN',-4.74,2.161,-1.41,.147,90)
use('schedule','Đọc bảng lịch',-4.59,1.49,-1.39)
box('slate',3.45,.73,-.55,1.59,1.46,.72,True)
box('iron',3.45,1.202,-.93,1.12,.222,.05)
box('gold',3.45,1.2,-.963,.81,.039,.022)
sign('TRẢ CHÌA',3.45,.81,-.924,.178,180)
use('key','Trả chìa khóa',3.45,1.19,-1.02)
seat(1.34,-2.22,'WaitSeat',1,.24,'pine',True)
shelf(-2.97,-8.93,3.1);fern(-4.13,-6.66)
# Tall returns island breaks line of sight during the chase.
shelf(-2.69,-3.34,1.42,1.72)
box('slate',-2.69,1.38,-2.99,1.37,.34,.041)
sign('SÁCH TRẢ',-2.69,1.38,-2.96,.132)
lamp(0,2.54,-6.52,'ffb65d',1.36,4.6)
zone='Stacks'
for n,(x,z) in enumerate([(-8,-5.7),(-13,-10.7),(-8,-16.4)]):
 key='light'+str(n);letter='ABC'[n]
 box('plaster',x,1.75,z,.43,3.5,.46,True)
 box('wood',x,.47,z,.48,.94,.505)
 box('slate',x,1.94,z+.24,.418,.49,.04)
 sign(letter,x,1.94,z+.278,.32)
 box('iron',x,1.29,z+.282,.23,.31,.077)
 box('gold',x,1.29,z+.33,.137,.167,.034)
 use(key,'Công tắc '+letter,x,1.33,z+.37)
 for xx in [-8,-13]:
  box('tube',xx,3.37,z,2.84,.051,.078,o='Bar'+str(n))
  lamp(xx,2.95,z,'fee4ac',1.72,6.43,key)
 xx=-12.7 if x>-10 else -8.1
 table(xx,z,3.7,1.28)
 for a in [-1,1]:
  for dx in [-1.18,0,1.18]:seat(xx+dx,z+a*.97,'',a,R.uniform(-.2,.2),'wood',True)
 # Clipboards sit on the long edge. The same imprint can be tested in darkness.
 box('slate',xx-.53,.821,z+.267,.74,.076,.61)
 box('page',xx-.53,.865,z+.267,.663,.012,.546)
 box('silver',xx-.53,.879,z+.032,.23,.011,.064)
 box('ochre',xx-.92,.822,z+.18,.024,.026,.26,yaw=.19)
 use('trace'+str(n),'Soi phiếu dãy '+letter,xx-.53,1.,z+.35,2.56)
 stack(xx+.8,.785,z-.18,4)
 box('page',xx-.72,.786,z+.11,.43,.01,.32,yaw=.34)
 box('ink',xx-.43,.798,z+.17,.019,.012,.191,yaw=.22)
for x,z in [(-12.7,-2.13),(-13.17,-19.52),(-8.1,-21.2)]:shelf(x,z,3.86)
table(-12.34,-22.94,3.22,1.21)
box('slate',-12.35,1.65,-23.87,3.8,1.18,.079)
sign('BÀN SAO PHIẾU',-12.35,2.02,-23.8,.213)
sign('TÚ   /   ca trước',-12.35,1.54,-23.79,.23,0,'page','name')
box('page',-12.35,.798,-22.81,.511,.016,.42)
box('red',-12.35,.831,-22.81,.284,.032,.029,o='CarbonPen',yaw=-.32)
use('carbon','Thử giấy than',-12.35,.99,-22.36)
stack(-11.34,.786,-22.88,4);fern(-14.91,-22.67,.87)
lamp(-12.35,2.77,-22.36,'b5dfff',1.32,5.34)
for z in [-1,-8,-14,-20]:lamp(-14.25,2.9,z,'639ed0',.83,5.48)
for z in [-7.84,-13.95]:
 box('mint',-5.12,1.81,z,.07,1.38,2.31)
 sign('GIỮ YÊN LẶNG',-5.18,1.85,z,.217,-90)
zone='Seminar'
table(0,-18,3.42,1.59)
for x in [-1.6,1.6]:
 for z in [-18.65,-17.35]:rod('ink',(x,.061,z),(x,.061,z+.07),.058)
stack(-.73,.78,-18.23,2)
box('ink',1.34,.88,-17.58,.46,.19,.31)
box('silver',1.34,.986,-17.58,.33,.03,.24)
for x in [1.26,1.41]:rod('ink',(x,1,-17.58),(x,1.023,-17.58),.063)
box('diode',1.34,.91,-17.409,.03,.03,.021)
use('tape','Máy ghi âm',1.34,.98,-17.42,1.87)
# A floor shape remains readable even without colour.
def mark(k,x,z,y,n,o=''):
 if n==0:
  for i in range(12):
   a=i*pi/6
   box(k,x+.146*sin(a),y,z+.146*cos(a),.089,.006,.041,o=o,yaw=a)
 elif n==1:
  for a in [-1,1]:box(k,x+a*.07,y,z,.046,.006,.29,o=o)
 else:
  for i in range(3):
   a=2*pi*i/3;box(k,x+.091*sin(a),y,z+.091*cos(a),.351,.006,.036,o=o,yaw=a)
for i,(x,z,flip) in enumerate([(-2.29,-16.25,1),(0,-20.29,-1),(2.29,-16.25,1)]):
 nm='Chair'+str(i);k='chair'+str(i)
 seat(x,z,nm,flip,0,'mint')
 mark('page',x,z,.498,i,nm)
 for j in range(3):
  xx=x+(j-1)*.66
  for a in [-1,1]:
   for b in [-1,1]:box('umber',xx+a*.191,.006,z+b*.176,.062,.009,.063)
  mark('slate',xx,z+flip*.46,.008,(j+[1,1,1][i])%3)
 box('shade',x,.005,z-.4,.4,.007,1.08,yaw=-.24)
 use(k,'Ghế '+['vòng','hai vạch','tam giác'][i],x,.71,z,2.04)
box('shade',0,.007,-15.6,.45,.011,1.35,yaw=-.26)
box('shade',.147,.007,-16.27,.55,.011,.36,yaw=-.26)
for a in [-1,1]:
 for b in [-1,1]:box('umber',a*.21,.008,-15.32+b*.19,.089,.009,.089)
use('empty','Đối chiếu bóng thứ tư',0,.17,-15.14,1.97)
box('silver',0,1.83,-23.84,4.94,1.88,.119)
box('white',0,1.83,-23.76,4.8,1.74,.05)
sign('3 GHẾ    /    4 BÓNG',0,2.24,-23.71,.315,0,'slate')
sign('Dấu trên ghế trùng dấu dưới sàn.',0,1.79,-23.71,.176,0,'ink')
sign('Để trống chỗ không ai nhận.',0,1.45,-23.71,.182,0,'red')
box('silver',0,.924,-23.71,4.76,.05,.231)
for j in range(3):box(['red','blue','ink'][j],1.36+j*.22,.966,-23.68,.173,.031,.029)
use('board','Đọc bảng bút dạ',0,1.72,-23.64,3.18)
for x in [-3,3]:
 box('slate',x,1.13,-10.57,1.76,2.22,.78,True)
 for dx in [-.4,.4]:
  box('felt',x+dx,1.13,-11,.73,2.06,.05)
  box('silver',x+dx,1.17,-11.056,.078,.33,.036)
use('cabinet','Gõ cánh tủ',-3,1.31,-11.1)
lamp(0,2.39,-17.84,'ffd68a',1.35,5.28)
zone='Echo'
for z in [-22,-19,-16,-13,-10,-7,-4,-1.7]:
 for i in range(4):
  box('felt' if i%2 else 'slate',15.77,1.76,z+i*.58-1,.137,2.68,.54)
box('felt',9.3,1.76,-23.85,8.31,2.92,.09)
for i in range(32):box('oak',5.36+i*.24,1.72,-23.75,.062,2.81,.093)
box('ink',9.74,1.84,-23.56,4.21,2.38,.19)
box('slate',9.74,1.84,-23.45,4.11,2.27,.03)
sign('PHÒNG 02',9.74,2.27,-23.41,.32)
sign('THỬ ĐƯỜNG TRUYỀN',9.74,1.79,-23.41,.206,0,'mint')
sign('− 00:04',9.74,1.29,-23.41,.28,0,'green')
table(11.24,-17.63,3.11,4.18,.76,'wood')
for z in [-19,-17.66,-16.19]:
 for a in [-1,1]:seat(11.24+a*2.06,z,'',1,-a*pi/2,'felt',True)
 stack(11.24,.77,z,3)
shelf(12.75,-11.82,4.95,1.82)
for z in [-13,-7.8]:
 box('slate',7.46,1.41,z,1.06,2.82,.53,True)
 box('silver',7.46,1.39,z+.281,.46,.62,.083)
 box('silver',7.46,1.39,z-.281,.46,.62,.083)
 for a in (-1,1):rod('gold',(7.46,1.37,z+a*.317),(7.46,1.37,z+a*.375),.146)
 sign('THỬ' if z==-13 else 'CHỐT',7.46,1.98,z-.28,.205,180)
 sign('THỬ' if z==-13 else 'CHỐT',7.46,1.98,z+.28,.205)
 use('demo' if z==-13 else 'button','Nút thử' if z==-13 else 'Ghi một lần nhấn',7.46,1.39,z,2.24)
table(12.65,-4.4,3.96,1.58);stack(12.9,.79,-4.63,7)
for x in [-3,2,10]:fern(x,-.87,.75)
# Late-shift traces. Cable channels, water bottle, bin, notes, fans, fire cabinet.
for x,z in [(-11.13,-5.44),(-7.05,-10.3),(-11.56,-16.5),(10.6,-17.53),(13.72,-4.23)]:
 rod('silver',(x,.78,z),(x,1.01,z),.049,.051)
 rod('blue',(x,1.01,z),(x,1.042,z),.053)
 rod('silver',(x+.023,1.03,z),(x+.077,1.16,z),.006)
for x,z in [(-13.65,-16.74),(-9.2,-10.8),(-12.51,-5.64),(11.56,-16.79)]:
 box('iron',x,.816,z,.43,.038,.3)
 box('ink',x,.962,z-.14,.43,.293,.038)
 box('slate',x,.966,z-.118,.398,.253,.01)
 for j in range(5):box('silver',x-.055,.849,z-.079+j*.037,.296,.009,.019)
for i in range(9):
 box('page',-3.87+R.uniform(-.41,.4),.006+i*.002,-5.39+R.uniform(-.51,.54),.225,.002,.3,yaw=R.uniform(-1,1))
for x,z in [(-7,-3),(-12,-8),(-7,-13),(-12,-17),(0,-14),(9,-6)]:
 rod('iron',(x,3.56,z),(x,3.11,z),.033)
 rod('white',(x,3.11,z),(x,3.01,z),.145)
 for j in range(3):
  a=2*pi*j/3+x
  box('white',x+.441*sin(a),3.08,z+.441*cos(a),.156,.027,.699,yaw=a)
for x,z in [(-3.21,.51),(4.67,-9.3),(-14.86,-3.3)]:
 rod('red',(x,.01,z),(x,.62,z),.112,.128)
 rod('red',(x,.62,z),(x,.73,z),.128,.044)
 box('iron',x,.77,z,.186,.075,.068)
 box('white',x,.4,z+.12,.14,.195,.016)
for i in range(19):
 a=R.choice([-1,1])*R.uniform(2.14,3.63)
 b=R.uniform(4.37,11.97)
 for j in range(8):
  t=j*2.45
  rod('leaf' if j%2 else 'moss',(a,0,b),(a+cos(t)*.26,R.uniform(.24,.57),b+sin(t)*.28),.047,.005,n=5)
for z in [-21.6,-16.9,-8.51]:
 for s in [-1,1]:
  x=15.77*s
  box('plaster',x,1.79,z,.31,3.58,.47)
  box('wood',x,.446,z,.35,.896,.49)
for j in range(4):
 x=-4.8+j*.88
 box('slate',x,1.63,.18,.76,1.22,.1)
 box('page',x,1.63,.245,.67,1.11,.043)
 for row in range(8):box('iron',x,1.85-row*.08,.27,.458 if row%3 else .341,.016,.009)
 box('red',x,2.018,.27,.504,.089,.011)
box('iron',4.44,.79,-8.38,.14,1.58,.17,True)
box('slate',4.44,1.46,-8.38,.2,.462,.464)
rod('silver',(4.28,1.44,-8.38),(4.6,1.44,-8.38),.099)
# Sightline down the lobby (115 f, 113 b). Keep the centre aisle clear.
zone='Lobby'
for x in [-14,-10,-6,-2,2,6,10,14]:
 box('plaster',x,3.34,2,.24,.42,4.)
 box('tube',x+1.,3.38,2.13,1.35,.054,.094)
 if abs(x)>4:lamp(x+1.,3.12,2.13,'ffdbad',1.08,5.)
for a in [-1,1]:
 for j in range(4):
  x=(6.81+2.47*j)*a
  table(x,.855,1.5,.78,.747,'oak')
  for b in [-1,1]:seat(x+b*.92,.89,'',1,-b*pi/2,'wood',True)
  if j%2==0:stack(x,.755,.92,2)
  box('brick',x+1.19*a,1.7,.132,.185,3.4,.23)
  box('plaster',x, .51,.127,2.26,.95,.155)
  for h in [1.04,2.28,2.58]:box('iron',x,h,.164,2.26,.052,.075)
  for dx in [-1.12,0,1.12]:box('iron',x+dx,1.81,.161,.04,1.55,.071)
  for z in (1,2,3):box('grout',x,.001,z,2.5,.001,.005)
 for x in [9.,14.]:
  x*=a
  box('iron',x,.96,3.65,2.64,1.92,.56,True)
  for j in range(6):
   for i in range(4):
    xx=x-1.1+j*.44;y=.266+i*.459
    box('silver',xx,y,3.341,.425,.444,.048)
    box('ink',xx-.132,y-.06,3.31,.044,.042,.058)
    box('white',xx,y+.117,3.312,.16,.062,.012)
    for b in [-1,1]:box('iron',xx,y+b*.027+.005,3.31,.17,.01,.008)
    if a==1 and x==9.:sign('%02d'%(j+1+6*i),xx,y+.117,3.30,.046,180,'ink')
 for x in [5.72,13.5]:
  x*=a
  fern(x,3.26,.81)
 for j in range(15):
  x=(2.51+j*.91)*a
  box('soil',x,-.025,4.61,.89,.04,1.14)
 for j in range(24):
  x=a*R.uniform(2.21,3.87);z=R.uniform(4.3,13.65)
  for i in range(7):
   t=i*2.39
   rod('leaf' if i%2 else 'moss',(x,-.04,z),(x+cos(t)*.28,R.uniform(.15,.49),z+sin(t)*.28),.114,.012,n=5)
 for x in [1.66]:
  for j in range(4):
   y=.74+j*.46
   box('white',x*a,y,.206,.424,.039,.218)
   box('white',(x-.192)*a,y+.141,.206,.044,.304,.218)
   box('white',(x+.192)*a,y+.141,.206,.044,.304,.218)
   box('white',x*a,y+.292,.206,.424,.038,.218)
   box(['mint','red','page','slate'][j],x*a,y+.123,.188,.201,.209,.126)
for i in range(1,11):
 box('grout',0,.001,4+i*.95,4,.002,.006)
 for dx in [-1,0,1]:box('grout',dx,.001,4.44+(i-1)*.95,.006,.002,.96)
# Three optional annotations. The cut corner of the pass is on the wrong side.
box('red',10.1,1.16,3.293,.227,.038,.021)
use('locker','Hộc tủ 18',10.1,1.17,3.28,1.88)
box('ink',-12.42,1.975,-2.13,.51,.054,.35)
box('page',-12.42,2.01,-2.13,.48,.022,.31)
box('red',-12.42,1.75,-2.51,.056,.51,.026)
use('memo','Sổ kiến nghị',-12.42,1.78,-2.53,1.82)
box('red',12.53,.821,-4.31,.52,.048,.38)
box('page',12.53,.856,-4.31,.49,.021,.35)
for j in range(4):box('ink',12.51,.873,-4.4+j*.059,.33,.008,.012)
use('errata','Lịch đính chính',12.53,.89,-4.31,1.94)
# The signed return leaves a second occupant at the last window.
rod('ink',(.59,4.59,13.711),(.59,5.09,13.711),.28,.225,'WindowGuest')
rod('ink',(.59,5.04,13.711),(.59,5.34,13.711),.122,.161,'WindowGuest')
rod('ink',(.59,5.34,13.711),(.59,5.42,13.711),.161,.076,'WindowGuest')
# Preserve movable pieces as distinct meshes. Static objects are batched by area.
for name,(vs,fs,ms) in groups.items():
 me=bpy.data.meshes.new(name);me.from_pydata(vs,[],fs);me.update()
 mats=list(dict.fromkeys(ms))
 for key in mats:me.materials.append(M[key])
 ix={k:i for i,k in enumerate(mats)}
 me.polygons.foreach_set('material_index',[ix[k] for k in ms])
 obj=bpy.data.objects.new(name,me);scene.collection.objects.link(obj)
 obj['role']='room' if name in ['Stacks','Yard','Echo','Service','Seminar','Lobby'] else 'moving'
# Daylight review camera in the .blend only.
cam=bpy.data.cameras.new('Yard');cam.lens=20
co=bpy.data.objects.new('REF_103',cam);co.location=(0,-11.9,1.65);co.rotation_euler=(pi/2,0,0)
scene.collection.objects.link(co);scene.camera=co
# Extra cameras are for matching the offline comparison sheets.
for name,x,z,tx,tz in [('REF_115',-1.9,2.04,12,2.04),('REF_034',0,-.61,0,-7),('REF_065',-10.27,-1.36,-10.27,-18),('STUDY_01',0,-11.92,0,-18),('STUDY_02',8.8,-6,3,-7.8)]:
 view=bpy.data.objects.new(name,cam.copy())
 view.location=(x,-z,1.65)
 view.rotation_euler=(Vector((tx,-tz,1.48))-view.location).to_track_quat('-Z','Y').to_euler()
 scene.collection.objects.link(view)
sun=bpy.data.lights.new('Sky','SUN');sun.energy=2.1
so=bpy.data.objects.new('Sky',sun);so.rotation_euler=(.67,.3,.56);scene.collection.objects.link(so)
scene.world=bpy.data.worlds.new('Daylight');scene.world.color=(.38,.46,.54)
out=ROOT/'Build';out.mkdir(exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'NguoiKyThay.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(DST/'Borrow.glb'),export_format='GLB',export_yup=True,export_cameras=False,export_lights=False,export_extras=True)
(DST/'Borrow.json').write_text(json.dumps(D,ensure_ascii=False,indent=1)+'\n',encoding='utf-8')
print('BORROW',len(groups),len(D['solid']),len(D['use']))
