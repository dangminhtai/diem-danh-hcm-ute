"""In-world tape cuts and mechanical Foley made from the game's own recordings."""
import numpy as np
from sound import dst, t, noise, filt, save, s, sf, space, burst, rng

def source(key):
    v,rate=sf.read(dst/(key+'.ogg'))
    assert rate==s
    return v if v.ndim==1 else v.mean(axis=1)
def layer(buf,x,start,gain,speed=1):
    k=int(start*s)
    if speed!=1:
        x=np.interp(np.arange(0,len(x),speed),np.arange(len(x)),x)
    n=min(len(buf)-k,len(x))
    buf[k:k+n]+=x[:n]*gain
def mechanism():
    q=t(.224)
    pop=np.sin(2*np.pi*(1022*q+5882*q*q))*burst(q,.006,.017)
    pop+=.38*noise(q,1154,3831)*burst(q,.004,.013)
    save('drip',space(pop,.43),.56)
    q=t(3.76)
    motor=noise(q,37,112)*.17+noise(q,326,461)*.011+noise(q,711,992)*.005
    k=np.minimum(q*1.7,1.)*np.minimum((3.64-q)*2.3,1.).clip(0)
    p=2*np.pi*np.cumsum(57*k)/s
    motor+=np.sin(p)*.079+np.sin(p*2.054)*.033+np.sin(p*6.19)*.006
    v=motor*k**.78
    for i in range(10):layer(v,source('step2'),.13+i*.389,.15+rng.uniform(-.05,.07),.44)
    layer(v,source('click'),.21,.98,.61)
    layer(v,source('knock'),3.037,.87,.64)
    save('lift_motor',space(v,.49),.73,.18)
    q=t(1.46)
    slide=noise(q,116,307)*.034+noise(q,1300,2900)*.023
    slide+=noise(q,42,157)*.077*(.78+.29*np.sin(91*q))
    slide*=np.sin(2.43*q).clip(0)**.8
    for i in [.022,1.081]:layer(slide,source('breaker'),i,1.41,.76)
    save('sliding_door',space(slide,.61),.74,.112)
    q=t(2.613)
    rattle=noise(q,77,238)*.081+noise(q,300,620)*.012
    wheel=np.sin(np.pi*q/2.46).clip(0)**.89
    f=.46+.54*np.cos(18.45*q+q*q*1.8)
    roll=rattle*(.58+.46*f)*wheel
    roll+=noise(q,2341,4265)*.011*(f**6)*wheel
    roll+=.009*np.sin(2*np.pi*(1103.*q+9*np.sin(q*5.)))*wheel*(f**5)
    for k in [.19,.678,1.434,1.973]:layer(roll,source("click"),k,.542,.76)
    save('caster',space(roll,.59),.66,.12)

def tape(no):
    q=t(6.123)
    # Pinch roller hiss, head-switch crackle and dropouts tie each cut together.
    v=noise(q,651,6811)*.009+noise(q,47,394)*.012
    layer(v,source("static"),.041,.42,.7)
    layer(v,source("click"),.019,1.6,.89)
    if no==102:
        for a in [.61,.655,.707,.794,.888,.927,1.007,1.139]:
            v+=noise(q,2880,8004)*burst(q,a,.028)*.109
            f=rng.uniform(2100,4600)
            v+=np.sin(2*np.pi*q*f)*burst(q,a,.112)*rng.uniform(.026,.095)
        layer(v,source('whisper'),1.16,.84,1.34)
        layer(v,source('three'),3.411,.86,.636)
        layer(v,source('breath'),3.92,.68,1.18)
    elif no==103:
        for i,a in enumerate([.57,.68,.76,1.014,1.334,1.55,1.649,1.72,1.881,2.24,2.49,2.68,3.61,4.4]):
            layer(v,source('click'),a,.89 if i<12 else 1.65,rng.uniform(.963,1.47))
            v+=noise(q,370,1500)*burst(q,a+.013,.019)*.09
        layer(v,source('knock'),3.64,.92,.73)
        layer(v,source('whisper'),1.25,.694,1.71)
        layer(v,source('scream'),4.03,.28,.61)
    else:
        layer(v,source('bell'),.598,.376,1.52)
        for a in [1.533,1.662,1.78,1.954,2.11]:
            layer(v,source('scream'),a,.21,rng.uniform(.56,1.29))
        layer(v,source('breath'),3.68,1.04,1.15)
        layer(v,source('step5'),3.46,.59,.91)
        v*=1.-.89*np.exp(-((q-3.41)/.34)**2)
    v=filt(v,183,4632)
    v*=.87+.072*np.sin(124*q)+.04*noise(q,14,29)
    v*=1.-.85*burst(q,2.98,.13)
    v*=np.clip((5.65-q)*5.,0.,1.)
    layer(v,source("breaker"),5.622,1.29,1.104)
    save('tape'+str(no),v,.68,.118)

if __name__=='__main__':
    mechanism()
    for number in [102,103,106]:tape(number)
    for key in ['lift_motor','sliding_door','caster','tape102','tape103','tape106','drip']:
        v=source(key)
        assert np.isfinite(v).all() and .002<v.std() and np.max(abs(v))<1.
        print(key,round(len(v)/s,3),'s',round(20*np.log10(v.std()),2),'dBFS',round(abs(v).max(),3))
