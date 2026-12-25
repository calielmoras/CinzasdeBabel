# Vozes calculadas, porque as bibliotecas CC0 da trilha não têm coro: cada voz é uma glote desafinada e com vibrato próprio, e as vogais são os formantes.
#   coroA coro aberto ("ah")   coroO coro fechado ("oh")   sussurro cochichos sem palavra   tmp tímpano afinado, tirado das amostras de timp
# Uso, depois de preparar.py: python3 coro.py   (grava em amostras/npz/)
import numpy as np
from multiprocessing import Pool
from scipy.signal import butter,sosfilt,lfilter
from motor import SR,S,load
#            frequência, largura e ganho (dB) de cada formante: voz grave e voz aguda
VOG={'A':(((650,80,0),(1080,90,-6),(2650,120,-9),(2900,130,-10),(3250,140,-22)),((800,80,0),(1150,90,-6),(2900,120,-22),(3900,130,-24))),
     'O':(((400,60,0),(800,80,-10),(2600,100,-16),(2800,120,-18)),((420,60,0),(800,80,-12),(2830,100,-26)))}
def forma(x,F):                                                 # filtros ressonantes em paralelo
    y=0
    for f,b,g in F: r=np.exp(-np.pi*b/SR); y=y+10**(g/20)*lfilter([1-r],[1,-2*r*np.cos(2*np.pi*f/SR),r*r],x)*np.sin(2*np.pi*f/SR)
    return y
def voz(a):
    m,v,seed=a; R=np.random.default_rng(seed); T=6.; n=int(T*SR); t=np.arange(n)/SR; hz=440*2**((m-69)/12); alta=np.clip((m-55)/10,0,1); y=np.zeros(n)
    for k in range(9):
        cru=np.interp(t,np.arange(0,T+1,.5),R.normal(0,5,int(T*2)+2)); vib=(9+5*R.random())*np.sin(2*np.pi*(4.7+R.random())*t+R.random()*6)*np.clip((t-.25)/.8,0,1)
        ph=np.cumsum(hz*2**((R.normal(0,7)+cru+vib-35*np.exp(-t*14))/1200))/SR+R.random(); at=R.uniform(0,.07); g=2*(ph%1)-1; dt=hz/SR; p=ph%1      # serra com o salto suavizado, sem chiado
        g-=np.where(p<dt,2*p/dt-(p/dt)**2-1,0)+np.where(p>1-dt,((p-1)/dt)**2+2*(p-1)/dt+1,0); g=sosfilt(butter(1,max(900,hz*3),fs=SR,output='sos'),g); g+=R.normal(0,.035,n)
        esc=1+R.normal(0,.035); f=lambda F:[(q*esc,b,d) for q,b,d in F]; y+=((1-alta)*forma(g,f(VOG[v][0]))+(alta*forma(g,f(VOG[v][1])) if alta else 0))*np.clip((t-at)/.16,0,1)**1.5
    y=sosfilt(butter(1,max(50,hz*.7),'high',fs=SR,output='sos'),y); return y/np.sqrt((y[int(.3*SR):int(1.5*SR)]**2).mean())*.12
def sussurro(seed):                                             # sílabas de ar, com a boca mudando de lugar
    R=np.random.default_rng(seed); n=int(7*SR); y=np.zeros(n)
    for k in range(3):
        t=R.uniform(0,.3)
        while t<6.4:
            d=R.uniform(.07,.24); m=int(d*SR); e=np.sin(np.pi*np.linspace(0,1,m))**R.uniform(.6,2); r=R.normal(0,1,m)
            if R.random()<.35: r=sosfilt(butter(2,[4200,8500],'band',fs=SR,output='sos'),r)*.8                                      # s, x
            else: r=forma(r,((R.uniform(350,900),120,0),(R.uniform(1000,2300),160,-3),(R.uniform(2500,3400),220,-8)))*5
            i=int(t*SR); y[i:i+m]+=(r*e)[:n-i]*R.uniform(.4,1); t+=d+(R.uniform(.3,.9) if R.random()<.16 else R.uniform(.0,.06))
    y*=np.minimum(1,np.minimum(np.arange(n)/SR/1.5,(n-np.arange(n))/SR/1.5)); return y/np.abs(y).max()
def grava(n,notas,real,xs): np.savez(S+'npz/'+n,nota=np.array(notas),real=np.array(list(real),float),**{f'x{i}':(np.clip(x/4,-1,1)*32767).astype(np.int16) for i,x in enumerate(xs)})
if __name__=='__main__':
    with Pool(4) as p:
        for v,a,b in (('A',36,85),('O',36,80)): N=list(range(a,b,3)); grava('coro'+v,N,N,p.map(voz,[(m,v,m*7+ord(v)) for m in N]))
        grava('sussurro',range(4),range(4),p.map(sussurro,range(4)))
    x=load('timp')[2]; q={5:41.61,13:46.6,21:49.35,27:52.0,37:54.7}; grava('tmp',[round(v) for v in q.values()],q.values(),[x[i]/np.sqrt((x[i][:int(.8*SR)]**2).mean())*.12 for i in q])
