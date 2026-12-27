"""Small set dressing and interactive props, dimensions in metres."""
from mesh import *
U=random.uniform
pick=random.choice

def desk(g,x,z,angle=0,wide=1.65):
    with g.local(x,0,z,angle):
        g.box('table',0,.84,0,wide,.076,.8)
        g.box('edge',0,.796,0,wide-.045,.032,.78)
        for sign in [-1,1]:
            g.box('wood',sign*(wide*.5-.075),.4,0,.07,.79,.75)
            for a in [-.31,.31]:g.box('iron',sign*(wide*.5-.077),.045,a,.09,.09,.11)
        g.box('wood',0,.54,-.336,wide-.12,.48,.048)
        g.box('wood',wide/2-.345,.49,-.04,.515,.58,.657)
        for j in range(3):
            g.box('table',wide/2-.345,.29+j*.187,.308,.5,.17,.04)
            g.box('chrome',wide/2-.345,.325+j*.187,.337,.128,.016,.042)
        g.solid(0,.45,0,wide,.9,.8)

def paper(g,x,y,z,a=0,kind='sheet'):
    with g.local(x,y,z,a):
        g.box(kind,0,0,0,.21,.002,.297)
        if kind=='sheet':
            g.box('ink',-.032,.0017,-.116,.112,.001,.009)
            for j in range(11):
                w=U(.065,.17)
                g.box('ink',-.084+w/2,.0016,-.093+j*.018,w,.001,.002)
            g.box('redink',.058,.0018,.08,.04,.001,.031,.15)
def litter(g,x,z,w,d,count,y=.006):
    for i in range(count):
        X,Z=x+U(-w/2,w/2),z+U(-d/2,d/2)
        if i%4==0:paper(g,X,y+U(0,.007),Z,U(-pi,pi),pick(['sheet','oldpaper']))
        else:
            l=U(.025,.125)
            g.box(pick(['oldpaper','ink','paper','flaked']),X,y+U(0,.004),Z,l,.002,l*U(.3,1.4),U(-pi,pi))
def folders(g,x,y,z,count=5):
    for i in range(count):
        with g.local(x+U(-.04,.04),y+i*.032,z+U(-.035,.035),U(-.2,.2)):
            g.box(pick(['manila','file','binder']),0,.013,0,.238,.032,.32)
            g.box('oldpaper',.012,.015,0,.224,.023,.321)
            g.box('sheet',-.065,.03,-.073,.067,.001,.12)
def lamp(g,x,y,z,mode='steady',color='amber',shadow=False):
    # Clamp, articulated arm and bulb. Turn the shade in towards the work surface.
    side=1.0 if x<0 else -1.0
    with g.local(x,y,z,-side*pi/2):
        g.prop('desk_lamp',0,0,0)
        g.light(-.005,.462,-.223,color,1.777,3.45,mode,shadow)
        g.line('black',[(0,.012,0),(-.145,.013,.064),(-.203,.012,-.07),(-.317,.015,.018),(-.348,-.39,.07)],.005)

def radio(g,x,y,z,a=0):
    g.prop('radio',x,y,z,a)
def chair(g,x,z,a=0,fallen=False):
    with g.local(x,0,z,a):
        if fallen:
            g.box('table',0,.237,0,.463,.424,.039)
            g.box('wood',0,.047,-.355,.464,.039,.222)
            for u in [-.19,.19]:
                g.line('iron',[(u,.444,.419),(u,.43,0),(u,.012,0),(u,.012,.419)],.016)
                g.rod('iron',(u,.012,0),(u,.012,-.458),.017)
        else:
            g.prop('chair',0,.002,0)
        g.solid(0,.32,0,.45,.63,.53)
def cabinet(g,x,z,a=0,width=1.0,archive=False):
    with g.local(x,0,z,a):
        g.box('iron',0,1,-.018,width,2,.49,solid=True)
        for i in range(5):
            h=i*.39+.225
            g.box('enamel',0,h,.228,width-.044,.374,.048)
            g.box('black',0,h+.03,.253,.19,.071,.012)
            g.box('oldpaper',0,h+.03,.261,.162,.047,.004)
            g.box('chrome',0,h-.046,.281,.197,.022,.04)
        if archive:folders(g,0,2.01,0,3)
def locker(g,x,z,a,key):
    with g.local(x,0,z,a):
        g.box('iron',0,1.05,0,.92,2.10,.72,solid=True)
        g.box('black',0,1.055,.368,.857,2.025,.033)
        g.box('locker',0,1.051,.389,.817,1.985,.027)
        for j in range(7):
            for h in (1.47,.18):
                g.box('black',0,h+j*.046,.404,.563,.02,.014)
                g.box('iron',0,h+.014+j*.046,.416,.602,.01,.038)
        g.box('black',-.31,1.04,.409,.054,.172,.028)
        g.box('chrome',-.31,1.04,.436,.021,.103,.054)
        g.box('mint',0,1.9,.408,.26,.09,.014)
        g.sign('ẨN NẤP',0,1.9,.422,.052,'ink')
        g.use(key,0,1.3,.47,0,1.88)
        for j in [-1,1]:
            g.box('rust',j*.375,.067,0,.072,.134,.55)
            for h in [.38,1.58]:g.box('rust',.405,h,.41,.038,.109,.042)
def fluorescent(g,x,z,a=0,kind='lampcold',height=3.45):
    with g.local(x,height,z,a):
        g.box('iron',0,0,0,1.385,.1,.309)
        g.box('enamel',0,-.062,0,1.327,.052,.276)
        for u in (-.079,.079):
            g.rod(kind,(-.602,-.102,u),(.602,-.102,u),.024,n=10)
            for v in [-.613,.613]:g.box('iron',v,-.095,u,.051,.073,.071)
def speaker(g,x,y,z,a=0):
    with g.local(x,y,z,a):
        g.box('iron',0,0,0,.183,.18,.1)
        g.line('black',[(-.16,.42,0),(-.12,-.09,.046),(-.078,-.143,.138),(0,-.04,.22)],.009)
        g.rod('iron',(0,.024,.025),(0,.022,.225),.062)
        g.rod('enamel',(0,.03,.21),(0,-.073,.48),.069,.225,24,False)
        g.rod('black',(0,-.057,.445),(0,-.064,.467),.203,.211,24)
        g.rod('enamel',(0,-.061,.465),(0,-.084,.522),.056,.041,18)
        g.fx('speaker',0,-.08,.57)
def tag(g,text,x,y,z,a,w=1.12,color='file'):
    with g.local(x,y,z,a):
        g.box('chrome',0,0,0,w,.379,.042)
        g.box(color,0,0,.022,w-.034,.344,.013)
        g.sign(text,0,0,.038,min(.214,1.51*w/max(len(text),1)),'ivory')
        for i in [-1,1]:g.rod('chrome',(i*(w/2-.051),0,.028),(i*(w/2-.051),0,.038),.011)
def barrier(g,x,z,a=0,w=2.35):
    with g.local(x,0,z,a):
        for i in [-1,1]:
            X=i*(w/2-.12)
            g.rod('rust',(X,0,0),(X,1.18,0),.039)
            g.box('iron',X,.051,0,.116,.1,.642)
        for h in [.47,1.02]:
            g.box('oldpaper',0,h,0,w,.182,.047)
            for j in range(int(w/.36)):g.box('redink',-w*.5+.172+j*.36,h,0,.17,.186,.056)
        g.solid(0,.6,0,w,1.2,.255)
def cone(g,x,z,y=0):
    with g.local(x,y,z):
        g.box('rubber',0,.026,0,.41,.052,.41)
        g.rod('redink',(0,.052,0),(0,.68,0),.167,.035,n=16)
        for h in [.24,.44]:
            g.rod('oldpaper',(0,h,0),(0,h+.097,0),.184-h*.21,.164-h*.21,n=16)
        g.rod('black',(0,.68,0),(0,.681,0),.024)
