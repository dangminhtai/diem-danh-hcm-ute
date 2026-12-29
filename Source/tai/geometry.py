"""Detail pass over Field in Godot coordinates, metres. Run via build.py in Blender.
Geometry and collision share the same transforms. +X east, -Z towards Dorm D.
"""
import sys, math, json, random
from pathlib import Path
from math import sin,cos,tau,pi
import numpy as np
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'Photorealistic/Tools'))
from mesh import Geo
REF=ROOT/'Rebuilt/TaiRef'
g=Geo()
b,r,o,loc=g.box,g.rod,g.orb,g.local
U=random.Random(401214).uniform
meta=g.meta
meta.update(evidence={},ramp=[],doors=[],bloody=[],replace=['A5_gallery','A4_gallery','Atrium_A4_A5','Dorm_D','B_Cross'])
H=4.25
TOP=H*3
PALETTE=dict(stucco='dfded1',tile='c7bda9',cement='acaba9',M_floor='c5bca7',wall='dad9cd',ceiling='c8cac4',
    enamel='afb7b6',metal='797978',ink='13191d',iron='413d38',lift='868887',file='144670',
    chalk='e2dfcf',door='7c9088',glass='223342',rainpane='485a5d',table='b17742',wood='9e673c',frame='815438',
    edge='502c17',plastic='ccc4af',amber='e09939',teal='7bafba',sheet='e6dfca',ivory='efece0',
    chrome='7a8793',window='e2bd84',lit_red='ff4032',lampwarm='ffbc66',lampcold='b6ebff',terminal='79bbaa',
    redink='982816',board='365343',damp='6a6c61',brick='aa5537',signal='cb3026',leaf1='384b27',leaf2='536338',
    leaf3='2b432a',fabric='1a252c',shroud='85898d',black='0b1214',ground='4a5939',paint='769d89',
    lacquer='b56632',bloodwet='831914',clot='390908',nylon='e9a12c',blue='0d539d',midnight='12262d',
    frost='cce3d7',neon='adb9ab',slate='65747a',safety='d43920',umber='753e1f',sludge='313123')
for k,t in PALETTE.items():
    g.palette[k]=[(int(t[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1.]
def group(name,ref,status='estimated'):
    g.section=name
    meta['evidence'][name]=[status,ref]
def span(m,left,right,y,z,h,d,block=False):
    if right>left:b(m,(left+right)/2,y,z,right-left,h,d,solid=block)
def tube(a,z,width=1.35,lit=False,y=3.64):
    b('iron',a,y+.047,z,width+.067,.076,.183)
    for side in [-1,1]:
        r('lampcold' if lit else 'enamel',(a-width/2,y,z+.047*side),(a+width/2,y,z+.047*side),.018,n=7)
def cloth(name,material,x,y,z):
    data=np.load(REF/(name+'.npz'))
    g.batch(material).insert(data['p']+[x,y,z],data['n'],data['uv'],data['ix'])
def stain(x,y,z,w,d,kind='pool',wall=0,angle=0):
    # World-scale transparent layers are generated once on load and reused.
    meta['bloody'].append([*g.w((x,y,z)),w,d,kind,wall,g.yaw+angle])
def seat(x,z,angle=0,metal=False):
    with loc(x,0,z,angle):
        for a in [-.192,.192]:
            for k in [-.178,.178]:
                r('enamel',(a*1.08,.025,k*1.08),(a,.438,k),.019,n=6)
                b('rubber',a*1.08,.019,k*1.08,.043,.035,.043)
            r('enamel',(a,.429,.183),(a,.885,.263),.016,n=6)
        m='iron' if metal else 'lacquer'
        b(m,0,.448,0,.446,.039,.431)
        for i in range(5): b(m,0,.590+.063*i,.216+i*.011,.429,.052,.035)
def rail(x,y,z,w,angle=0,blocked=True):
    with loc(x,y,z,angle):
        b('stucco',0,.092,0,w,.184,.146)
        b('enamel',0,1.124,0,w,.048,.051)
        for idx in range(round(w/.175)+1):
            u=w*(idx/round(w/.175)-.5)
            b('enamel',u,.637,0,.025,.956,.026)
            if idx%8==3:
                g.line('chrome',[(u,-.12,.09),(u,.365,.246),(u,.712,.183),(u,1.132,0)],.022,5)
        if blocked:g.solid(0,.67,0,w,1.34,.213)
def bench(x,z,a=0):
    with loc(x,0,z,a):
        b('cement',0,.452,0,1.89,.093,.445,solid=True)
        for k in [-1,1]:
            b('cement',k*.683,.206,0,.134,.413,.409)
            r('cement',(k*.682,.375,-.166),(k*.682,.914,-.27),.052,n=6)
        b('cement',0,.789,-.242,1.786,.225,.077)
def notice(x,y,z,w=.41,h=.52):
    b('frame',x,y,z,w+.06,h+.06,.035)
    b('sheet',x,y,z+.025,w,h,.018)
    b('file',x,y+h*.36,z+.035,w*.84,.032,.003)
    for j in range(7):
        b('slate',x,y+h*(.228-j*.079),z+.036,w*U(.54,.89),.007,.002)
def booth_table(x,z):
    with loc(x,0,z):
        for k in [-1,1]:
            for s in [-1,1]:r('iron',(.88*s,.038,.645*k),(.88*s,.749,-.191*k),.047,n=5)
            b('wood',0,.445,.61*k,2.44,.069,.328)
            b('iron',0,.386,.61*k,2.1,.06,.071)
        for i in [-2,-1,0,1,2]:b('table',0,.782,i*.167,2.51,.068,.162)
        g.solid(0,.412,0,2.52,.81,1.54)
def planter(x,z):
    rp=random.Random(int(round(x*100))+71)
    with loc(x,0,z):
        b('cement',0,.36,0,.623,.72,.623,solid=True)
        b('ground',0,.721,0,.584,.02,.584)
        for i in range(5):
            a=i*2.4
            q=(cos(a)*.23,U(1.22,1.91),sin(a)*.23)
            r('bark',(0,.65,0),q,.038,.016,n=7)
            for j in range(18):
                t=j*2.4
                u=U(.18,.42)*.78
                x1,yy,z1=q
                yy-=j*.025
                drop=U(-.14,.231)
                mid=(x1+u*.52*cos(t),yy+.075+drop*.35,z1+u*.52*sin(t))
                tip=(x1+u*cos(t),yy-.045+drop*.65,z1+u*sin(t))
                w1=.046+rp.uniform(-.008,.01)
                def pt(cx,cy,cz,side,k):
                    return (cx+side*w1*k*sin(t),cy,cz-side*w1*k*cos(t))
                mat='leaf'+str((i+j)%3+1)
                g.polygon(mat,[pt(x1,yy,z1,-1,.45),pt(mid[0],mid[1],mid[2],-1,1.),pt(mid[0],mid[1],mid[2],1,1.),pt(x1,yy,z1,1,.45)])
                g.polygon(mat,[pt(mid[0],mid[1],mid[2],-1,1.),tip,pt(mid[0],mid[1],mid[2],1,1.)])
def shoe(x,z):
    o('fabric',x,.074,z,.059,.071,.128,8,5)
    b('rubber',x,.021,z,.121,.035,.247)
    for i in range(3):b('enamel',x,.139,z-.04+i*.02,.068,.004,.007)

def dorm():
    group('D1_facade','KTX D • plan 239828236, photos 088. Floor count and room assignment estimated.')
    # Retain both external galleries and recess the whole room into the old slab.
    for x0,x1 in [(2.5,17.5),(23.5,65.5)]:
        span('stucco',x0,x1,9.025,-306.2,18.05,6.35,True)
    span('stucco',17.5,23.5,10.84,-306.2,14.43,6.35,True)
    for level in range(6):
        y=level*3.61
        b('cement' if level else 'M_floor',34,y-.071,-306.2,63,.238,10)
        if level==5:break
        for side in [-1,1]:
            z=-306.2+side*3.2
            if level>0:rail(34,y,-306.2+side*4.9,63,0,False)
            for i in range(15):
                x=4.6+4.2*i
                b('stucco',x-2.01,y+1.785,-306.2+side*4.83,.27,3.57,.32,solid=level==0)
                if level==0 and 16<x<24:continue
                b('door',x+.94,y+1.211,z,1.02,2.42,.105)
                b('glass',x-.891,y+1.81,z,1.42,1.39,.106)
                b('ink',x-.897,y+1.81,z,.046,1.41,.14)
                b('enamel',x+.93,y+2.586,z,.56,.216,.124)
                if side==1 and level==0:
                    g.sign('D1-'+str(101+i),x+.93,y+2.59,z+.068,.116,'ink')
    g.sign('KÝ TÚC XÁ D',34,3.57,-301.14,.493,'ivory',lit=True)
    for x in [7.5,26.6,43.4,55.1]:
        g.light(x,2.84,-300.93,'moon',2.3,9)
    group('D1_room','Tour 088 • four elevated single bunks, honey oak, central steps, twin desks and split AC. D1-104 assignment fictional.')
    with loc(20.5,.048,-306.2):
        for side in [-1,1]:
            b('wall',side*2.955,1.76,0,.141,3.51,6.41,solid=True)
            b('slate',side*2.872,.076,0,.022,.152,6.33)
        b('wall',0,1.73,-3.16,6.,3.5,.135,solid=True)
        b('door',.23,1.18,-3.079,1.014,2.36,.067)
        b('ink',.23,1.16,-3.035,.812,2.154,.049)
        b('glass',.23,2.81,-3.069,1.064,.51,.075)
        b('metal',.52,1.138,-2.975,.115,.053,.087)
        b('fabric',.25,.016,-2.735,.641,.029,.43)
        b('ceiling',0,3.384,0,5.98,.075,6.37)
        for i in range(11):
            b('enamel',0,3.34,i*.60-3,5.96,.022,.021)
            b('enamel',i*.599-3,3.34,0,.021,.022,6.33)
        for k in [-1,1]:
            r('enamel',(0,3.345,1.34*k),(0,3.31,1.34*k),.118,n=16)
        # Double-hung black frames and transoms over the door and window.
        span('wall',-3,.09,1.68,3.153,3.36,.128,True)
        span('wall',1.39,3,1.68,3.153,3.36,.128,True)
        span('wall',.09,1.39,2.927,3.153,.87,.128)
        for side in [-1,1]:
            b('ink',-1.174,1.752,3.153+side*.079,1.772,1.642,.054)
            for k in [-1,1]:
                b('glass',-1.174+k*.412,1.752,3.153+side*.111,.768,1.504,.03)
            for x in [-1.18,.74]:b('glass',x,2.898,3.153+side*.075,1.28,.426,.045)
        for x in [.09,1.39]:b('iron',x,1.23,3.146,.091,2.51,.185)
        b('file',.74,2.571,3.256,.735,.217,.034)
        g.sign('D1-104',.74,2.57,3.278,.127,'ivory')
        b('plastic',-.238,2.926,2.891,1.17,.397,.34)
        for i in range(4):b('iron',-.238,2.79+i*.025,2.715,1.035,.014,.02)
        for i in range(4):shoe(-.6-i*.17,2.854)
        b('ink',-2.38,.531,2.73,.79,1.05,.65,solid=True)
        b('metal',-2.38,.763,2.382,.775,.064,.08)
        for k in [-1,1]:
            x=k*2.266
            for i in [-1,1]:
                z=i*1.329
                b('table',x,.757,z,1.118,.052,2.02)
                b('wood',x,1.237,z+i*.95,1.065,.941,.059)
                b('wood',x,1.472,z,1.061,.055,2.)
                b('table',x,.693,z-i*.63,1.084,1.389,.624)
                for u in range(2):
                    b('enamel',x-k*.566,.96,z-i*.605+u*.112,.026,.231,.031)
                b('enamel',x,1.847,z,1.156,.122,2.081)
                b('fabric',x,1.97,z,1.09,.144,2.03)
                if k==-1:cloth('bed','shroud',x+20.5,2.091,-306.2+z)
                g.solid(x,1.02,z,1.175,2.04,2.066)
                for a in [-1,1]:
                    for c in [-1,1]:
                        b('enamel',x+a*.551,1.14,z+c, .06,2.28,.064)
                    b('enamel',x+a*.551,2.247,z,.046,.07,2.055)
                    b('enamel',x+a*.556,2.087,z,.035,.047,1.991)
                for j in range(10):
                    b(['slate','file','oldpaper','fabric','safety'][j%5],x+k*.389,1.344,z+i*(.48+j*.039),.245,.194+U(-.04,.03),.032)
                seat(k*1.449,z+i*.31,-k*pi/2,True)
                g.solid(k*1.43,.413,z+i*.31,.41,.81,.43)
            for j in range(7):b('table',k*(1.779+j*.149),.248+j*.258,0,.235,.046,.637)
            g.solid(x,.92,0,1.146,1.84,.647)
        # The prologue phone is deliberately left here when the hero walks out.
        b('rubber',-2.088,.79,-1.658,.684,.009,.95)
        b('metal',-2.211,.815,-1.87,.297,.025,.409)
        b('iron',-2.35,.939,-1.87,.022,.252,.41)
        b('black',-2.333,.939,-1.87,.019,.228,.393)
        for i in range(6):b('rubber',-2.257+i*.025,.83,-1.867,.022,.007,.376)
        r('enamel',(-2.49,.787,-1.422),(-2.49,1.061,-1.422),.038,n=12)
        r('blue',(-2.49,1.046,-1.422),(-2.49,1.089,-1.422),.023,n=10)
        # Battery alarm clock beside the laptop, showing 22:00 in the dark, and wall timetable.
        group('D1_desk_props','Script • battery alarm clock (22:00) and wall timetable (01/04 Machine Learning A5-401).','guessed')
        b('iron',-1.97,.838,-1.13,.076,.104,.148)
        b('black',-1.928,.84,-1.13,.008,.078,.126)
        for side in [-1,1]:
            r('chrome',(-1.97,.89,-1.13+side*.045),(-1.97,.918,-1.13+side*.052),.024,n=10)
            r('chrome',(-1.97,.782,-1.13+side*.046),(-1.97,.794,-1.13+side*.046),.011,n=8)
        g.sign('22:00',-1.921,.842,-1.13,.036,'signal',pi/2,0,'bold',True)
        g.use('alarm',-1.94,.88,-1.13,pi/2,2.35)
        b('ivory',-2.878,1.11,-1.52,.008,.40,.62)
        for side in [-1,1]:
            b('redink',-2.872,1.288,-1.52+side*.26,.006,.028,.072)
        g.sign('THỜI KHÓA BIỂU',-2.868,1.23,-1.52,.042,'signal',pi/2,0,'bold',False)
        g.sign('01/04  ·  MACHINE LEARNING',-2.868,1.145,-1.52,.037,'ink',pi/2,0,'bold',False)
        g.sign('PHÒNG A5-401  ·  KIỂM TRA GIỮA KỲ',-2.868,1.06,-1.52,.029,'ink',pi/2,0,'bold',False)
        g.sign('20:00 – 23:00  ·  VẮNG RỚT MÔN',-2.868,.982,-1.52,.027,'signal',pi/2,0,'bold',False)
        g.use('schedule',-2.74,1.11,-1.52,pi/2,2.45)
        g.section='D1_room'
        # D104Phone.glb on the desk is the same handset as in close-up.
        g.use('phone',-1.83,.86,-1.454,pi/2,2.28)
        g.light(-1.814,.926,-1.448,'moon',.97,2.23,'phone')
        g.light(.623,2.26,2.543,'moon',1.21,5.9)
        g.use('bag',-1.78,.88,-1.78,r=2.23)
        b('metal',1.851,1.869,3.012,.505,.023,.023)
        for k in [-1,1]:b('iron',1.851+k*.175,1.869,2.946,.024,.027,.25)
        g.use('coat',1.851,1.35,2.767,r=2.19)
        g.use('exit',.742,1.36,3.12,r=2.46)
    group('PickupCoat','Script • suspended poncho. Blender cloth simulation, not present in the tour.','guessed')
    cloth('coat','nylon',22.351,.048,-303.382)
    group('PickupTorch','Script • torch beside the phone.','guessed')
    r('rubber',(18.591,.89,-307.98),(18.885,.89,-307.98),.047,n=16)
    r('iron',(18.83,.89,-307.98),(18.921,.89,-307.98),.048,.079,n=16)
    r('lampwarm',(18.922,.89,-307.98),(18.925,.89,-307.98),.066,n=16)
    for j in range(7):
        r('chrome',(18.61+j*.023,.89,-307.98),(18.619+j*.023,.89,-307.98),.048,n=12)


def chemistry():
    group('B_connector','UTELens 02–10 • sign B 109→106, rail, stair, courtyard trees and benches. Passage placement estimated from the plan.')
    # Retain the two long wings. Replace the transverse block, leaving a walk-through.
    for x0,x1 in [(-6.55,10.46),(15.31,16.95)]:
        span('brick',x0,x1,1.8,-238,3.6,11.35,True)
    b('brick',5.2,7.21,-238,23.5,7.22,11.35,solid=True)
    b('tile',5.2,-.05,-238,23.5,.196,15.2)
    for i in [1,2,3]:
        b('stucco',5.2,3.61*i-.15,-238,23.5,.3,15.1)
    for side in [-1,1]:
        with loc(5.2,0,-238,0 if side==1 else pi):
            for j in range(3):
                y=3.61*j
                b('stucco',0,y+3.54,7.393,23.45,.48,.251)
                if j:
                    b('stucco',0,y+.458,7.395,23.45,.978,.162)
                    b('enamel',0,y+1.058,7.402,23.45,.061,.09)
                for k in range(6):
                    x=k*4.6-11.5
                    b('stucco',x,y+1.78,7.349,.34,3.53,.38,solid=j==0)
                    if k==5 or (j==0 and x*side+2.3*side>5) or (j<2 and abs(x+2.3)<2):continue
                    b('ink',x+2.3,y+1.818,5.704,3.82,1.833,.104)
                    for m in range(10):b('enamel',x+2.3,y+1.008+m*.174,5.771,3.788,.025,.026)
                    for m in range(5):b('enamel',x+.524+m*.885,y+1.819,5.778,.036,1.8,.05)
            g.sign('B',0,4.078,7.529,.776,'144888',lit=True)
            for x in [-10.41,-1.43,1.98,9.172]:tube(x,6.84,1.71,False,3.25)
            b('file',7,3.01,7.58,2.46,.462,.086)
            g.sign('B 106 – 109',7,3.014,7.63,.249,'ivory',lit=True)
    for z in [-243.4,-238.1,-232.6]:
        tube(12.855,z,1.799,z!=-238.1,3.21)
        g.light(12.861,2.988,z,'teal',1.977,7.12,'blink' if z==-238.1 else 'steady')
    for j in [-1,0,1]:
        x=5.2+j*1.421
        with loc(x,0,-243.723,pi):notice(0,1.7,0,.578,.88)
    # Façade nearest the path from KTX, under the drain, with high blue faculty sign.
    with loc(17.1,0,-259.68,-pi/2):
        b('brick',0,3.58,-1.869,7.94,7.14,.17)
        b('stucco',0,4.112,0,8.061,1.49,.155)
        b('stucco',0,.694,0,8.061,1.39,.163,solid=True)
        for k in [-1,1]:
            r('enamel',(k*3.794,0,-1.641),(k*3.794,7.14,-1.641),.072,n=8)
            notice(k*1.53,1.901,-1.765,.493,.753)
        b('chrome',0,4.129,.101,4.486,.877,.088)
        b('blue',0,4.129,.151,4.423,.818,.026)
        g.sign('TRƯỜNG ĐẠI HỌC CÔNG NGHỆ KỸ THUẬT TP. HỒ CHÍ MINH',0,4.373,.171,.094,'ivory',lit=True)
        g.sign('KHOA HÓA HỌC VÀ KHOA HỌC SỰ SỐNG',0,4.134,.171,.161,'ivory',lit=True)
        g.sign('FACULTY OF CHEMISTRY AND LIFE SCIENCES',0,3.897,.171,.095,'ivory',lit=True)
        b('file',4.216,2.647,-1.702,.49,.509,.057)
        g.sign('B\n106–109',4.216,2.65,-1.66,.102,'ivory')
        g.light(.136,4.72,1.482,'moon',3.36,8.1)
        # Two raised return beams and a flight with slender balusters.
        b('stucco',-3.66,3.431,4.91,2.226,.369,10.16)
        for k in [-1,1]:rail(-3.66+k*1.049,3.59,4.91,10,pi/2,False)
        for a in [-1,1]:
            b('stucco',-3.66+a*.944,1.641,5.37,.213,3.3,.234,solid=True)
            r('chrome',(-3.66+a*.973,4.688,9.91),(-3.66+a*.973,1.103,16.01),.038,n=7)
        for j in range(20):
            y=3.61*(1-(j+1)/20)
            b('cement',-3.66,y-.137,10.12+j*.302,2.14,.274,.325)
            for a in [-1,1]:b('enamel',-3.66+a*.979,y+.494,10.12+j*.302,.03,1.173,.03)
        g.solid(-3.66,1.65,13.03,2.15,3.3,6.185)
    for j in range(4):
        bench(9.73,-250.31-j*4.089,pi*.5)
        for a in range(2):
            b('leaf2',.4,.449+a*.264,-248-j*3.52,4.92-a*.493,.493,3.584)
    b('ground',3.83,-.032,-257.4,15.1,.108,20.37)
    b('M_pave',12.98,-.062,-260,2.7,.187,28.65)
    for z in [-272.7,-261.71,-251.3,-223.88,-210.1]:
        b('iron',15.069,1.66,z,.113,3.32,.113,solid=True)
        b('lampwarm',15.069,3.39,z,.268,.179,.268)
        g.light(15.06,3.227,z,'warm',3.37,9.83,'blink' if z==-251.3 else 'steady')
    group('Footway','Paths approximated within plan 218273808 • gameplay sight lines.','estimated')
    for x,z,w,d in [(13,-287.49,2.84,26.97),(12.99,-217.18,2.85,25.68),(30.06,-169.84,2.84,59.45),(30.11,-125.49,2.84,30.52),(23.67,-92.88,2.883,22.26),(26.24,-56.17,2.883,52.81)]:
        b('M_pave',x,-.042,z,w,.147,d)
        for k in [-1,1]:b('cement',x+k*(w/2+.088),-.019,z,.115,.101,d)
    for x,z in [(11.21,-292),(17.62,-200),(27.74,-187),(27.74,-156),(27.74,-130),(28.57,-111),(21.87,-90),(28.01,-69),(28.01,-47),(31.6,-26),(51.2,-26),(63.7,-19.76)]:
        b('iron',x,.578,z,.114,1.153,.123,solid=True)
        b('lampwarm',x,1.106,z,.131,.163,.142)
        b('iron',x,1.226,z,.178,.082,.188)
        g.light(x,1.206,z,'amber',3.42,8.54,'blink' if x==28.01 else 'steady')


def frame(x0,x1,y,z,open_glass=False,bars=False,door=False):
    w=x1-x0
    x=(x0+x1)*.5
    bottom=.044 if door else 1.047
    top=3.108
    cen=(bottom+top)/2
    if not open_glass:
        b('glass' if not door else 'door',x,y+cen,z,w-.061,top-bottom,.064)
    elif not door:b('rainpane',x,y+cen,z,w-.052,top-bottom,.039)
    for h in [bottom,top,2.575]:b('enamel',x,y+h,z,w,.064,.142)
    if door:
        for k in [-1,1]:
            b('glass',x+k*w*.247,y+1.944,z,.421*w,.959,.091)
            b('chrome',x+k*.106,y+1.128,z+.088,.03,.284,.044)
    n=max(2,round(w/.94))
    for i in range(n+1):
        b('enamel',x0+w*i/n,y+cen,z,.054,top-bottom,.139)
    if bars:
        for k in range(10):
            b('enamel',x,y+1.146+k*.141,z+.072,w,.019,.019)

def atrium():
    # West Datum = existing A1. East and throat follow the 6-view solution.
    s=json.loads((REF/'solution.json').read_text('utf8'))['points']
    x0=17.58
    x1=round(s['A5 NE'][0],1)
    n=round(-s['A5 SE'][1],1)
    south=round(-s['A4 NE'][1],1)
    back=round(-s['A5 NE'][1],1)
    front=round(-s['A4 SE'][1],1)
    assert abs(n+5.2)<.25 and abs(south-2.8)<.25 and abs(x1-62.4)<.35
    group('A5_roof_survey','L2ir0CDNb6o • frames 12, 88, 91, 96, 101, 114. A5 outer and inner roof perimeter, A1 seam adapted. Scale fixed by plan.','measured')
    h=round(s['A5 NE'][2],2)
    for name,a,c in [('A5',back,n),('A4',south,front)]:
        if name=='A4':group('A4_roof_survey','L2ir0CDNb6o • six marked views, A4 roof perimeter at court. Scale from site plan.','measured')
        b('cement',(x0+x1)*.5,h-.143,(a+c)*.5,x1-x0,.286,c-a)
    group('A45_atrium','Tour 015_f,b,l,r • PXlK5z4uuo8 42 s • passage and light well. Dome lies between wings only.')
    # The cover is INSIDE the court like 015_r. Nothing projects below the exterior escape window.
    centre=(n+south)/2
    b('M_floor',39.97,-.063,centre,44.83,.206,14.003)
    b('M_pave',39.986,.039,centre,44.803,.021,7.04)
    for k in [-1,1]:b('M_basalt',39.98,.044,centre+k*3.612,44.813,.028,.418)
    for x in [25.5,33.28,41.05,48.8]:
        for k in [-1,1]:booth_table(x,centre+2.016*k)
    for x in [22,29.53,37.55,45.26,53.47]:planter(x,centre)
    for x in [29.62,42.727,49.936]:
        bench(x,-7.53)
        bench(x,5.179,pi)
    for i in range(14):
        def vault(j):
            t=j/7-1
            return 18.78+1.448*(1-t*t),centre+(south-n)*.51*t
        a,z=vault(i)
        aa,zz=vault(i+1)
        g.polygon('glass',[(x0,a,z),(x1,a,z),(x1,aa,zz),(x0,aa,zz)])
        b('enamel',(x0+x1)/2,a,z,x1-x0,.086,.061)
        for x in np.linspace(x0+.11,x1-.3,10):
            r('enamel',(x,a,z),(x,aa,zz),.094,n=6)
    # Western glass return and the two sets of real cross-bridges.
    for j in range(4):
        y=H*j
        if j:
            for x,w in [(20.65,6.14),(53.04,3.09)]:
                b('M_floor',x,y-.144,centre,w,.287,8.186,solid=True)
                for k in [-1,1]:rail(x+k*(w/2-.027),y,centre,7.973,pi/2)
            for z in [n,south]:
                for a,c in [(23.72,51.51),(54.58,62.26)]:rail((a+c)/2,y,z,c-a)
        for z in [n,south]:
            b('stucco',39.97,y+H-.315,z,44.87,.653,.272)
            for x in [25.74,50.02]:
                if j==0:
                    b('blue',x,y+3.838,z+.14*(1 if z==n else -1),1.744,.633,.102)
                    g.sign('A5' if z==n else 'A4',x,y+3.827,z+.196*(1 if z==n else -1),.578,'ivory',0 if z==n else pi,lit=True)
            for x in [22.5,29.13,36.03,42.7,49.82,56.41,61.13]:
                b('enamel',x,y+H-.46,z+.026,.23,.084,.204)
        for z in (south+1.407,n-1.432):
            for x in [22.,32.66,43.74,54.76,59.03]:
                lit=j==0 and x in [22.,43.74,59.03] or j==3 and x==43.74 and z>0.
                tube(x,z,1.524,lit,y+H-.463)
                if lit:g.light(x,y+H-.59,z,'sick',3.42,9.014,'blink' if x==43.74 else 'steady')
            b('iron',39.964,y+H-.342,z+.876,44.726,.052,.128)
        if j in [0,3]:
            g.light(20.65,y+2.957,centre,'teal',2.84,8.53)
            g.light(52.83,y+3.4,centre,'moon',3.67,10.535)
        b('glass',17.642,y+H*.5,centre,.096,H,8.144,solid=True)
        for z in np.arange(n,south+.086,1.006):b('enamel',17.761,y+H*.5,z,.156,H,.048)
        # Shield the end of the walkways, not the street-level entrance.
        if j:
            for z in [n-1.548,south+1.437]:
                rail(x1-.123,y,z,3.061,pi/2)
    b('stucco',17.713,8.46,-6.66,.265,17,3.03,solid=True)
    b('stucco',17.713,8.46,4.27,.265,17,3.02,solid=True)
    g.sign('A5      A4',54.605,3.914,centre,.462,'ivory',pi/2,lit=True)
    # Tall landmark lettering on the east return.
    b('file',54.55,3.89,centre,.114,.64,4.57)
    for x in [52.91,61.66]:
        b('tile',x,.004,centre,1.12,.061,7.62)
    group('A4_gallery_new','Tour 015_b • A4 gallery, grilles and green paired doors. Pa_6CIIm5zE 32–50s • white outer bays.')
    b('wall',39.961,H*2,11.323,44.772,H*4,10.714,solid=True)
    for j in range(4):
        y=j*H
        b('M_floor',39.945,y-.141,4.446,44.781,.282,3.32,solid=True)
        for u in range(9):
            x=17.875+u*5.483
            b('stucco',x,y+H/2,5.778,.519,H,.518)
            if u==8:continue
            frame(x+.372,x+3.21,y,5.809,bars=True)
            frame(x+3.304,x+5.093,y,5.808,door=True)
            b('glass',x+2.715,y+2.099,front,4.824,1.862,.125)
            b('enamel',x+2.715,y+2.115,front+.101,4.866,.08,.084)
            for e in range(5):b('enamel',x+.404+e*1.141,y+2.102,front+.074,.046,1.828,.09)
            for h0 in [1.22,2.412,3.04]:
                b('stucco',x+2.741,y+h0,front+.34,5.446,.24,.758)
            b('stucco',x,y+H*.5,front+.462,.423,H,1.047)
        b('glass',x1,y+2.113,11.824,.084,1.641,8.447)
        for z in np.arange(7.79,16.04,.998):b('enamel',x1+.061,y+2.091,z,.065,1.66,.054)
    for i in range(6):
        t=i/3-1
        tt=(i+1)/3-1
        g.polygon('stucco',[(18,20.46-.854*t*t,10.431+6.906*t),(55,20.46-.854*t*t,10.431+6.906*t),(55,20.46-.854*tt*tt,10.431+6.906*tt),(18,20.46-.854*tt*tt,10.431+6.906*tt)])
        for x in [19.,31.,43.,54.7]:
            if i in [0,5]:b('iron',x,19.,10.4+t*6.506,.113,1.21,.114)
    b('stucco',39.95,17.68,11.262,44.79,1.38,10.78)


def stair():
    group('A5_stairwell','Four levels visible from 015 and 038. Stair location, widths and flights are inferred for play.','guessed')
    # U-turns, with a thin continuous ramp just above each tread's leading edge.
    for x in [53.721,60.253]:
        b('wall',x,8.52,-13.517,.201,H*4,10.78,solid=True)
    b('wall',61.394,8.51,-13.57,1.89,H*4,10.89,solid=True)
    for j in range(4):
        y=j*H
        b('M_floor',57,y-.126,-8.722,6.59,.25,1.209,solid=True)
        if j==0:
            b('cement',58.028,.692,-9.501,1.923,1.384,.157,solid=True)
        for x in [54.475,59.527]:
            b('stucco',x,y+1.991,-8.209,1.43,4,.187,solid=True)
        b('file',56.998,y+3.376,-8.331,3.91,.762,.168)
        g.sign('CẦU THANG     TẦNG '+str(j+1),56.998,y+3.371,-8.228,.263,'ivory',lit=True)
        g.sign('TẦNG  '+str(j+1),56.998,y+3.371,-8.421,.276,'ivory',pi,lit=True)
        g.light(56.97,y+3.411,-7.159,'teal' if j in [0,3] else 'amber',2.871,7.218)
        if j==3:continue
        mid=y+H/2
        b('M_floor',56.987,mid-.138,-16.209,6.471,.276,5.217,solid=True)
        rail(54.769,mid,-13.7,1.797)
        rail(59.204,mid,-13.7,1.823)
        b('file',57.02,mid+1.656,-18.735,2.409,.771,.026)
        g.sign('LỐI LÊN TẦNG '+str(j+2),57,mid+1.659,-18.705,.218,'ivory',lit=True)
        for sx in (-1,1):
            for sy in (-1,1):
                r('chrome',(57.02+sx*1.129,mid+1.656+sy*.316,-18.726),
                          (57.02+sx*1.129,mid+1.656+sy*.316,-18.711),.014,n=8)
        tube(57.02,-15.949,1.591,True,mid+3.773)
        g.light(57,mid+3.537,-15.764,'red' if j==1 else 'sick',2.735,6.471,'blink')
        for side in [-1,1]:
            x=56.998+side*1.048
            z0=-9.31 if side<0 else -13.61
            low=y if side<0 else mid
            w=1.995
            for k in range(12):
                h=low+H*.5*(k+1)/12
                z=z0+side*4.3*(k+.5)/12
                b('cement',x,h-.152,z,w,.304,4.302/12)
                b('M_basalt',x,h+.002,z-side*.146,w,.009,.051)
                for d in [-1,1]:
                    b('enamel',x+.978*d,h+.47,z,.038,1.016,.04)
            for d in [-1,1]:
                r('chrome',(x+.978*d,low+1,z0),(x+.978*d,low+H/2+1,z0+4.30*side),.038,n=8)
            a=-math.atan2(H*.5*side,4.3)
            meta['ramp'].append([x,low+H*.25-.007,-11.46,w,.19,math.hypot(H/2,4.3),0,a])
        for x in [55.002,56.999,59.002]:
            g.solid(x,y+H/2,-11.45,.087,H+1.099,4.32)
        # Protect the void beside the two flights at every storey.
        for x in [54.399,59.669]:
            g.solid(x,y+H*.5,-11.49,1.164,H,4.326)
            b('stucco',x,y+H*.5,-11.49,1.157,H,4.301)
        # Interior turns are open only at the endpoints.
        if j==2:rail(55.972,y+H,-9.326,1.951)
    g.use('broken',56.907,H*.5+.16,-15.067,r=2.458)
    group('BrokenPhone','Unidentified phone. Only a faint 02:15 survives.','guessed')
    with loc(56.907,H*.5,-15.067,-.442):
        b('rubber',0,.027,0,.125,.042,.248)
        b('black',0,.05,0,.119,.011,.238)
        g.sign('02:15',0,.057,.008,.033,'669987',angle=-pi/2,lit=True)
        for i in range(22):
            u=U(-.062,.062)
            r('slate',(-.029,.059,-.053),(u,.059,-.117 if i%2==0 else U(-.045,.12)),.00098,n=4)
        for i in range(11):b('glass',U(-.167,.179),.008,U(-.157,.165),.027,.013,.011,U(0,3.14))
    stain(56.87,H*.5+.006,-15.297,.816,.524,'trail')
    g.light(56.982,H*.5+.159,-15.075,'teal',.578,1.49,'broken')

def gallery():
    group('A5_hall','015_f,r • green folding doors with overhead pipes, landing plaques, cabinets and metal rails. Floor height estimated.')
    for j in range(4):
        y=j*H
        b('M_floor',39.967,y-.137,-6.678,44.794,.274,3.069,solid=True)
        b('M_floor',35.693,y-.159,-13.546,36.092,.317,10.887,solid=True)
        for x in [17.729,23.427,29.98,36.527,41.752,47.073,53.651]:
            b('stucco',x,y+H/2,-8.158,.438,H,.399,solid=True)
        for x0,x1 in [(17.83,23.33),(23.45,36.47),(36.54,41.72),(41.74,47.04),(47.11,53.68)]:
            if j==3 and x0>47:
                span('wall',47.11,48.936,y+H/2,-8.168,H,.234,True)
                span('wall',51.79,53.66,y+H/2,-8.168,H,.234,True)
                span('stucco',48.936,51.79,y+3.61,-8.168,1.277,.234)
                continue
            opened=j==3 and x0==23.45
            if x0==23.45:
                openings=[(24.41,26.38),(33.714,35.62)]
            else: openings=[(x0+.522,x0+2.016)]
            end=x0
            for a,c in openings+[(x1,x1)]:
                if a>end:
                    span('wall',end,a,y+.537,-8.171,1.074,.188)
                    frame(end,a,y,-8.169,opened,True)
                    g.solid((a+end)/2,y+1.573,-8.171,a-end,3.146,.194)
                if a==x1:break
                if not opened:
                    frame(a,c,y,-8.169,door=True)
                    g.solid((a+c)/2,y+1.581,-8.171,c-a,3.16,.191)
                else:
                    for k in [-1,1]:
                        xx=(a+.126) if k<0 else c-.126
                        b('door',xx,y+1.286,-8.583,.13,2.57,.974,solid=True)
                        b('glass',xx,y+1.956,-8.571,.15,.883,.793)
                        b('chrome',xx,y+1.231,-8.943,.192,.052,.032)
                    b('glass',(a+c)/2,y+2.917,-8.163,c-a,.429,.107)
                end=c
            span('stucco',x0,x1,y+3.682,-8.17,1.153,.201)
            num=[0,1,2,3,4][[17.83,23.45,36.54,41.74,47.11].index(x0)]
            name='KỸ THUẬT' if num==0 else 'A5-'+str((j+1)*100+num)
            x=sum(openings[0])*.5
            b('file',x,y+2.884,-8.036,1.317,.407,.093)
            g.sign(name,x,y+2.88,-7.984,.193,'ivory',lit=True)
            if opened:
                b('file',34.66,y+2.876,-8.034,1.33,.413,.093)
                g.sign('A5-401',34.66,y+2.879,-7.976,.202,'ivory',lit=True)
                g.light(34.717,y+2.979,-7.5,'amber',1.21,4.58,'blink')
        for x in [17.689,23.476,36.516,47.084]:
            b('wall',x,y+2.1,-13.567,.177,4.247,10.796,solid=True)
        # Outer façade, exactly flush below the fourth-floor breakable pane.
        b('stucco',39.967,y+.52,-18.91,44.79,1.04,.182,solid=True)
        b('stucco',39.967,y+3.682,-18.91,44.79,1.178,.182)
        for a,c in [(17.58,23.43),(23.43,29.98),(29.98,36.53),(36.53,41.743),(41.743,47.065),(47.065,53.682),(53.682,60.265),(60.265,62.351)]:
            x=(a+c)/2
            width=c-a
            b('stucco',a+.13,y+2.08,-18.911,.378,2.11,.206)
            if j==3 and 47<a<48:
                for v,w in [(47.317,49.213),(51.47,53.651)]:
                    frame(v,w,y,-18.91,True)
                    g.solid((v+w)/2,y+2.061,-18.91,w-v,2.108,.176)
                group('IntactPane','Window selected for the story, no landing or exterior canopy.','guessed')
                b('rainpane',50.341,y+2.072,-18.912,2.254,2.099,.029)
                group('A5_return','Pa_6CIIm5zE 16s, 32s • outer windows, north wall and east return.')
                g.use('window',50.343,y+1.682,-18.809,r=2.9)
                g.solid(50.34,y+2.031,-18.905,2.274,2.06,.152)
            else:
                frame(a+.282,c-.024,y,-18.91,j==3 and 23<a<36)
                g.solid(x,y+2.079,-18.913,width,2.1,.142)
        b('glass',62.365,y+2.013,-13.27,.074,1.729,8.924)
        for z in np.arange(-17.73,-8.71,.998):b('enamel',62.423,y+2.091,z,.097,1.762,.057)
        b('stucco',62.449,y+2.601,-13.264,.267,.232,9.422)
        for x in [21.86,38.36]:
            b('safety',x,y+1.272,-7.935,.555,.806,.231)
            b('glass',x,y+1.265,-7.803,.462,.624,.032)
            r('safety',(x,y+1.025,-7.763),(x,y+1.472,-7.763),.105,n=8)
            b('chrome',x,y+1.532,-7.729,.173,.068,.075)
        for z in [-7.726,-7.561,-7.384]:
            r('iron',(17.91,y+3.439,z),(62.043,y+3.439,z),.038,n=6)
    b('stucco',39.967,H*4+.641,-12.05,44.794,1.339,13.72)
    g.use('class',34.684,TOP+1.45,-8.416,r=2.794)
    for z in [-8.342,-18.682]:
        b('iron',50.359,TOP+3.149,z,2.81,.044,.094)
    g.light(50.3,TOP+2.314,-18.672,'moon',2.929,6.28,'blink')


def desk(x,z,a=pi/2,ask=False,fallen=False):
    with loc(x,0,z,a):
        for s in [-1,1]:
            for k in [-1,1]:
                b('enamel',.714*s,.364,.232*k,.043,.727,.045)
                b('rubber',.714*s,.022,.232*k,.051,.045,.053)
            b('enamel',.714*s,.188,0,.04,.034,.479)
        b('wood',0,.578,0,1.491,.037,.527)
        b('table',0,.77,0,1.622,.052,.589)
        b('frame',0,.757,.291,1.616,.024,.01)
        b('iron',0,.666,-.251,1.477,.149,.029)
        g.solid(0,.395,0,1.531,.79,.56)
        for k in [-1,1]:
            if ask and k==1:continue
            if fallen and k==-1:
                b('lacquer',-.312,.224,.931,.427,.437,.043)
                b('lacquer',-.312,.058,1.141,.436,.04,.48)
                for a1 in [-1,1]:
                    for a2 in [-1,1]:
                        r('enamel',(-.312+.18*a1,.226+.18*a2,.919),(-.312+.209*a1,.225+.201*a2,.529),.019,n=6)
                g.solid(-.312,.23,.988,.455,.45,.681)
            else:
                seat(k*.392,.521+U(-.074,.16),U(-.298,.273))
                g.solid(k*.392,.436,.545,.432,.844,.431)
        if ask:
            stain(.25,.8,-.052,.542,.365,'palm')
            # The broken handwritten strokes use the same overlay in the world and the notebook.
            g.use('pen',.141,.761,.292,r=2.111)
            group('PickupPen','Story • bloody ballpoint under the existing message.','guessed')
            r('blue',(.199,.61,.143),(.391,.61,.23),.011,n=10)
            r('bloodwet',(.311,.612,.194),(.411,.612,.24),.013,.005,n=10)
            b('chrome',.216,.625,.151,.057,.006,.004,-.388)
            group('A5401_seats','PXlK5z4uuo8 300 s • orange slotted seats, light desk frames. Seat positions invented.')
        elif U(0,1)<.19:
            b('sheet',-.29,.799,.013,.211,.004,.287,U(-.4,.4))
def class401():
    group('A5401_seats','PXlK5z4uuo8 300 s • rows sized for 41 students, lamps on stems, fixed AC and high windows. Interior inferred.')
    with loc(0,TOP,0):
        for j in range(7):
            x=26.972+j*1.322
            for k,z in enumerate([-10.674,-13.54,-16.573]):
                ask=j==3 and k==1
                desk(x,z,pi*.5+(0 if ask else U(-.131,.151)),ask,j+k in [4,7])
        # One place in 42 has no chair.
        b('wood',25.18,.401,-14.59,.829,.788,1.833,solid=True)
        b('table',25.18,.818,-14.59,1.019,.076,1.974)
        for x in [24.967,25.08,25.65]:
            b('frame',x,.66,-14.59,.027,.095,1.887)
        for j in range(39):
            b('sheet',25.195+U(-.023,.022),.857+.002*j,-15.164+U(-.014,.014),.343,.0028,.244,1.54+U(-.112,.112))
        with loc(25.366,0,-14.342,pi*.5):
            b('file',0,.872,0,.59,.026,.383)
            for k in [-1,1]:
                b('sheet',k*.146,.895,0,.279,.027,.362)
                for t in range(12): b('slate',k*.146,.909,-.107+t*.022,.238,.001,.0016)
            g.sign('ĐIỂM DANH     40/41',0,.915,-.14,.022,'ink',angle=-pi/2)
            g.use('register',0,.927,0,r=2.391)
        b('enamel',23.626,1.876,-13.418,.126,1.871,6.345)
        b('board',23.702,1.876,-13.418,.06,1.783,6.244)
        b('chrome',23.814,.945,-13.418,.28,.055,6.399)
        for i in range(5):r('chalk',(23.866,.982,-13.231-i*.156),(23.866,.982,-13.31-i*.156),.009,n=5)
        for text,y,z,size in [('Machine Learning',2.403,-13.497,.317),('KIỂM TRA GIỮA KỲ   •   23:00',1.933,-13.477,.138),('L(θ) = − Σ  yᵢ log pᵢ',1.43,-12.052,.158),('n = 41',1.434,-15.282,.16)]:
            g.sign(text,23.736,y,z,size,'chalk',pi/2,face='serif')
        for z in [-9.971,-16.99]:
            with loc(23.626,0,z,pi/2):notice(0,1.937,0,.512,.61)
        for x in [26.36,31.029,34.23]:
            b('plastic',x,3.637,-18.597,1.628,.411,.432)
            for j in range(4): b('iron',x,3.531+j*.031,-18.373,1.384,.013,.036)
            for z in [-11.998,-15.19]:g.prop('fan',x,4.074,z)
            for z in [-9.878,-13.634,-17.184]:
                if x==31.029 and z==-13.634:continue
                for k in [-1,1]:r('enamel',(x+k*.604,4.079,z),(x+k*.604,3.391,z),.011,n=5)
                tube(x,z,1.518,False,3.349)
                if x==26.36 and z==-13.634 or x==34.23 and z==-9.878:
                    g.light(x,3.237,z,'sick',4.672,8.1,'circuit',True)
        # A fluorescent housing dangling from its suspension and scattered shards.
        g.line('iron',[(30.42,4.11,-13.632),(30.47,3.104,-13.602),(30.536,2.814,-13.642)],.013)
        r('iron',(30.512,2.848,-13.642),(31.572,1.973,-13.781),.081,n=5)
        r('enamel',(30.519,2.752,-13.593),(31.164,2.223,-13.658),.033,n=7)
        g.line('iron',[(31.634,4.102,-13.633),(31.726,3.461,-13.6),(31.887,3.244,-13.51),(31.813,3.051,-13.497)],.012)
        g.light(24.992,2.088,-14.84,'teal',1.07,4.44)
        g.light(31.1,1.401,-13.539,'red',.519,2.756,'pulse')
        g.light(32.063,2.767,-18.275,'moon',1.564,6.983)
        for i in range(92):
            x=31.429+U(-1.74,2.6)
            z=-13.021+U(-2.61,2.31)
            g.polygon('chrome',[(x,.014,z),(x+U(.013,.115),.01,z-.054),(x-.013,.009,z+U(.026,.091))])
        # Physical analogue face in AfterHours.glb. The circuit powers the lamp above it.
        g.use('clock',23.762,3.327,-13.431,r=4.651)
        g.light(24.46,3.68,-13.431,'warm',.47,2.09,'circuit')
        stain(31.307,.012,-13.043,2.681,1.825)
        stain(32.799,.014,-11.87,1.793,2.621,'trail',angle=-.63)
        stain(34.855,.012,-9.64,.75,2.752,'prints',angle=-.201)
        stain(33.319,.019,-14.503,1.291,.833)
        stain(36.416,1.201,-12.792,2.691,2.478,'drip',1,-pi/2)
        stain(36.418,1.518,-13.542,.63,.943,'palm',1,-pi/2)
        for j in range(38):
            t=U(0,tau)
            rr=U(.395,2.32)
            size=U(.009,.051)
            o('clot',31.123+rr*cos(t),.007,-13.453+rr*sin(t),size,.008,size*.63,6,4)
    group('A5_electric','Story • emergency bus, lift, fire case, and hammer placement fictional.','guessed')
    with loc(21.101,TOP,-7.804):
        b('locker',0,1.564,0,1.231,1.722,.353,solid=True)
        b('ink',0,1.577,.189,1.034,1.491,.061)
        b('metal',-.743,1.599,.415,.11,1.687,.831,.201)
        b('sheet',-.681,1.575,.428,.012,.48,.34,.201)
        b('redink',-.674,1.77,.431,.014,.045,.30,.201)
        for j in range(4):
            a=-.36+j*.24
            b('enamel',a,1.562,.237,.183,.584,.061)
            b('safety',a,1.44,.313,.147,.121,.099)
            g.sign(['I','II','III','IV'][j],a,1.985,.246,.084,'ivory')
        g.sign('ĐIỆN TỔNG A5',0,2.244,.226,.093,'ivory')
        g.sign('XEM PHIẾU BẢO TRÌ TRÊN CÁNH TỦ',0,1.038,.225,.052,'amber',lit=True)
        g.use('switch',0,1.485,.345,r=2.481)
        g.light(0,2.287,.652,'amber',1.36,4.525,'blink')
    g.use('locked_402',37.85,TOP+1.32,-8.08,r=2.15)
    g.use('locked_tech',19.1,1.32,-8.08,r=2.15)
    # Overturned corridor chairs beside the wall (clear of the main run lane).
    with loc(31.8,TOP,-7.62,.34):
        b('lacquer',0,.22,.0,.43,.43,.04)
        b('lacquer',0,.05,.21,.43,.04,.46)
        for s1 in [-1,1]:
            for s2 in [-1,1]:r('enamel',(.18*s1,.22+.17*s2,-.02),(.19*s1,.22+.18*s2,-.41),.018,n=6)
    with loc(44.9,TOP,-7.64,-.42):
        b('lacquer',0,.22,.0,.43,.43,.04)
        b('lacquer',0,.05,.21,.43,.04,.46)
        for s1 in [-1,1]:
            for s2 in [-1,1]:r('enamel',(.18*s1,.22+.17*s2,-.02),(.19*s1,.22+.18*s2,-.41),.018,n=6)
    for x in [26.014,39.734,48.908]:
        g.light(x,TOP+3.647,-6.78,'sick',3.707,7.96,'circuit')
    stain(35.11,TOP+.015,-7.192,1.782,1.23,'trail')
    stain(38.136,TOP+.011,-6.614,1.041,3.943,'prints',angle=pi/2)
    with loc(40.292,TOP,-7.821):
        b('safety',0,1.47,0,.782,1.12,.225,solid=True)
        b('ink',0,1.452,.13,.659,.875,.053)
        g.sign('BÚA THOÁT HIỂM',0,1.956,.133,.073,'ivory',lit=True)
        g.use('hammer',0,1.471,.265,r=2.946)
        g.light(0,1.932,.59,'red',1.61,4.844,'blink')
        group('PickupHammer','Script • compact red emergency hammer.','guessed')
        r('safety',(-.121,1.151,.215),(.051,1.649,.218),.056,.041,n=9)
        for j in range(8):r('rubber',(-.121+.01*j,1.151+.029*j,.215),(-.116+.01*j,1.164+.029*j,.215),.057,n=8)
        r('safety',(-.135,1.732,.223),(.245,1.602,.224),.065,n=10)
        for k in [-1,1]:
            r('chrome',(.055+.184*k,1.666-.064*k,.223),(.055+.259*k,1.666-.088*k,.223),.045,.004,n=10)
    stain(44.477,TOP+.015,-6.451,1.742,2.7,'trail',angle=pi/2)
    stain(48.131,TOP+.015,-6.809,1.83,1.32)
    stain(50.119,TOP+.012,-11.369,1.073,5.772,'prints')
    stain(50.392,TOP+.016,-15.974,2.916,2.655,'trail')
    stain(49.647,TOP+1.561,-18.809,.586,.789,'palm',1)
    stain(47.196,TOP+1.333,-13.544,3.802,2.585,'drip',1,pi/2)


def lobby():
    group('Desk_guard','Guard station position invented for the chase. Lobby glazing follows 015_l.','guessed')
    with loc(23.319,0,-4.207):
        b('frame',0,.518,0,2.853,1.036,.778,solid=True)
        b('wood',0,1.069,0,2.917,.077,.861)
        b('file',0,.638,.401,2.067,.41,.04)
        g.sign('TRỰC BẢO VỆ',0,.637,.428,.202,'ivory',lit=True)
        b('ink',.541,1.394,.086,.627,.432,.096)
        b('terminal',.539,1.402,.144,.558,.348,.018)
        b('iron',.542,1.173,.078,.082,.152,.053)
        b('black',.45,1.128,.244,.42,.034,.142)
        b('sheet',-.29,1.122,0,.461,.021,.279,-.063)
        b('rubber',-.819,1.167,.029,.222,.175,.168)
        r('iron',(-.893,1.214,.081),(-.94,1.53,.082),.008,n=6)
        seat(-.53,-.802,2.718,True)
        g.use('guard',.114,1.187,.317,r=2.662)
        g.light(.437,1.777,.412,'teal',1.055,4.617,'blink')
        stain(-.427,1.116,.11,.597,.348,'palm')
        stain(-.869,.058,.827,1.493,.864)
    group('Lift_frame','A1 lift position and internal equipment for the time loop.','guessed')
    for floor in range(4):
        y=floor*H
        with loc(20.511,y,-1.19,pi/2):
            b('lift',0,.066,-1.285,2.861,.118,2.62,solid=True)
            b('lift',0,2.933,-1.281,2.862,.159,2.66)
            b('lift',0,1.478,-2.58,2.928,2.921,.137,solid=True)
            for k in [-1,1]:
                b('lift',k*1.386,1.44,-1.29,.148,2.919,2.613,solid=True)
                b('lift',k*1.294,1.47,0,.596,3.025,.147,solid=True)
                b('iron',k*1.006,1.356,.097,.065,2.661,.234)
                b('chrome',k*1.23,1.073,-1.326,.069,.059,2.206)
                b('lampcold',k*.611,2.832,-1.351,.153,.024,1.97)
            b('lift',0,3.494,-.1,3.542,1.44,.431)
            b('ink',0,2.977,.134,.564,.377,.043)
            g.sign('0'+str(floor+1),0,2.963,.164,.213,'signal',lit=True)
            b('ink',1.227,1.434,.143,.176,.489,.041)
            b('lit_red',1.227,1.378,.171,.094,.092,.026)
            g.light(0,2.696,-1.32,'sick',1.567,4.124,'blink')
            g.light(0,2.66,.764,'red',.784,3.566,'pulse')
            if floor in [0,3]:g.use('lift' if floor==0 else 'repeat',.331,1.376,.238,r=2.629)
            else:g.solid(0,1.371,.038,2.039,2.742,.081)
    g.use('stop',23.547,TOP+1.04,-6.184,r=2.476)
    with loc(23.31,TOP,-5.673,pi):
        bench(0,0)
    g.use('blocked',61.743,1.311,-1.314,r=3.993)
    g.light(61.254,2.282,-1.156,'red',3.052,6.461,'sealed')
    group('Shutter','Fictional roller doors. Ground level only after Tài enters A5-401.','guessed')
    for i in range(25):
        b('metal',61.766,.098+i*.151,-1.136,.119,.138,13.828)
    for z in [-7.976,-4.932,-.894,2.678,5.693]:
        b('iron',61.699,1.932,z,.168,3.893,.168)
    for z in [-4.04,-1.217,1.876]:
        b('safety',61.613,.717,z,.045,.308,2.611)

def build():
    dorm()
    chemistry()
    atrium()
    gallery()
    stair()
    class401()
    lobby()
    g.write('NightCampus')
    return g
if __name__=='__main__':build()
