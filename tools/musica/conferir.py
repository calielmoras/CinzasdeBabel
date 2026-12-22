# Confere a trilha: choques de semitom sustentados na partitura, emenda do laço, buracos e equilíbrio espectral.
import sys,numpy as np,soundfile as sf,compor,motor
from multiprocessing import Pool
def f(fn):
    n=fn.__name__; old=motor.Song.__init__; logs=[]
    def init(s,*a,**k): old(s,*a,**k); s.log=logs; s.put=lambda *a:None; s.perc=lambda *a,**k:None
    motor.Song.__init__=init; s=fn(); motor.Song.__init__=old
    cl=[]; L=[q for q in logs if q[1]>=.9]
    for i,a in enumerate(L):
        for b in L[i+1:]:
            ov=min(a[0]+a[1],b[0]+b[1])-max(a[0],b[0]); d=abs(a[2]-b[2])
            if ov>=.9 and d%12 in(1,11) and d<14: cl.append((round(max(a[0],b[0])/s.B,1),a[3],a[2],b[3],b[2],round(ov,1)))
    y,sr=sf.read(f'{motor.OUT}/music_{n}.ogg'); m=y.mean(1); seam=''
    if s.loop:
        j=np.abs(np.diff(np.concatenate([m[-200:],m[:200]]))); seam='emenda %.4f (normal %.4f)'%(j[199],np.percentile(np.abs(np.diff(m)),99.5)); assert abs(len(y)-round(s.L*sr))<2,(n,len(y),s.L*sr)
    e=np.array([np.sqrt((m[i:i+sr//2]**2).mean()) for i in range(0,len(m)-sr//2,sr//2)]); sp=np.abs(np.fft.rfft(m))**2; fr=np.fft.rfftfreq(len(m),1/sr); t=sp.sum()
    bal=[round(100*sp[(fr>=a)&(fr<b)].sum()/t) for a,b in((20,120),(120,400),(400,1500),(1500,5000),(5000,20000))]
    return n,len(cl),seam,'mais baixo %.3f'%e.min(),bal,cl[:int(sys.argv[1]) if len(sys.argv)>1 else 4]
if __name__=='__main__':
    with Pool(4) as p:
        for r in p.imap(f,compor.ALL): print(*r)
