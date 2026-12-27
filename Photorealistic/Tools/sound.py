"""Assemble the Sound recordings and generate additional non-musical foley effects for gameplay."""
from pathlib import Path
import numpy as np, soundfile as sf, subprocess
from scipy import signal as sg
from scipy.ndimage import gaussian_filter1d
root=Path(__file__).resolve().parents[1]
dst=root/'Game'/'Audio'
rng=np.random.default_rng(104)
s=48000
def clip(name):
    x,sr=sf.read(next((root/'Art').glob('music-'+name+'s-*.wav')))
    assert sr==s
    return x
def t(d):return np.arange(int(s*d))/s
def save(name,x,peak=.78,level=None):
    x=x.copy()
    x-=x.mean(0)
    if level:
        x=np.tanh(x*level/max(1e-8,x.std()))
    x*=peak/max(abs(x).max(),.00001)
    if not name.startswith('loop_'):
        fade=min(len(x)//4,230)
        f=np.linspace(0,1,fade)
        if x.ndim==2:f=f[:,None]
        x[:fade]*=f;x[-fade:]*=f[::-1]
    ch=1 if x.ndim==1 else x.shape[1]
    subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(s),'-ac',str(ch),'-i','pipe:0','-c:a','libvorbis','-q:a','5',str(dst/(name+'.ogg'))],input=x.astype('<f4').tobytes(),check=True)
def loop(x,d=.55):
    n=int(d*s);w=np.linspace(0.,np.pi*.5,n)
    if x.ndim==2:w=w[:,None]
    return np.concatenate([x[-n:]*np.cos(w)+x[:n]*np.sin(w),x[n:-n]])
def filt(x,a,b):
    return sg.sosfilt(sg.butter(3,[a,b],'bandpass',fs=s,output='sos'),x,axis=0)
def noise(q,a,b):
    x=filt(rng.standard_normal(len(q)),a,b)
    return x/max(x.std(),1e-9)
def burst(q,a=0,b=.07):
    return (q>a)*np.exp(-np.maximum(q-a,0)/b)
def echo(x,d=.8):
    q=t(d)
    ir=noise(q,160,4600)*np.exp(-6.2*q/d)
    ir[:825]=0;ir=ir/(np.linalg.norm(ir)+.000001)
    return sg.fftconvolve(x,ir)
def space(x,d=.9):
    y=echo(x,d)*.54
    y[:len(x)]+=x
    return y
def foley():
    q=t(.47)
    a=(noise(q,1800,8000)*.16+noise(q,380,730)*.45)*burst(q,.008,.019)
    b=noise(q,120,360)*burst(q,.059,.019)
    save('click',a+.52*b,.61)
    save('key',np.sin(2*np.pi*1021*q)*burst(q,.02,.064)+a,.38)
    save('wrong',.8*np.tanh(2.1*np.sin(2*np.pi*93*q))*(burst(q,.021,.08)+burst(q,.235,.11))+a,.42)
    save('page',noise(q,900,4500)*(.1+noise(q,9,62)**2)*np.sin(7*q)**2,.63)
    q=t(1.13)
    hit=noise(q,48,106)*burst(q,.012,.084)+noise(q,74,175)*burst(q,.162,.056)*.55
    save('beat',hit,.76)
    click=noise(q,1230,3620)*burst(q,.036,.009)
    boom=noise(q,62,159)*burst(q,.039,.136)
    save('knock',space(click*.28+boom*.77+noise(q,283,579)*burst(q,.032,.043)),.81)
    save('flash',(.58*noise(q,980,4217)+np.sin(2*np.pi*(4380*q-1310*q*q))*.214)*burst(q,.014,.108)+boom*.24,.62)
    q=t(3.1)
    x=(np.sin(6.283185*50*q)+.3*np.sin(6.283185*100*q)+.25*np.sin(6.283185*201*q))*(.36+noise(q,1,9)*.072)
    x+=noise(q,98,450)*.069+noise(q,810,3211)*.03
    save('loop_buzz',loop(x),.45)
    q=t(2.85)
    buzz=noise(q,1050,3960)*(.25+noise(q,2,18)**2)*.21+noise(q,211,876)*.18
    save('static',space(buzz*(burst(q,.014,.25)+burst(q,.611,.081)+.24*burst(q,1.09,.921)),.49),.64,.08)
    q=t(5.42)
    air=noise(q,26,142)*(.59+.26*noise(q,1,6))+.19*noise(q,146,529)*(.19+noise(q,2,12)**2)
    rumble=air*(1-np.exp(-72*q))*np.exp(-q*.926)
    save('thunder',space(rumble,1.44),.84,.126)
    q=t(2.22)
    ex=np.exp(-((q-.472)/.28)**2)
    breath=(noise(q,288,640)+noise(q,1050,2357)*.26)*ex
    breath+=(noise(q,418,938)+noise(q,2140,3704)*.15)*np.exp(-((q-1.331)/.33)**2)*.68
    save('breath',breath,.53)
    q=t(4.1)
    tone=np.sin(2*np.pi*(673*q-2.817*q*q))*.69+np.sin(2*np.pi*(881*q+3.3*q*q))*.27+np.sin(2*np.pi*1681*q)*.23+noise(q,1246,5832)*.147
    pulse=np.sin(np.pi*q/3.4).clip(0)**.34
    save('bell',space(tone*pulse*(.71+np.cos(q*227)*.19),1.812),.47)
    q=t(4.)
    tap=noise(q,72,266)
    tap*=burst(q,.014,.047)+burst(q,.27,.067)+burst(q,.547,.128)
    save('three',space(tap,1.38),.89)
    q=t(6.9)
    roar=noise(q,31,113)*.618+noise(q,114,267)*.14+noise(q,430,1361)*.038
    rattle=.82+.16*np.sin(q*35.211)+.11*noise(q,2,8)
    save('loop_danger',loop(roar*rattle),.61)
if __name__=='__main__':
    save('loop_rain',loop(clip('24'),1.1),.71,.128)
    save('loop_drone',loop(clip('32'),2.5),.67)
    scream=clip('5.5').mean(1)[int(s*.18):]
    save('scream',scream,.71)
    save('whisper',space(filt(scream[::-1],156,1480)*.74,1.73),.65)
    x=clip('5').mean(1)[int(1.325*s):]
    save('slam',x,.78)
    save('breaker',space(x[:int(s*.138)],1.27),.7)
    shoes=clip('7').mean(1)
    for i,start in enumerate([.087,1.033,2.035,3.016,5.033,6.027]):
        x=shoes[int(start*s):int((start+.62)*s)]
        save('step%d'%i,x,.67,.074)
        q=np.arange(len(x))/s
        save('wet%d'%i,x/np.std(x)+noise(q,600,6100)*burst(q,.049,.076)*1.33,.72,.089)
    foley()
    for f in sorted(dst.glob('*.ogg')):
        v,sr=sf.read(f);assert np.isfinite(v).all() and .0002<v.std() and abs(v).max()<1.
        print(f.name, round(len(v)/sr,2), 's',round(20*np.log10(v.std()),2),'dBFS',round(abs(v).max(),3))
