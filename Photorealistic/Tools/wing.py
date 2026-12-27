"""A11. Two exits per lecture room give the pursuer and player alternate paths."""
from props import *
random.seed(117)
s=Source()
g=Geo()
box,rod,line,sign,light=g.box,g.rod,g.line,g.sign,g.light
names={101:'GIẢNG ĐƯỜNG',102:'PHÒNG TRỰC',103:'PHÒNG MÁY',104:'PHÒNG ĐIỆN',105:'LƯU TRỮ',106:'GIẢNG ĐƯỜNG',107:'PHÁT THANH',108:'Y TẾ'}
def wall(x,z,w,a=0):
    with g.local(x,0,z,a):
        box('wall',0,1.81,0,w,3.62,.172,scale=3.53,solid=True)
        box('paint',0,.663,0,w+.002,1.324,.188,scale=2.18)
        box('trim',0,1.33,0,w+.005,.043,.204)
        box('skirt',0,.086,0,w+.005,.171,.212)
        box('cement',0,3.47,0,w,.269,.289,scale=1.8)
        if w>2:
            for i in [-1,1]:
                X=U(-w*.39,w*.39)
                box('outlet',X,.49,.111*i,.16,.104,.023)
                for dx in [-.043,.043]:
                    for h in [.479,.503]:box('black',X+dx,h,.128*i,.012,.011,.012)
def window(x,z,side):
    with g.local(x,0,z,-side*pi/2):
        box('paint',0,.469,0,9.89,.938,.187,scale=2.6)
        box('wall',0,3.28,0,9.89,.672,.19,scale=2.9)
        box('skirt',0,.089,.055,9.89,.177,.119)
        for i in (-1,1):box('wall',i*4.136,1.94,0,1.64,2.11,.203,scale=2.4)
        g.solid(0,1.74,0,9.9,3.48,.186)
        box('cement',0,.966,0,6.7,.135,.394,scale=1.46)
        for j in range(9):
            X=(j-4)*.818
            box('iron',X,1.993,.009,.059,1.958,.094)
            if j<8:box('rainpane',X+.409,1.989,-.037,.793,1.884,.016)
        for Y in [1.064,2.436,2.91]:box('iron',0,Y,0,6.56,.067,.131)
        for j in range(1,9):
            X=(j-4.5)*.818
            box('iron',X,2.074,.039,.014,.75,.086)
            box('iron',X-.047,1.66,.044,.158,.031,.106)
        for j in range(21):
            rod('rust',(-3.25+j*.325,1,-.16),(-3.25+j*.325,2.93,-.16),.01,n=6)
        if side>0:
            for side2 in [-1,1]:
                for j in range(8):
                    X=side2*(3.33-j*.128)
                    box('blind',X,1.99,.188,.151,1.937,.008,U(-.86,.86),scale=1.61)
        rod('iron',(-3.41,3,.183),(3.41,3,.183),.024)
        for j in range(3):box('oldpaper',U(-2.8,2.8),1.041,.113,.143,.005,.11,U(-.16,.16))
def door(side,center,num,primary=True):
    a=-side*pi/2
    with g.local(2.24*side,0,center,a):
        for x in (-.77,.77):
            box('frame',x,1.263,0,.092,2.526,.25)
            box('iron',x,.099,0,.099,.198,.269)
        box('frame',0,2.52,0,1.641,.107,.25)
        box('wall',0,3.206,0,1.679,.814,.174,scale=2.35)
        box('rainpane',0,2.68,0,1.49,.245,.043)
        box('frame',0,2.808,0,1.642,.055,.224)
        for x in [-.25,.25]:box('frame',x,2.68,0,.04,.245,.21)
        if primary:
            tag(g,'A11  ·  %s'%num,0,3.047,.117,0,1.34,'redink' if num==107 else 'file')
            sign(names[num],0,2.68,.117,.092,'ivory',lit=True)
            box('outlet',1.046,1.42,.109,.133,.192,.041)
            box('iron',1.046,1.43,.137,.066,.101,.022)
        if num==107:
            g.prop('door107',0,0,0)
            # keypad on the lift side of the jamb
            box('iron',-1.104,1.43,.155,.379,.567,.14)
            box('rubber',-1.104,1.43,.226,.331,.532,.021)
            box('lit_red',-1.104,1.592,.239,.258,.092,.009)
            for r in range(4):
                for c in range(3):
                    box('enamel',-1.19+c*.084,1.465-.075*r,.249,.066,.049,.028)
            g.use('keypad',-1.104,1.419,.292,0,2.16)
            light(-1.09,1.622,.448,'red',.74,2.92,'pulse')
        else:
            # Open door rests inside the room, flush with the wall.
            X=1.0 if primary else -1.0
            with g.local(1.536*X,0,-.188):
                box('door',0,1.236,0,1.452,2.45,.076,scale=1.52)
                box('wood',0,.614,-.044,1.193,.943,.034)
                box('frame',0,1.747,-.048,1.126,.747,.032)
                box('glass',0,1.747,-.073,.988,.639,.021)
                for i in range(6):box('iron',0,.224+.05*i,-.071,.556,.032,.026)
                box('iron',X*.577,1.092,-.067,.109,.258,.049)
                box('chrome',X*.527,1.144,-.132,.199,.033,.064)
                for j in [0,1]:box('rust',-X*.711,.401+1.614*j,0,.046,.159,.14)
        box('iron',0,.005,0,1.482,.01,.255)
def clock(x,y,z,a=0):
    with g.local(x,y,z,a):
        rod('iron',(0,0,0),(0,0,.088),.328,n=48)
        rod('oldpaper',(0,0,.085),(0,0,.094),.296,n=48)
        for j in range(12):
            t=j*tau/12
            rod('black',(.236*sin(t),.236*cos(t),.1),(.276*sin(t),.276*cos(t),.1),.009,n=5)
        for j,r,d,m in [(2.28/12,.161,.016,'ink'),(17/60,.219,.01,'ink'),(39/60,.249,.006,'redink')]:
            rod(m,(0,0,.119),(r*sin(tau*j),r*cos(tau*j),.119),d,n=6)
        rod('black',(0,0,.124),(0,0,.13),.023,n=12)
def hall():
    g.section='Arcade'
    box('tile',0,-.079,0,4.58,.158,44.21,scale=3.19)
    g.solid(0,-.236,0,24.21,.471,44.37)
    box('ceiling',0,3.723,0,24.24,.216,44.21,scale=3.56)
    for side in [-1,1]:
        box('iron',side*1.75,3.377,0,.314,.174,43.94)
        for j in range(3):
            X=side*(1.249+j*.135)
            rod('rust' if j==1 else 'iron',(X,3.399,-21.98),(X,3.399,21.98),.054 if j==1 else .033,n=7)
        for j in range(17):
            z=-20+j*2.49
            box('iron',side*1.55,3.314,z,1.102,.044,.044)
            box('iron',side*1.104,3.452,z,.024,.303,.024)
        for z in (-21.03,21.03):wall(2.24*side,z,2.09,pi/2)
        for z in (20,10,0,-10,-20):
            box('cement',side*2.087,1.796,z,.342,3.59,.549,scale=1.92,solid=True)
            box('paint',side*2.087,.657,z,.352,1.314,.559,scale=1.92)
            box('skirt',side*2.087,.09,z,.362,.18,.57)
            box('trim',side*2.087,1.33,z,.362,.04,.57)
            box('wall',0,3.229,z,3.901,.426,.514,scale=2.36)
            rod('iron',(side*1.95,2.88,z),(side*1.95,2.39,z),.037,n=6)
        for z in [-15,-5,5,15]:
            box('iron',side*1.194,3.321,z,.025,.106,9.734)
        for z in [-20.1,-.1,19.9]:
            for xx in [1.484,1.713]:
                X=xx*side
                line('black',[(X,3.43,z-.9),(X,3.036,z-.477),(X,2.988,z+.32),(X,3.355,z+.94)],.021)
    wall(0,-22,4.61)
    for side in (-1,1):wall(side*1.695,22,1.217)
    box('wall',0,3.087,22,2.232,1.095,.174,scale=3.54)
    g.solid(0,1.75,21.884,2.214,3.5,.19)
    for z in [-18,-13,-8,-3,2,7,12,17]:
        hot=z in [-18,-8,2,12,17]
        fluorescent(g,0,z,pi/2,'lampcold' if hot else 'outlet',3.486)
        if hot:light(.034,3.041,z,'sick' if z in [-8,12] else 'moon',2.4,6.48,'blink' if z in [-8,12] else 'steady',True)
    for z in [-19.35,-9.35,.65,10.65]:
        with g.local(0,2.791,z):
            box('iron',0,0,0,1.18,.34,.113)
            box('exitlight',0,0,0,1.103,.274,.122)
            for i in [-1,1]:rod('iron',(.41*i,.17,0),(.41*i,.733,0),.009,n=4)
            sign('↑   A11',0,0,.071,.166,'mint',0,0,'bold',True)
            sign('LỐI RA   ↑',0,0,-.071,.139,'mint',pi,0,'bold',True)
    for x,z in [(-1.73,15.1),(1.73,5),(-1.73,-5),(1.73,-15)]:
        locker(g,x,z,-math.copysign(pi/2,x),'hide_'+str(z))
    for x,z in [(2.09,14.85),(-2.09,4.75),(2.09,-5.15),(-2.09,-15.96)]:
        a=-math.copysign(pi/2,x)
        with g.local(x,0,z,a):
            box('frame',0,1.71,0,1.779,1.24,.089)
            box('board',0,1.71,.047,1.683,1.144,.021)
            for j in range(8):
                u=-.573+(j%4)*.374;v=1.963-int(j/4)*.497
                box(pick(['sheet','manila','oldpaper']),u,v,.07,.297,.412,.015)
                for k in range(6):
                    box('ink',u,v+.101-k*.042,.08,.204 if k==0 else U(.14,.235),.009,.002)
                rod('redink',(u,v+.18,.08),(u,v+.18,.098),.014)
            sign('THÔNG BÁO',0,2.479,.027,.113,'ivory')
            if z>10: g.use('notice',0,1.733,.116,0,1.85)
    # Guard rails, old fire hose, abandoned cleaning trolley and overhead cable bundles
    for side,z in [(1,9.19),(-1,-.86),(1,-10.83)]:
        with g.local(side*2.05,0,z,-side*pi/2):
            box('redink',0,1.38,0,.649,.79,.194)
            box('glass',0,1.38,.097,.554,.68,.028)
            rod('redink',(0,1.4,.129),(0,1.4,.162),.203,n=25)
            sign('PCCC',0,1.402,.167,.087,'ivory')
            g.prop('extinguisher',-.051,.002,.244,.198)
            g.prop('alarm_button',0,1.966,-.086)
    for x,z,a in [(-1.74,19.37,.12),(-1.814,11.348,-.397),(1.71,-8.982,.53),(-1.73,-9.612,.741)]:
        g.prop('bag' if x<0 else 'carton',x,.004,z,a)
    g.prop('carton',-1.706,10.839,.13)
    for side,z in [(-1,18.88),(1,8.63),(-1,-1.13),(1,-11.12)]:
        speaker(g,side*2.104,2.653,z,-side*pi/2)
    for z in (17.2,6.44,-3.48,-13.45):
        pts=[(-1.61,3.388,z),(-1.25,3.173,z+.14),(-.733,2.952,z+.32),(.084,2.891,z+.49),(.951,3.102,z+.45),(1.694,3.37,z+.68)]
        line('black',pts,.013)
        line('black',[(x,y-.176,z+.061) for x,y,z in pts],.009)
    for j in range(16):
        z=U(-19,17)
        if abs(z)<2.5:continue
        x=pick([-1,1])*U(.9,1.62)
        litter(g,x,z,1.011,2.09,15)
    chair(g,-1.14,8.781,-.77,True)
    chair(g,1.363,-1.428,.39,True)
    box('manila',-1.433,.21,-18.555,.734,.42,.492,.178,True)
    folders(g,-1.415,.43,-18.585,4)
    for z in [-15,1.5,11.55]:g.fx('drip',-.809,3.214,z)
    # Lift back to the rain
    with g.local(0,0,21.818,pi):
        box('iron',0,2.691,0,2.766,.361,.19)
        for i in [-1,1]:
            box('iron',i*1.227,1.281,0,.313,2.564,.19)
            g.prop('lift_left' if i==1 else 'lift_right',i*.526,1.267,.034)
            box('black',i*1.101,1.326,.083,.113,2.652,.133)
            box('chrome',i*1.075,1.411,.164,.016,2.298,.016)
        box('ink',0,2.703,.112,.931,.225,.104)
        sign('▼    01',0,2.698,.176,.164,'signal',0,0,'bold',True)
        box('iron',1.474,1.332,.056,.172,.492,.14)
        rod('lit_red',(1.471,1.403,.134),(1.471,1.403,.143),.046,n=18)
        sign('A1    /    SẢNH',0,2.984,.092,.166,'ivory')
        light(0,2.613,.59,'red',1.88,4.54,'pulse')
        g.use('lift',0,1.551,.273,0,2.68)
    tag(g,'KHU A11',0,2.95,-21.847,0,1.73)
    clock(-.01,2.28,-21.856)
    sign('VẮNG MẶT',.018,1.427,-21.83,.361,'blood',0,0,'serif')
    light(.02,2.418,-21.18,'red',2.2,5.63,'pulse')
    for i in [-1,1]:
        box('iron',i*1.441,2.34,-21.796,.319,.696,.198)
        box('lit_red',i*1.441,2.34,-21.684,.184,.574,.03)
def elevator():
    g.section='Cabin'
    # The camera can see the actual corridor as the steel doors retract.
    box('tile',0,-.08,23.54,3.411,.16,3.33,scale=2.43)
    box('iron',0,3.073,23.52,3.42,.134,3.39,scale=1.72)
    box('iron',0,1.51,25.158,3.42,3.03,.114)
    for i in range(5):
        box('lift',-.67*2+i*.67,1.568,25.05,.659,2.811,.114,scale=1.81)
    for i in [-1,1]:
        side=i*1.626
        for j in range(5):
            box('lift',side,1.543,22.468+.569*j,.103,2.938,.563,scale=1.74)
        box('iron',1.68*i,1.511,23.56,.065,3.034,3.369)
        box('iron',i*1.36,1.559,22.112,.633,3.126,.17)
        box('lift',i*1.368,1.432,22.221,.582,2.851,.064,scale=1.87)
        box('chrome',i*1.059,1.311,22.031,.026,2.602,.471)
        box('black',i*1.1,1.298,22.269,.046,2.57,.069)
        box('iron',i*1.49,.104,23.612,.188,.19,2.753)
        box('iron',i*1.49,2.852,23.612,.164,.29,2.719)
        box('lampwarm',i*1.384,2.804,23.58,.042,.044,2.721)
        rod('chrome',(1.45*i,.97,22.548),(1.45*i,.97,24.823),.038,n=24)
        for z in [22.669,23.684,24.71]:rod('iron',(1.45*i,.97,z),(side,.97,z),.022,n=9)
    rod('chrome',(-1.452,.978,24.843),(1.452,.978,24.843),.041,n=24)
    box('iron',0,.102,24.941,3.149,.204,.104)
    box('iron',0,2.821,22.093,2.345,.519,.352)
    box('black',0,2.775,22.291,1.274,.34,.055)
    g.prop('lift_display',0,2.766,22.331)
    for k in range(4):
        box('chrome',0,.009,21.976+k*.061,2.143,.019,.047)
    box('iron',1.32,1.59,22.257,.307,1.465,.052)
    box('black',1.32,2.111,22.287,.247,.228,.032)
    sign('A1',1.32,2.112,22.308,.116,'signal',lit=True)
    for j in range(6):
        for k in range(2):
            x=1.266+k*.111
            y=1.839-.144*j
            rod('chrome',(x,y,22.295),(x,y,22.324),.048,n=20)
            rod('lit_red' if j==5 and k==0 else 'black',(x,y,22.326),(x,y,22.335),.037,n=20)
            sign(str(11-j*2+k),x,y,22.34,.036,'ivory',lit=True)
    sign('KHẨN CẤP',1.319,1.001,22.318,.039,'ivory')
    for k in range(9):box('black',-1.314,2.213+.018*k,22.261,.181,.011,.013)
    box('iron',-1.315,1.48,22.281,.338,.487,.028)
    box('oldpaper',-1.315,1.48,22.302,.298,.452,.018)
    sign('A11',-1.315,1.616,22.315,.064,'blood')
    sign('TẢI TRỌNG',-1.315,1.501,22.315,.034,'ink')
    sign('630 kg',-1.315,1.422,22.315,.052,'ink')
    sign('08 NGƯỜI',-1.315,1.331,22.315,.031,'ink')
    for k in range(3):
        box('lampcold',-.852+k*.852,2.98,23.418,.719,.071,1.771)
    light(.042,2.744,23.45,'warm',1.997,3.926,'cabin',True)
    light(-.544,1.622,23.744,'red',2.513,3.22,'emergency')
    sign('CÓ MẶT',0,1.765,24.978,.338,'blood',pi,0,'serif')
    for i in range(8):
        x=-.744+.202*i
        for j in range(4):
            rod('redink',(x+.033*j,1.342,24.967),(x+.033*j+.019,1.487,24.967),.004,n=4)
        rod('redink',(x-.027,1.348,24.961),(x+.134,1.461,24.961),.005,n=4)
    for x in [.872,.922]:rod('redink',(x,1.342,24.967),(x+.012,1.487,24.967),.005,n=4)
def classroom(x,z,num):
    with g.local(x,0,z):
        box('frame',0,1.826,-4.764,5.967,1.831,.121)
        box('board',0,1.826,-4.685,5.837,1.716,.067,scale=2.42)
        box('iron',0,.928,-4.565,5.993,.078,.291)
        for j in range(8):box('sheet',U(-2.641,2.767),.986,-4.479,.071,.016,.019)
        clock(3.573,2.382,-4.845)
        sign('A11    /    %s'%num,-1.89,2.364,-4.64,.138,'chalk')
        sign('Sĩ số     41',2.12,2.367,-4.64,.156,'chalk',face='serif')
        sign('Vắng      1',2.12,2.014,-4.64,.154,'chalk',face='serif')
        sign('Đừng trả lời.' if num==101 else 'Đủ rồi.  42.',-.471,1.745,-4.63,.385,'chalk' if num==101 else 'blood',face='serif')
        for i in range(8):
            q=-2.677+i*.29;Y=1.226+U(-.035,.035)
            for j in range(4):rod('chalk',(q+.043*j,Y,-4.639),(q+.043*j+.011,Y+.18,-4.637),.006,n=4)
            rod('chalk',(q-.017,Y+.011,-4.632),(q+.172,Y+.154,-4.632),.006,n=4)
        for i in range(1 if num==101 else 2):rod('chalk',(-.314+i*.047,1.233,-4.639),(-.293+i*.047,1.403,-4.637),.006,n=4)
        U(-.035,.035) # preserve the seeded desk arrangement
        for i in (-1,1):
            fluorescent(g,i*1.32,-4.044,0,'lampwarm' if num==101 else 'lampcold',3.229)
        desk(g,0,-3.284,0,2.483)
        lamp(g,-.836,.882,-3.355)
        folders(g,.844,.881,-3.311,6)
        if num==101:
            box('file',0,.914,-3.246,.582,.063,.393,-.122)
            for i in [-1,1]:
                paper(g,i*.126,.961,-3.245,.04)
            box('file',0,.966,-3.508,.759,.164,.019)
            sign('SỔ ĐIỂM DANH',0,.965,-3.492,.069,'ivory')
            g.use('register',0,1.034,-3.097,0,2.274)
        else:
            g.prop('tape106',.036,.9,-3.177)
            g.use('tape106',.036,1.029,-3.14,0,2.31)
            radio(g,.523,.887,-3.515)
        for row in range(4):
            for col in [-1,0,1]:
                X=col*2.666;Z=-1.236+row*1.488
                if row==1 and col==0:continue
                if num==106 and row in [1,2] and col==1:continue
                ang=U(-.058,.05) if num==101 else U(-.26,.26)
                with g.local(X,0,Z,ang):
                    s.put(g,'BanHoc',(0,0,0),pi)
                    s.put(g,'GheBang',(0,0,.517),pi)
                    g.solid(0,.403,.218,1.894,.807,.915)
                    if random.random()<.47:paper(g,U(-.684,.65),.807,.02,U(-.45,.45))
        for q in (-1,1):
            g.prop('fan',q*2.226,3.518,1.012)
            fluorescent(g,q*2.634,1.126,pi/2,'lampcold' if (q==1 and num==101) else 'outlet')
        litter(g,0,1.15,6.37,5.77,46)
        if num==106:
            chair(g,2.116,1.412,.563,True);chair(g,2.664,.569,-.97,True)
            for i in range(8):
                box('redink',U(-1.27,1.27),U(.013,.017),U(-2.26,-1.658),U(.06,.184),.003,U(.112,.343),U(-pi,pi))
        light(.12,2.691,-3.274,'warm' if num==101 else 'sick',2.11,5.166,'steady' if num==101 else 'blink',True)
        light(3.076,2.87,.119,'moon',1.699,5.38)

def monitor(x,y,z,a=0,on=True):
    with g.local(x,y,z,a):
        # Moulded CRT enclosure, stepped bezel, inset face, vents and a separate keyboard.
        def ring(w,h,d):
            out=[]
            for i in range(32):
                a=tau*i/32.
                X=math.copysign(abs(cos(a))**.292,cos(a))
                Y=math.copysign(abs(sin(a))**.292,sin(a))
                out.append((X*w,.247+h*Y,d))
            return out
        def join(m,r1,r2):
            for i in range(32):g.polygon(m,[r1[i-1],r1[i],r2[i],r2[i-1]],scale=.922)
        back=ring(.122,.113,-.284)
        top=ring(.257,.202,.05)
        bezel=ring(.268,.206,.164)
        front=ring(.261,.198,.189)
        inside=ring(.226,.164,.192)
        seat=ring(.219,.158,.183)
        g.polygon('plastic',back[::-1])
        join('plastic',back,top)
        join('plastic',top,bezel)
        join('plastic',bezel,front)
        join('plastic',front,inside)
        join('rubber',inside,seat)
        g.polygon('terminal' if on else 'glass',seat,scale=.44)
        box('plastic',0,.031,-.009,.388,.062,.279)
        box('iron',0,.071,.031,.358,.034,.194)
        for j in range(11):
            box('ink',(j-5)*.026,.453,.098,.014,.006,.064)
        for side in [-1,1]:
            for j in range(7):
                box('ink',side*.266,.337-.015*j,.127,.003,.006,.046)
        for k in range(4):
            box('trim',.094+.023*k,.071,.193,.014,.014,.008)
        box('rubber',0,.017,.312,.495,.025,.163)
        for j in range(5):
            for i in range(15):
                if j==4 and i in (4,5,6,7,8,9):continue
                space=j==4 and i==3
                box('keyboard',(i-7)*.0319+(.096 if space else 0),.034,.253+j*.03,.214 if space else .0284,.016,.025)
        g.orb('plastic',.328,.023,.318,.035,.023,.051,10,6)
        line('black',[(.326,.023,.285),(.316,.009,.234),(.364,.009,.156),(.343,.01,-.16),(.172,.035,-.228)],.004,n=4)
        box('mint' if on else 'lit_red',.201,.068,.195,.018,.009,.007)
        if on:
            g.prop('crt',0,.246,.19)
def archive(x,z):
    with g.local(x,0,z):
        for j in [-1,0,1]:
            X=2.37*j
            with g.local(X,0,.331):
                for a in [-1,1]:
                    for b in [-1,1]:box('iron',a*.303,1.159,b*1.988,.05,2.318,.052)
                for h in [.158,.667,1.177,1.686,2.194]:
                    box('iron',0,h,0,.679,.048,4.108)
                    for k in range(5):
                        if random.random()<.32:continue
                        Z=(k-2)*.744
                        if k%2==0:
                            box('manila',0,h+.2,Z,.541,.364,.628,U(-.03,.03),scale=.7)
                            for t in [-1,1]:box('oldpaper',t*.276,h+.216,Z,.007,.135,.22)
                        else:
                            for m in range(6):
                                zz=Z+(m-2.5)*.093
                                hh=U(.278,.399)
                                box(pick(['manila','oldpaper','file','binder','redink']),0,h+.029+hh/2,zz,.395,hh,.083)
                                for t in [-1,1]:box('sheet',t*.2,h+.244,zz,.006,.145,.051)
                g.solid(0,1.113,0,.673,2.22,4.076)
        desk(g,0,-3.596)
        lamp(g,-.692,.881,-3.721)
        folders(g,.531,.887,-3.61,4)
        paper(g,-.042,.9,-3.477,.113)
        g.use('evidence105',0,1.038,-3.402)
        for j in range(6):cabinet(g,-3+j*1.087,4.513,pi)
        g.prop('carton',-3.45,.011,-4.13,-.34)
        g.prop('carton',-2.659,.011,-4.159,.22)
        tag(g,'HỒ SƠ SINH VIÊN',0,2.476,-4.835,0,3.362)
        fluorescent(g,-1.16,.214,pi/2,'lampwarm')
        light(-1.15,2.985,.44,'warm',1.86,5.542,'blink',True)
        light(0,2.47,-3.68,'warm',1.35,4.42)
        litter(g,0,0,8.28,8.004,69)
def office(x,z):
    with g.local(x,0,z):
        for j in range(4):cabinet(g,-3.3+j*1.109,4.54,pi,archive=j%2==0)
        for j in range(3):cabinet(g,-3.62+j, -4.475,0,.931)
        desk(g,0,-3.218,0,2.48)
        radio(g,-.602,.887,-3.25)
        lamp(g,.68,.886,-3.384)
        g.prop('tape102',.039,.897,-3.08)
        g.use('tape102',.039,1.053,-3.039,0,2.32)
        desk(g,2.543,.21,-pi/2,2.376)
        monitor(2.538,.883,.104,-pi/2)
        folders(g,2.583,.883,.971,5)
        desk(g,-1.125,1.422,.19)
        folders(g,-1.597,.886,1.28,8)
        chair(g,-.953,2.157,2.915)
        paper(g,-.838,.894,1.482,.144)
        g.use('evidence102',-.838,1.04,1.559)
        lamp(g,-.636,.882,1.225)
        clock(2.694,2.206,-4.854)
        tag(g,'TRỰC ĐÊM',0,2.184,-4.842,0,1.626)
        fluorescent(g,0,-2.384,0,'lampwarm')
        g.prop('fan',0,3.53,.143)
        light(-.13,2.714,-2.379,'warm',2.47,5.98,'steady',True)
        light(2.2,1.242,.104,'teal',.73,2.882,'blink')
        litter(g,0,0,7,7,41)
def lab(x,z):
    with g.local(x,0,z):
        for i in [-1,0,1]:
            X=i*2.448
            for row in [0,1]:
                Z=row*2.79-.442
                desk(g,X,Z,0,1.748)
                monitor(X-.329,.889,Z-.102,0,(i+row)%2==0)
                monitor(X+.414,.883,Z-.102,0,False)
                if i!=0:chair(g,X-.241,Z+.653,pi+U(-.34,.34))
                line('black',[(X-.512,.923,Z-.21),(X-.55,.89,Z-.411),(X-.57,.114,Z-.517),(X,.036,Z-.693),(X+.74,.049,Z-.672)],.018)
        desk(g,0,-3.275,0,2.545)
        monitor(-.768,.881,-3.447)
        lamp(g,.676,.886,-3.327)
        g.prop('tape103',.041,.896,-3.112)
        g.use('tape103',.041,1.047,-3.092,0,2.32)
        for i in [-1,1]:
            cabinet(g,i*3.26,-4.472,0)
            fluorescent(g,i*2.29,1.292,pi/2,'outlet')
        sign('KHÔNG TẮT MÁY',0,2.049,-4.863,.241,'blood',face='serif')
        light(0,2.479,-3.015,'teal',2.616,5.716,'blink',True)
        light(-2.311,1.431,.064,'teal',1.237,3.65,'blink')
        light(2.503,1.431,3.057,'teal',1.334,3.65,'steady')
        g.fx('buzz',0,1.21,-3.46)
        litter(g,0,0,8,8,45)
def electrical(x,z):
    with g.local(x,0,z):
        for i in [-1,1]:
            for j in range(3):
                X=i*(1.813+j*.961)
                box('metal',X,1.263,-4.441,.89,2.529,.667,solid=True,scale=1.24)
                box('iron',X,1.781,-4.094,.621,.937,.031)
                for k in range(6):
                    box('black',X,.452+.067*k,-4.094,.569,.032,.034)
                    box('black',X,1.506+.107*k,-4.071,.501,.071,.023)
                    box('lit_red' if k%3 else 'mint',X-.193,1.506+.107*k,-4.051,.032,.032,.043)
                rod('iron',(X,2.54,-4.29),(X,3.59,-4.29),.061)
                box('rust',i*2.397,1.533,-1.625+j*1.257,.795,3.064,1.181,solid=True,scale=1.42)
                box('iron',i*1.977,1.463,-1.625+j*1.257,.051,2.555,1.031)
                for k in range(5):box('chrome',i*1.935,1.443+k*.161,-1.641+j*1.257,.036,.054,.831)
        box('iron',0,1.609,-4.638,2.044,1.487,.378,solid=True,scale=1.38)
        box('rubber',0,1.574,-4.422,1.809,1.167,.061)
        for i in range(4):
            X=(i-1.5)*.414
            box('enamel',X,1.535,-4.37,.31,.522,.097)
            box('black',X,1.535,-4.304,.13,.363,.055)
            g.prop('handle',X,1.535,-4.248)
            sign(['I','II','III','IV'][i],X,1.984,-4.378,.139,'ivory')
        g.prop('fusebox',1.813,2.153,-4.017,.024)
        tag(g,'ĐIỆN TỔNG   •   A11',0,2.731,-4.847,0,2.491,'redink')
        sign('NGUY HIỂM',0,.654,-4.86,.153,'blood')
        light(.05,2.421,-3.476,'red',3.014,5.03,'power',True)
        light(.2,2.969,2.442,'sick',1.983,5.49,'blink')
        fluorescent(g,0,2.46,0,'lampcold')
        g.use('panel',0,1.618,-4.139,0,2.531)
        g.fx('buzz',0,1.601,-4.143)
        for i in range(4):
            X=U(-.6,.6)
            line('black',[(X,.891,-4.626),(X,.282,-4.602),(X,.052,-4.421),(X+.32,.04,-3.36),(X+1.272,.049,-.906),(X+1.115,.041,1.77),(X-.104,.043,2.107),(X-1.916,.081,1.471)],.019)
        for j in range(4):cabinet(g,-2.611+j*1.092,4.457,pi,archive=True)
def studio(x,z):
    with g.local(x,0,z):
        box('frame',0,1.677,-4.733,6.58,2.417,.147)
        box('glass',0,1.677,-4.627,6.432,2.275,.144)
        for j in range(7):box('iron',(j-3)*1.064,1.677,-4.551,.032,2.283,.048)
        desk(g,0,-2.256,0,3.461)
        radio(g,-1.25,.88,-2.391,.114)
        lamp(g,1.268,.886,-2.365)
        box('rubber',0,1.072,-2.237,1.372,.405,.682)
        box('chrome',0,1.273,-2.237,1.319,.034,.61)
        for i in [-1,1]:
            X=.342*i
            rod('iron',(X,1.301,-2.245),(X,1.333,-2.245),.278,n=36)
            rod('rubber',(X,1.333,-2.245),(X,1.344,-2.245),.208,n=36)
            for j in range(3):
                a=tau*j/3.
                xx=X+.138*cos(a);zz=-2.245+.138*sin(a)
                rod('chrome',(xx,1.343,zz),(xx,1.351,zz),.062,n=14)
            rod('chrome',(X,1.345,-2.245),(X,1.38,-2.245),.026,n=12)
            box('lampwarm',X,1.14,-1.888,.275,.111,.029)
        for j in range(7):box('iron' if j!=2 else 'redink',(j-3)*.113,.992,-1.887,.091,.073,.051)
        for X in [-3.22,3.22]:
            for z2 in [-3.471,.311,3.587]:
                box('black',X,1.332,z2,1.046,2.663,.847,solid=True)
                for j in range(13):
                    Y=.244+j*.18
                    box('iron',X,Y,z2+.426,.945,.146,.037)
                    box('ink',X,Y,z2+.452,.481,.096,.021)
                    box(pick(['lit_red','mint','black']),X+.345,Y,z2+.454,.054,.045,.026)
        box('lit_red',0,2.335,-4.496,2.029,.54,.098)
        sign('ĐANG PHÁT',0,2.334,-4.428,.21,'ivory',lit=True)
        light(0,2.438,-3.815,'red',3.0,5.08,'pulse',True)
        light(0,2.889,1.468,'warm',1.47,5.66)
        g.use('deck',0,1.345,-1.871,0,2.29)
        g.fx('buzz',-3.01,1.441,-3.257)
        fluorescent(g,0,1.411,0,'lampwarm')
        chair(g,-.882,.12,-.54,True)
        litter(g,0,2,5.67,4.217,37)
def medical(x,z):
    with g.local(x,0,z):
        for i in [-1,1]:
            for j in [0,1]:
                if i==-1 and j==0:continue
                with g.local(i*2.488,0,-1.754+j*3.696):
                    box('iron',0,.454,0,1.192,.084,2.437)
                    box('blind',0,.59,0,1.122,.196,2.356,scale=1.19)
                    box('linen',0,.748,-.836,.854,.134,.417,.069)
                    for a in [-1,1]:
                        for b in [-1,1]:
                            rod('chrome',(a*.58,.047,b*1.16),(a*.58,1.019,b*1.16),.026,n=7)
                            rod('rubber',(a*.58,.059,b*1.16-.029),(a*.58,.059,b*1.16+.029),.059,n=10)
                        for h in [.81,1.02]:rod('chrome',(-.579,h,a*1.16),(.579,h,a*1.16),.026,n=7)
                    g.solid(0,.417,0,1.177,.834,2.416)
        g.prop('wheelchair',-2.794,.001,-2.4,-pi/2)
        desk(g,0,-3.624)
        lamp(g,.442,.882,-3.687)
        paper(g,0,.889,-3.463,-.06)
        g.use('evidence108',0,1.03,-3.392)
        for X in [-2.676,2.676]:
            cabinet(g,X,-4.395,0,.94)
        box('oldpaper',0,2.266,-4.833,.9,.89,.072)
        box('redink',0,2.266,-4.786,.718,.212,.039)
        box('redink',0,2.266,-4.786,.212,.721,.04)
        fluorescent(g,0,.152,pi/2,'lampcold')
        light(0,2.817,-.126,'sick',2.584,6.89,'blink',True)
        light(0,2.231,-3.316,'amber',1.2,3.74)
        litter(g,0,1,7.79,6.48,31)
        g.prop('fan',1.674,3.51,1.62)
def wing():
    hall()
    for side in (-1,1):
        x=side*7.12
        for i in range(4):
            z=15-i*10;num=101+i*2+(side==1)
            g.section='Room_'+str(num)
            box('tile' if num not in [104,105,107] else 'cement',x,-.073,z,9.798,.146,10.024,scale=3.242)
            wall(x,z+5,9.833)
            if i==3:wall(x,-20,9.833)
            window(side*12,z,side)
            if num==107:
                wall(2.24*side,z-1.704,6.621,pi/2)
            else:
                wall(2.24*side,z-4.099,1.824,pi/2)
                wall(2.24*side,z,3.198,pi/2)
                door(side,z-2.4,num,False)
            wall(2.24*side,z+4.099,1.824,pi/2)
            door(side,z+2.4,num,True)
            light(side*10.734,2.427,z,'moon',1.38,5.582)
            g.fx('window',12*side,1.941,z)
            if num in [101,106]:classroom(x,z,num)
            else:{102:office,103:lab,104:electrical,105:archive,107:studio,108:medical}[num](x,z)
    g.section='Courts'
    # A second arcade beyond the rainy classroom windows
    for i in [-1,1]:
        X=31.5*i
        box('ground',21*i,-.188,0,18.2,.164,56,scale=4.24)
        box('damp',X,5.412,0,3.521,11.432,62.53,scale=3.68)
        for j in range(3):
            Y=.22+j*3.531
            box('cement',X-2.351*i,Y,0,3.106,.342,62,scale=3)
            for k in range(14):
                Z=-26+4*k
                box('wall',X-3.49*i,Y+1.754,Z,.382,3.537,.416,scale=2.4)
                box('window' if random.random()<.15 else 'glass',X-1.805*i,Y+1.86,Z+1.633,.119,1.691,2.858)
                if (k+j)%4==0:box('lampcold',X-2.21*i,Y+3.312,Z+1.811,.196,.068,1.269)
        for k in range(6):g.prop('tree',i*U(17.036,23.118),U(.859,1.287),-22+k*8.42,U(-pi,pi))
    elevator()
    g.write('A11')
if __name__=='__main__':wing()
