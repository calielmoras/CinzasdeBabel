# Prepara as amostras CC0: mono, 44,1 kHz, sem silêncio, afinação medida, volume igualado. Saída: um .npz por instrumento.
import os,re,sys,glob,numpy as np,soundfile as sf
from multiprocessing import Pool
from scipy.signal import resample_poly,butter,sosfiltfilt
from math import gcd
S=os.environ.get('AMOSTRAS',os.path.join(os.path.dirname(os.path.abspath(__file__)),'amostras'))+'/'
SR=44100; PC={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
PERC={'darb','frame','bd','tamb','shk','anv','gong','timp','cym','log','fcym','nep','ocean','clap','tom','giant','didg','snare','troll','gongs','clash','siren'}
def yin(x,lo=24,hi=2300):
    x=x-x.mean(); n=len(x); tm=min(n//2,int(SR/lo)); w=n-tm
    f=np.fft.rfft(x,2*n); 
    ac=np.fft.irfft(np.conj(np.fft.rfft(x[:w],2*n))*f)[:tm]; e=np.concatenate([[0],np.cumsum(x*x)]); en=e[w:w+tm]-e[:tm]
    d=en[0]+en-2*ac; d[0]=0; c=d*np.arange(tm)/np.maximum(np.cumsum(d),1e-12); c[0]=1
    a=int(SR/hi); k=np.where(c[a:]<.12)[0]
    i=(a+k[0]) if len(k) else a+int(np.argmin(c[a:]))
    while i+1<tm-1 and c[i+1]<c[i]: i+=1
    if 0<i<tm-1:
        p,q,r=c[i-1],c[i],c[i+1]; den=p-2*q+r; i=i+(.5*(p-r)/den if den else 0)
    return SR/i
def one(f):
    x,sr=sf.read(f,always_2d=True); x=x.mean(1)
    if sr!=SR: g=gcd(sr,SR); x=resample_poly(x,SR//g,sr//g)
    pk=np.abs(x).max()+1e-9; ix=np.where(np.abs(x)>pk*.012)[0]; x=x[max(0,ix[0]-60):min(len(x),ix[-1]+int(.05*SR))]
    x[-400:]*=np.linspace(1,0,400); x[:40]*=np.linspace(0,1,40); return x/pk
def inst(n):
    L=sorted(glob.glob(S+'wav/'+n+'/*.wav')); out={}; meta=[]; bad=[]
    if n not in PERC:                                       # uma camada de força por nota
        by={}
        for f in L:
            b=os.path.basename(f)[:-4]; m=re.findall(r'(?:^|_)([A-Ga-g])(#?)(-?\d)(?=_|$)',b)
            if not m: bad.append(b); continue
            by.setdefault((m[0][0].upper()+m[0][1],int(m[0][2])),[]).append(f)
        for (p,o),fs in by.items():
            f=fs[len(fs)//2] if n in('horn','tbn','cello','viola','violin','cb','tpt','tuba','cbtr','vlatr') else fs[0]
            x=one(f); seg=x[int(.12*len(x)):][:int(.35*SR)] if len(x)>SR//3 else x
            if len(seg)<4000: seg=x[:8000]
            hz=yin(seg); md=69+12*np.log2(hz/440); want=PC[p[0]]+(len(p)>1)
            near=min((want+12*k for k in range(1,10)),key=lambda v:abs(v-md)); off=md-near
            if abs(off)>.6: bad.append(f'{os.path.basename(f)} medido {md:.2f}'); continue
            meta.append((near,md,x))
    else: meta=[(i,i,one(f)) for i,f in enumerate(L)]
    meta.sort(key=lambda q:q[0]); 
    # mesma nota repetida: fica a primeira
    seen={}; 
    for a,b,x in meta: seen.setdefault(a,(b,x))
    for k,(a,(b,x)) in enumerate(seen.items()):
        if n not in PERC: r=np.sqrt((x[:int(1.2*SR)]**2).mean()); x=x/(r+1e-9)*.12
        out[f'x{k}']=(np.clip(x/4,-1,1)*32767).astype(np.int16)
    out['nota']=np.array(list(seen)); out['real']=np.array([v[0] for v in seen.values()])
    os.makedirs(S+'npz',exist_ok=True); np.savez(S+'npz/'+n,**out)
    names=[os.path.basename(f)[:-4] for f in L] if n in PERC else []
    return n,list(map(int,seen)),[round(float(v[0]-k),2) for k,v in seen.items()] if n not in PERC else names,bad
if __name__=='__main__':
    A=sys.argv[1:] or sorted(os.listdir(S+'wav'))
    with Pool(4) as p:
        for n,k,d,b in p.imap_unordered(inst,A,1): print(n,k if n not in PERC else '',str(d)[:900 if n in PERC else 200],'| SUSPEITAS:' if b else '',b[:6])
