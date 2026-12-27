"""Original articulated apparition. Individual mesh origins correspond to the skeleton in presence.gd."""
from mesh import *
random.seed(4042)
U=random.uniform
pick=random.choice
g=Geo()
def shell(mat,loops,seg=36,wrinkle=0,shape=None,uvscale=1):
    # loops specify height, half-width, half-depth, center z and optional center x.
    P=[]
    for j,row in enumerate(loops):
        y,w,d,z=row[:4]
        x=row[4] if len(row)>4 else 0
        ring=[]
        for i in range(seg):
            a=tau*i/seg
            wav=wrinkle*(.68*sin(9*a+y*.71)+.23*sin(18*a-y*1.2)+.32*sin(13*a+y*3.712))
            p=(x+(w+wav)*sin(a),y,z+(d+wav)*cos(a))
            ring.append(shape(p,a,j) if shape else p)
        P.append(ring)
    N=[]
    for j in range(len(P)):
        ring=[]
        for i in range(seg):
            h=sub(P[j][(i+1)%seg],P[j][i-1])
            v=sub(P[min(j+1,len(P)-1)][i],P[max(j-1,0)][i])
            ring.append(unit(cross(h,v)))
        N.append(ring)
    for j in range(len(P)-1):
        for i in range(seg):
            f=[(i,j),(i+1,j),(i+1,j+1),(i,j+1)]
            g.polygon(mat,[P[v][u%seg] for u,v in f],[(u/seg*uvscale,(1-v/(len(P)-1))*uvscale) for u,v in f],[N[v][u%seg] for u,v in f])
    g.polygon(mat,P[0][::-1]);g.polygon(mat,P[-1])
def strand(path,width,angle=0):
    edge=[]
    for i,p in enumerate(path):
        k=i/(len(path)-1)
        w=width*(1-k**2.5)*.96+.00007
        side=(w*cos(angle+k*.66),0,-w*sin(angle+k*.66))
        edge.append((add(p,side),sub(p,side)))
    for (a,b),(c,d) in zip(edge,edge[1:]):
        g.polygon('ghost_hair',[a,b,d,c],[(1,0),(0,0),(0,1),(1,1)])

def head():
    g.section='Head'
    def face(p,a,j):
        x,y,z=p
        xx=abs(x)
        factor=max(0.,cos(a))
        def gauss(u,w,v,h):return math.exp(-((xx-u)/w)**2-((y-v)/h)**2)
        # Model cheekbones, nasal bridge and lids directly in the continuous surface.
        eye=.147+.08*(xx-.05)+.0023*(1 if x>0 else -1)
        z+=factor*(.015*gauss(.07,.028,.103,.024)-.014*gauss(.071,.031,.064,.023)
            -.017*gauss(.052,.031,eye,.022)+.009*gauss(.055,.038,.177,.013)
            +.009*gauss(.05,.022,eye,.009)+.004*gauss(.047,.028,eye-.012,.0037)
            +.021*gauss(0,.014,.129,.044)+.028*gauss(.0,.011,.10,.013)
            +.011*gauss(.014,.008,.094,.008)-.004*gauss(.012,.006,.089,.004))
        side=max(0,min(1,(x+.029)/.058))
        dy=(y-.029-.004*(2*side*side*(3-2*side)-1))/.059
        dx=(x+.003*sin(48*y))/.037
        opening=sqrt((dx*(1+.065*dy))**2+dy*dy)
        z+=factor*(.007*math.exp(-((opening-1.03)/.117)**2)-.071/(1+math.exp(min(35,(opening-.819)*19.))))
        return (x,y,z)
    contour=[(-.044,.026,.023,.065),(-.038,.043,.041,.056),(-.027,.052,.055,.049),(.011,.068,.075,.041),(.048,.084,.083,.037),(.082,.103,.1,.026),(.112,.114,.114,.013),(.137,.115,.119,.012),(.167,.117,.127,.009),(.192,.119,.128,.006),(.241,.12,.122,-.004),(.278,.109,.116,-.009),(.311,.076,.091,-.013),(.332,.021,.042,-.014)]
    loops=[]
    for a,b in zip(contour,contour[1:]):
        steps=8 if -.036<a[0]<.18 else 3
        loops.extend([tuple((1-t)*v+t*w for v,w in zip(a,b)) for t in np.arange(steps)/steps])
    loops.append(contour[-1])
    shell('mask',loops,106,.00041,face)
    for i in [-1,1]:
        g.orb('flesh',.112*i,.119,.012,.019,.041,.014,11,9)
    for j in range(9):
        X=(j-4)*.0068
        f=math.sqrt(max(0,1-(X/.034)**2))
        for t in [-1,1]:
            Y=.031+t*.051*f+(.004 if X>0 else -.004)
            if t<0 and j in [1,6]:continue
            Z=(.106 if t>0 else .084)-.134*abs(X)
            width=U(.0021,.00363)
            mid=(X+U(-.0006,.0006),Y-U(.004,.008)*t,Z+.001)
            tip=add(mid,(U(-.0021,.0007),-U(.002,.008)*t,U(-.002,.001)))
            g.rod('tooth',(X,Y,Z-.002),mid,width*.97,width,7)
            g.rod('tooth',mid,tip,width,U(.00033,.00158),7)
    # A dense mass behind the face plus tapered, wind-swept strands with curved ends.
    g.orb('ghost_hair',.001,.233,-.047,.139,.126,.133,36,18)
    for i in range(326):
        a=U(.642,5.72)
        length=U(.367,.854)
        off=U(-.004,.021)
        pts=[(.042*sin(a),.344+U(-.002,.009),-.028+.049*cos(a)),(.088*sin(a),.323,.079*cos(a)-.011),(.121*sin(a),.289,.12*cos(a)-.009),(.137*sin(a),.254,.135*cos(a)-.009),(.143*sin(a),.211,.149*cos(a)-.011)]
        phase=U(0,tau)
        for j in range(13):
            t=(j+1)/13
            x=(.139+off+.057*t)*sin(a)+.013*t+sin(t*9+a*3)*.009+.009*sin(phase+15*t)
            y=.212-t*length
            z=(.156+off)*cos(a)-.011+sin(t*5+a*3)*.017+t*.154*cos(a)
            pts.append((x,y,z))
        strand(pts,U(.0011,.0069),a+U(-.626,.626))
    for i in range(87):
        x=U(-.101,.097) if i>34 else U(-.061,-.003)
        direction=1 if x>0 else -1
        length=U(.078,.238) if direction<0 else U(.046,.165)
        points=[(x*.181,.343,.027),(x*.54,.312,.079),(x*.761,.28,.111-abs(x)*.19)]
        for k in range(9):
            q=k/8.
            px=x*(.823+.21*q)+direction*.044*sin(q*2.19)
            points.append((px,.263-length*q,.134+.038*sin(q*2.3)-.31*abs(px)+U(-.0011,.0011)))
        strand(points,U(.00033,.00171),U(-.33,.31))

def arms():
    for side,s in [(-1,'L'),(1,'R')]:
        g.section='Upper'+s
        shell('shroud',[(-.528,.062,.069,.026,.102*side),(-.463,.071,.073,.013,.093*side),(-.439,.068,.069,.013,.09*side),(-.392,.062,.066,.007,.085*side),(-.24,.078,.081,0,.043*side),(-.13,.085,.088,.002,.028*side),(-.049,.084,.098,.017,0),(.034,.069,.07,.006,0),(.067,.021,.029,.002,0)],25,.0051)
        g.section='Lower'+s
        shell('shroud',[(-.318,.064,.057,.039,.012*side),(-.279,.06,.056,.033,.011*side),(-.244,.066,.061,.028,.009*side),(-.084,.068,.063,.011),(.019,.058,.055,.002),(.066,.044,.041,0)],22,.004)
        shell('flesh',[(-.601,.027,.022,.139,.017*side),(-.501,.043,.033,.11,.018*side),(-.438,.031,.033,.086,.025*side),(-.381,.036,.034,.072,.02*side),(-.243,.052,.047,.028,.009*side)],22,.002)
        for j in range(5):
            dx=(j-2)*side*.017
            a=(dx+.021*side,-.548+abs(j-2)*.019,.128)
            b=(dx*1.479+.024*side,-.673+abs(j-2)*.039,.134+U(-.009,.021))
            c=add(b,(-.008*side,-.055,.025))
            tip=add(c,(-.008*side,-.037,.032))
            g.rod('flesh',a,b,.011,.007,7)
            g.rod('flesh',b,c,.008,.005,7)
            g.rod('ghost_hair',c,tip,.005,.0004,6)
        for j in range(9):
            t=U(0,tau);X=.062*sin(t);z=.056*cos(t)+.038
            g.rod('fabric',(X,-.281,z),(X+.007,-.318-U(.018,.12),z+.021),.005,.0003,4)
def body():
    g.section='Body'
    shell('shroud',[(1.104,.106,.086,-.04),(1.171,.131,.088,-.019),(1.225,.151,.11,-.022),(1.378,.168,.119,0),(1.529,.189,.135,.026),(1.66,.221,.135,.035),(1.716,.205,.098,.033),(1.788,.082,.071,.034)],40,.0085)
    shell('flesh',[(1.691,.096,.086,.029),(1.827,.063,.068,.083),(1.948,.062,.058,.135),(2.029,.082,.081,.148)],24,.004)
    for i in [-1,1]:
        g.polygon('blouse',[(i*.076,1.798,.068),(i*.143,1.738,.114),(i*.055,1.529,.184),(0,1.703,.176)])
        g.line('fabric',[(i*.076,1.798,.068),(i*.143,1.738,.114),(i*.055,1.529,.184),(0,1.703,.176)],.005)
        g.rod('ghost_mouth',(i*.043,1.699,.181),(i*.081,1.337,.128),.005,.002)
    g.line('fabric',[(0,1.712,.176),(-.028,1.651,.195),(-.014,1.507,.191),(.031,1.278,.153),(.023,1.226,.119)],.009)
    for j in range(5):g.orb('bone',0,1.654-j*.094,.174-j*.012,.008,.008,.007,7,5)
    # A frayed, drooping identification badge, still attached to the lanyard.
    g.box('edge',.034,1.248,.151,.104,.063,.009,-.19)
    g.box('oldpaper',.032,1.248,.156,.094,.054,.003,-.19)
    g.box('ink',.053,1.248,.164,.029,.033,.004,-.19)
    for j in range(3):g.box('ink',.013,1.258-.01*j,.159,.034,.003,.002,-.19)
    g.section='Skirt'
    def hem(p,a,j):
        x,y,z=p
        if j==0:y+=.05*sin(11*a)+.049*sin(19*a)+U(-.036,.064)
        return (x,y,z)
    shell('fabric',[(.143,.292,.262,-.147),(.346,.247,.219,-.137),(.684,.231,.189,-.099),(.96,.198,.162,-.067),(1.113,.171,.153,-.043),(1.208,.172,.128,-.018)],67,.017,hem)
    for i in range(43):
        t=U(0,tau)
        r=U(.235,.303)
        g.rod('fabric',(.198*sin(t),.74,.164*cos(t)-.095),(r*sin(t),U(.029,.279),r*cos(t)-.113),U(.013,.034),.003,6)
    for i in [-1,1]:
        g.rod('flesh',(.112*i,.379,-.031),(.096*i,.082,.024),.039,.031,9)
        g.orb('flesh',.096*i,.074,.055,.039,.037,.088,13,8)
if __name__=='__main__':
    body();arms();head();g.write('Caller',False)
